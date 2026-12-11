import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/events.dart';
import '../gservers/stealth.dart';
import '../i18n/strings.g.dart';
import '../map/map_data.dart' show HomePlace;
import '../onion/onion_state.dart';
import '../rules/rules_store.dart';
import '../servers/community.dart';
import 'tunnel_store.dart';
import 'vpn_api.g.dart';

enum VpnPhase { off, connecting, on, disconnecting }

@immutable
class VpnState {
  const VpnState({
    this.phase = VpnPhase.off,
    this.rxBytes = 0,
    this.txBytes = 0,
    this.connectedAt,
    this.tunnelId,
    this.error,
    this.reconnecting = false,
    this.pausedUntil,
    this.stealth,
  });

  final VpnPhase phase;
  final int rxBytes;
  final int txBytes;
  final DateTime? connectedAt;

  /// Which server is up (a [ServerChoice.id]). Null when off, or when the
  /// tunnel was found already up after a restart and we cannot know which.
  final String? tunnelId;

  /// The last failure, written for a person. Cleared by the next attempt.
  final String? error;

  /// On, but re-establishing after a network change or sleep.
  final bool reconnecting;

  /// Paused from the notification: the tunnel is stopped until this time,
  /// then reconnects to the same server. The session still counts as "on".
  final DateTime? pausedUntil;

  /// The Stealth way a G Server connection is using, or null for plain
  /// WireGuard and every other kind of server.
  final GProtocol? stealth;

  VpnState copyWith({
    VpnPhase? phase,
    int? rxBytes,
    int? txBytes,
    DateTime? connectedAt,
    String? tunnelId,
    String? error,
    bool? reconnecting,
  }) =>
      VpnState(
        phase: phase ?? this.phase,
        rxBytes: rxBytes ?? this.rxBytes,
        txBytes: txBytes ?? this.txBytes,
        connectedAt: connectedAt ?? this.connectedAt,
        tunnelId: tunnelId ?? this.tunnelId,
        error: error ?? this.error,
        reconnecting: reconnecting ?? this.reconnecting,
        stealth: stealth,
      );
}

final vpnApiProvider = Provider<VpnHostApi>((ref) => VpnHostApi());

final vpnProvider = NotifierProvider<VpnController, VpnState>(VpnController.new);

/// Owns the tunnel lifecycle and the live byte counters.
///
/// BATTERY: the status poll runs only while the tunnel is up AND the app is in
/// the foreground. Nothing ticks while the app is backgrounded; the counters
/// catch up on the first poll after resume. This is the lesson from the
/// launcher A/B work: a timer that never stops is the cheapest drain to ship.
class VpnController extends Notifier<VpnState> {
  static const _pollEvery = Duration(seconds: 1);

  Timer? _poll;
  AppLifecycleListener? _lifecycle;
  bool _foreground = true;

  VpnHostApi get _api => ref.read(vpnApiProvider);

  @override
  VpnState build() {
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _foreground = true;
        unawaited(_refresh());
      },
      onPause: () {
        _foreground = false;
        _syncPolling();
      },
    );
    ref.onDispose(() {
      _poll?.cancel();
      _lifecycle?.dispose();
    });
    // The tunnel can outlive the UI (activity recreated, app reopened from the
    // notification), so ask the backend instead of assuming "off".
    Future.microtask(_refresh);
    // An OpenVPN tunnel lives in its own process; after a cold start its state
    // reaches this process a moment later, so look once more.
    Future.delayed(const Duration(milliseconds: 1500), _refresh);
    return const VpnState();
  }

  /// A preset's changes for the current connection, kept so a reconnect
  /// (after a Rules change) keeps them. Cleared on disconnect.
  RulesOverride? _override;

  /// Connects to [choice]. A preset passes [override] to change Shield or
  /// Apps direct for this connection only.
  /// [preferStealth] puts the Stealth ways first on a G Server whatever
  /// the setting says: the fallback uses it once free servers were blocked.
  Future<void> connect(ServerChoice choice, {RulesOverride? override, bool preferStealth = false}) async {
    if (state.phase == VpnPhase.connecting || state.phase == VpnPhase.disconnecting) {
      return;
    }
    _override = override;
    _connectCancelled = false;
    state = VpnState(phase: VpnPhase.connecting, tunnelId: choice.id);
    // For the admin's analytics: what kind of connection, never where to.
    var (kind, protocol, country) = switch (choice) {
      OwnServer(:final tunnel) => (tunnel.id.startsWith(gserverPrefix) ? 'gserver' : 'own', 'wireguard', null),
      CommunityChoice(:final server) => ('free', server.sstpHost != null ? 'sstp' : 'openvpn', server.countryCode),
    };
    try {
      final allowed = await _api.prepare();
      if (!allowed) {
        state = VpnState(error: t.errors.notAuthorized);
        Events.connectFailed(kind: kind, protocol: protocol, code: 'not_authorized');
        return;
      }
      // App rules and Shield DNS are layered on here, the same for both
      // engines; saved configs are never rewritten.
      final saved = await ref.read(rulesProvider.future);
      final rules = _override?.applyTo(saved) ?? saved;
      GProtocol? via;
      switch (choice) {
        // A G Server: plain WireGuard and the Stealth ways, in the order the
        // user's setting and country call for, each tried until one works.
        case OwnServer(:final tunnel) when tunnel.id.startsWith(gserverPrefix):
          final attempts = gServerAttempts(
            wireguard: tunnel.configText,
            stealth: await loadGStealth(tunnel.id),
            mode: preferStealth ? StealthMode.stealth : await ref.read(stealthModeProvider.notifier).saved(),
            country: HomePlace.lastCountry,
          );
          PlatformException? last;
          for (final (way, text) in attempts) {
            if (_connectCancelled) break;
            try {
              await _api.connect(rules.renderText(text), choice.name);
              via = way == GProtocol.wireguard ? null : way;
              protocol = way.name;
              last = null;
              break;
            } on PlatformException catch (e) {
              // A refused permission or a broken config will not get better
              // with another way in.
              if (e.code == 'not_authorized' || e.code == 'bad_config') rethrow;
              Events.connectFailed(kind: kind, protocol: way.name, code: e.code);
              last = e;
            }
          }
          if (last != null) throw last;
        case OwnServer(:final tunnel):
          await _api.connect(rules.render(tunnel), choice.name);
        // SSTP when the server offers it: no config download, VPN Gate's
        // public login. OpenVPN remains for servers without SSTP.
        case CommunityChoice(:final server) when server.sstpHost != null:
          await _api.connectSstp(
            SstpOptions(
              host: server.sstpHost!,
              port: server.sstpPort ?? 443,
              username: 'vpn',
              password: 'vpn',
              name: choice.name,
              excludedApps: rules.excluded.toList(),
              dnsServers: rules.dnsServers,
            ),
          );
        case CommunityChoice(:final server):
          final String config;
          try {
            config = await fetchCommunityConfig(server.id);
          } on Exception {
            state = VpnState(error: t.errors.downloadFailed);
            Events.connectFailed(kind: kind, protocol: protocol, code: 'download');
            reportCommunityResult(server.id, ok: false, country: HomePlace.lastCountry);
            return;
          }
          await _api.connectOpenVpn(
            config,
            OpenVpnOptions(
              name: choice.name,
              excludedApps: rules.excluded.toList(),
              dnsServers: rules.dnsServers,
            ),
          );
      }
      if (_connectCancelled) {
        // Came up just as the user cancelled: honour the cancel.
        await _api.disconnect();
        state = const VpnState();
        return;
      }
      state = VpnState(
        phase: VpnPhase.on,
        connectedAt: DateTime.now(),
        tunnelId: choice.id,
        stealth: via,
      );
      _syncPolling();
      Events.connected(kind: kind, protocol: protocol, serverCountry: country);
      // Through the tunnel the Worker sees the server's country, so a
      // success counts only when the user's own country is known.
      final home = HomePlace.lastCountry;
      if (choice case CommunityChoice(:final server) when home != null) {
        reportCommunityResult(server.id, ok: true, country: home);
      }
    } on PlatformException catch (e) {
      if (_connectCancelled) {
        // The user's own cancel: back to ready, no error to show.
        state = const VpnState();
        return;
      }
      state = VpnState(error: _describe(e, community: choice is CommunityChoice));
      Events.connectFailed(kind: kind, protocol: protocol, code: e.code);
      if (choice case CommunityChoice(:final server)) {
        reportCommunityResult(server.id, ok: false, country: HomePlace.lastCountry);
      }
    }
  }

  /// The current Onion session's choices, kept for [reconnect].
  String? _torExit;
  String _torBridgeMode = 'auto';
  List<String> _torCustomBridges = const [];

  /// Id of an Onion mode session in [VpnState.tunnelId].
  static const onionId = 'tor:';

  /// Starts Onion mode: the phone's traffic through Tor. [exitCountry] pins
  /// the exit relay to one country (ISO code); null lets Tor choose.
  /// [bridgeMode] is "auto" (default), "direct", "snowflake", "obfs4",
  /// "meek" or "custom" with [customBridges].
  ///
  /// Returns once Tor has built its first circuit, which can take a minute
  /// on a slow network; poll [VpnHostApi.torInfo] meanwhile for progress.
  ///
  /// With no arguments it uses the saved Onion settings (Ways in, Exit
  /// country). From another connection it switches over: the native side
  /// stops every other engine first.
  Future<void> connectTor({
    String? exitCountry,
    String? bridgeMode,
    List<String>? customBridges,
  }) async {
    if (state.phase == VpnPhase.connecting || state.phase == VpnPhase.disconnecting) {
      return;
    }
    final saved = await ref.read(onionSettingsProvider.future);
    exitCountry ??= saved.exitCountry;
    bridgeMode ??= saved.way;
    customBridges ??= saved.customBridges;
    _torCancelled = false;
    const kind = 'onion';
    const protocol = 'tor';
    _override = null;
    _torExit = exitCountry;
    _torBridgeMode = bridgeMode;
    _torCustomBridges = customBridges;
    state = const VpnState(phase: VpnPhase.connecting, tunnelId: onionId);
    try {
      if (!await _api.prepare()) {
        state = VpnState(error: t.errors.notAuthorized);
        Events.connectFailed(kind: kind, protocol: protocol, code: 'not_authorized');
        return;
      }
      // App rules apply to Onion mode too. Shield DNS does not: names are
      // resolved by the exit relay, never by a DNS server of our choosing.
      final rules = await ref.read(rulesProvider.future);
      await _api.connectTor(
        TorOptions(
          name: 'Onion',
          excludedApps: rules.excluded.toList(),
          exitCountry: exitCountry,
          bridgeMode: bridgeMode,
          customBridges: customBridges,
        ),
      );
      state = VpnState(phase: VpnPhase.on, connectedAt: DateTime.now(), tunnelId: onionId);
      _syncPolling();
      Events.connected(kind: kind, protocol: protocol, serverCountry: exitCountry);
    } on PlatformException catch (e) {
      // Cancel stops tor mid-start, which ends this wait with "stopped".
      if (_torCancelled) {
        state = const VpnState();
        return;
      }
      state = VpnState(error: e.code == 'timeout' || e.code == 'tor_failed' ? t.onion.failed : _describe(e));
      Events.connectFailed(kind: kind, protocol: protocol, code: e.code);
    }
  }

  /// Set by [cancelTor] so the failed wait it causes reads as a cancel.
  bool _torCancelled = false;

  /// Stops Onion mode while it is still starting (Home's Cancel).
  Future<void> cancelTor() async {
    if (state.phase != VpnPhase.connecting || state.tunnelId != onionId) return;
    _torCancelled = true;
    try {
      await _api.disconnect();
    } on PlatformException {
      // Already down: the pending connect reports the cancel.
    }
  }

  /// Set by [cancelConnect] so the pending [connect] ends quietly.
  bool _connectCancelled = false;

  /// Stops a connect in progress, Onion mode included.
  Future<void> cancelConnect() async {
    if (state.phase != VpnPhase.connecting) return;
    if (state.tunnelId == onionId) return cancelTor();
    _connectCancelled = true;
    try {
      await _api.disconnect();
    } on PlatformException {
      // Nothing up yet: the pending connect reports the cancel.
    }
  }

  /// Stops the tunnel for [minutes]; it reconnects to the same server after.
  Future<void> pause(int minutes) async {
    if (state.phase != VpnPhase.on) return;
    await _api.pause(minutes);
    await Future<void>.delayed(const Duration(milliseconds: 600), _refresh);
  }

  /// Ends a pause now.
  Future<void> resume() async {
    if (state.pausedUntil == null) return;
    await _api.resume();
    await Future<void>.delayed(const Duration(seconds: 2), _refresh);
  }

  Future<void> disconnect() async {
    if (state.phase != VpnPhase.on) return;
    state = state.copyWith(phase: VpnPhase.disconnecting);
    try {
      await _api.disconnect();
    } on PlatformException catch (e) {
      state = state.copyWith(phase: VpnPhase.on, error: _describe(e));
      return;
    }
    _override = null;
    state = const VpnState();
    _syncPolling();
  }

  /// Re-applies rules to the running tunnel: down, then up on the same
  /// server. A second or two without the tunnel, which the rules screen says.
  Future<void> reconnect() async {
    if (state.phase != VpnPhase.on) return;
    if (state.tunnelId == onionId) {
      final (exit, mode, custom) = (_torExit, _torBridgeMode, _torCustomBridges);
      await disconnect();
      await connectTor(exitCountry: exit, bridgeMode: mode, customBridges: custom);
      return;
    }
    final choice = (await ref.read(tunnelsProvider.future)).choice;
    if (choice == null) return;
    final override = _override;
    await disconnect();
    await connect(choice, override: override);
  }

  Future<void> _refresh() async {
    final TunnelStatus status;
    try {
      status = await _api.status();
    } on PlatformException {
      return;
    }
    final paused = status.phase == TunnelPhase.paused;
    final up = status.phase == TunnelPhase.up || status.phase == TunnelPhase.reconnecting || paused;
    final reconnecting = status.phase == TunnelPhase.reconnecting;
    final busy = state.phase == VpnPhase.connecting || state.phase == VpnPhase.disconnecting;
    if (busy) return;

    if (up) {
      // A cold start (or a session resumed by the system) finds a tunnel up
      // without knowing whose it is. tor names its way in while it runs.
      var tunnelId = state.tunnelId;
      if (tunnelId == null) {
        try {
          if ((await _api.torInfo()).bridge != null) tunnelId = onionId;
        } on PlatformException {
          // Not Onion, or tor is not answering; leave it unnamed.
        }
        // A connect or disconnect may have started while we asked.
        if (state.phase == VpnPhase.connecting || state.phase == VpnPhase.disconnecting) return;
      }
      state = VpnState(
        phase: VpnPhase.on,
        rxBytes: paused ? state.rxBytes : status.rxBytes,
        txBytes: paused ? state.txBytes : status.txBytes,
        connectedAt: state.connectedAt ?? DateTime.now(),
        tunnelId: tunnelId,
        reconnecting: reconnecting,
        pausedUntil: paused ? DateTime.fromMillisecondsSinceEpoch(status.pausedUntilMs) : null,
        stealth: state.stealth,
      );
    } else if (state.phase == VpnPhase.on) {
      // Stopped from the notification or Quick Settings: the user's choice.
      // Otherwise it dropped underneath us (another VPN app, revoked
      // consent), and that is worth saying.
      state = status.stoppedByUser
          ? const VpnState()
          : VpnState(error: t.errors.turnedOff);
    }
    _syncPolling();
  }

  void _syncPolling() {
    final shouldPoll = _foreground && state.phase == VpnPhase.on;
    if (shouldPoll && _poll == null) {
      _poll = Timer.periodic(_pollEvery, (_) => _refresh());
    } else if (!shouldPoll) {
      _poll?.cancel();
      _poll = null;
    }
  }

  static String _describe(PlatformException e, {bool community = false}) {
    // Community servers are volunteers' machines that come and go, so their
    // failures point the user at another server rather than at their phone.
    final tryAnother = community ? ' ${t.errors.tryAnother}' : '';
    return switch (e.code) {
      'bad_config' => t.errors.badConfig(error: e.message ?? ''),
      'not_authorized' => t.errors.notAuthorized,
      'busy' => t.errors.busy,
      'timeout' => t.errors.timeout + tryAnother,
      'auth_failed' => t.errors.refused + tryAnother,
      'cancelled' || 'replaced' => t.errors.cancelled,
      _ => t.errors.failed(error: _sentence(e.message ?? e.code)) + tryAnother,
    };
  }

  static String _sentence(String s) {
    final trimmed = s.trim();
    return trimmed.endsWith('.') ? trimmed : '$trimmed.';
  }
}
