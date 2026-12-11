import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_network/g_network.dart';

import '../gservers/gservers.dart';
import '../gservers/stealth.dart';
import '../i18n/strings.g.dart';
import '../onion/onion_state.dart';
import '../rules/rules_store.dart';
import '../tools/tools_providers.dart';
import '../vpn/tunnel_store.dart' show gserverPrefix;
import '../vpn/vpn_controller.dart';

/// Fires on every network change (debounced). Watching this re-runs a
/// provider when the phone joins a new network: that is the auto-scan.
final networkChangesProvider = StreamProvider<void>((ref) => NetworkEvents.instance.changes);

/// Re-reads whenever the network or the tunnel changes, never on a timer.
final _phaseProvider = Provider<VpnPhase>((ref) => ref.watch(vpnProvider.select((s) => s.phase)));

enum Tone { ok, warn, bad }

class ScanChip {
  const ScanChip(this.label, this.value, this.tone);

  final String label;
  final String value;
  final Tone tone;
}

/// The three facts Home's network card shows, in this order.
enum FactKind { security, ping, lookups }

class ScanFact {
  const ScanFact(this.kind, this.value, this.tone);

  final FactKind kind;
  final String value;
  final Tone tone;
}

class NetworkScan {
  const NetworkScan({
    required this.name,
    required this.nameHidden,
    required this.chips,
    required this.at,
    required this.verdict,
    required this.verdictTone,
    required this.facts,
    required this.transport,
    required this.captive,
  });

  /// Wi-Fi name or mobile carrier. Null when Android hides it.
  final String? name;

  /// On Wi-Fi, but the name needs the location permission (Android's rule,
  /// not ours) or Location is switched off.
  final bool nameHidden;
  final List<ScanChip> chips;
  final DateTime at;

  /// One answer in a few words: "Open Wi-Fi", "Looks safe".
  final String verdict;
  final Tone verdictTone;
  final List<ScanFact> facts;
  final Transport transport;

  /// Something here a VPN connection would fix.
  bool get coverable => verdictTone != Tone.ok && transport != Transport.none && !captive;

  /// Behind a sign-in page: connecting first would fail, so no Connect offer.
  final bool captive;
}

/// The automatic "this network" check: Wi-Fi security, ping, DNS. A few
/// kilobytes, no consent needed. The full speed test is never automatic: it
/// costs real data and publishes the IP to M-Lab.
final networkScanProvider = FutureProvider<NetworkScan>((ref) async {
  ref.watch(networkChangesProvider);
  final phase = ref.watch(_phaseProvider);
  final level = (await ref.watch(rulesProvider.future)).shieldLevel;
  final results = await Future.wait([
    ref.read(networkProbeProvider).snapshot(),
    measureLatency(count: 5),
  ]);
  final snap = results[0] as NetworkSnapshot;
  final lat = results[1] as LatencyResult;
  final on = phase == VpnPhase.on;

  final wifi = snap.transport == Transport.wifi;
  final security = _securityFact(snap);
  final lookups = on
      ? ScanFact(FactKind.lookups, t.scan.dnsTunnel, Tone.ok)
      : snap.privateDnsActive
          ? ScanFact(FactKind.lookups, t.home.network.lookupsPrivate, Tone.ok)
          : ScanFact(FactKind.lookups, t.home.network.lookupsVisible, Tone.warn);
  final ping = ScanFact(
    FactKind.ping,
    lat.medianMs == null ? t.scan.noReply : t.scan.ms(n: lat.medianMs!.round()),
    lat.medianMs == null || lat.lossPercent > 20 ? Tone.warn : Tone.ok,
  );
  final (verdict, verdictTone) = _verdict(snap, security, lookups);
  return NetworkScan(
    at: DateTime.now(),
    verdict: verdict,
    verdictTone: verdictTone,
    facts: [security, ping, lookups],
    transport: snap.transport,
    captive: wifi && snap.captivePortal,
    name: wifi ? snap.ssid : snap.transport == Transport.cellular ? (snap.carrierName ?? t.scan.mobile) : null,
    nameHidden: wifi && snap.ssid == null,
    chips: [
      _wifiChip(snap),
      ScanChip(
        t.scan.ping,
        lat.medianMs == null ? t.scan.noReply : t.scan.ms(n: lat.medianMs!.round()),
        lat.medianMs == null || lat.lossPercent > 20 ? Tone.warn : Tone.ok,
      ),
      if (on)
        ScanChip(t.scan.dns, level == ShieldLevel.malware ? t.scan.dnsQuad9 : t.scan.dnsTunnel, Tone.ok)
      else if (snap.privateDnsActive)
        ScanChip(t.scan.dns, t.scan.privateDns, Tone.ok)
      else
        ScanChip(t.scan.dns, t.scan.dnsIsp, Tone.warn),
    ],
  );
});

ScanFact _securityFact(NetworkSnapshot s) {
  if (s.transport == Transport.cellular) return ScanFact(FactKind.security, t.scan.mobile, Tone.ok);
  if (s.transport != Transport.wifi) return ScanFact(FactKind.security, t.scan.offline, Tone.warn);
  if (s.captivePortal) return ScanFact(FactKind.security, t.scan.signIn, Tone.warn);
  final (value, tone) = switch (s.wifiSecurity) {
    WifiSecurity.open => (t.home.network.securityNone, Tone.bad),
    WifiSecurity.wep => ('WEP', Tone.bad),
    WifiSecurity.owe => (t.scan.owe, Tone.warn),
    WifiSecurity.wpa2 => ('WPA2', Tone.ok),
    WifiSecurity.wpa3 => ('WPA3', Tone.ok),
    WifiSecurity.enterprise => (t.scan.enterprise, Tone.ok),
    WifiSecurity.unknown => (t.scan.unknown, Tone.warn),
  };
  return ScanFact(FactKind.security, value, tone);
}

/// The worst finding wins, in the user's terms. A running VPN covers it.
(String, Tone) _verdict(NetworkSnapshot s, ScanFact security, ScanFact lookups) {
  if (s.transport == Transport.none) return (t.home.network.offline, Tone.warn);
  if (s.transport == Transport.wifi && s.captivePortal) return (t.home.network.verdictSignIn, Tone.warn);
  if (s.vpnActive) return (t.home.network.verdictSafe, Tone.ok);
  if (s.transport == Transport.wifi) {
    if (s.wifiSecurity == WifiSecurity.open) return (t.home.network.verdictOpen, Tone.bad);
    if (security.tone == Tone.bad) return (t.home.network.verdictWeak, Tone.bad);
    if (security.tone == Tone.warn) return (t.home.network.verdictWeak, Tone.warn);
  }
  if (lookups.tone != Tone.ok) return (t.home.network.verdictVisible, Tone.warn);
  return (t.home.network.verdictSafe, Tone.ok);
}

ScanChip _wifiChip(NetworkSnapshot s) {
  if (s.transport == Transport.cellular) {
    return ScanChip(t.scan.network, t.scan.mobile, Tone.ok);
  }
  if (s.transport != Transport.wifi) {
    return ScanChip(t.scan.network, t.scan.offline, Tone.warn);
  }
  final covered = s.vpnActive;
  final (value, tone) = switch (s.wifiSecurity) {
    WifiSecurity.open => (t.scan.open, Tone.bad),
    WifiSecurity.wep => (t.scan.wep, Tone.bad),
    WifiSecurity.owe => (t.scan.owe, Tone.warn),
    WifiSecurity.wpa2 => ('WPA2', Tone.ok),
    WifiSecurity.wpa3 => ('WPA3', Tone.ok),
    WifiSecurity.enterprise => (t.scan.enterprise, Tone.ok),
    WifiSecurity.unknown => (t.scan.unknown, Tone.warn),
  };
  if (s.captivePortal && tone == Tone.ok) {
    return ScanChip(t.scan.wifi, t.scan.signIn, covered ? Tone.ok : Tone.warn);
  }
  if (covered && tone != Tone.ok) {
    return ScanChip(t.scan.wifi, t.scan.covered(what: value.split(',').first), Tone.ok);
  }
  return ScanChip(t.scan.wifi, value, tone);
}

/// What sites see: refreshed on network change and on connect / disconnect.
final identityProvider = FutureProvider<PublicIdentity>((ref) async {
  ref.watch(networkChangesProvider);
  ref.watch(_phaseProvider);
  if (ref.watch(onionActiveProvider)) {
    // Onion mode: tor names the exit. Until it does, the chip keeps checking
    // rather than show the app's own (untunnelled) address.
    final exit = ref.watch(onionExitProvider);
    if (exit == null) return Completer<PublicIdentity>().future;
    return PublicIdentity(ip: exit.ip, country: exit.country);
  }
  // Stealth over Reality: the app's own requests bypass the tunnel (Xray runs
  // as the app), so a lookup would show the phone's own address. The exit is
  // always the G Server itself, so name it directly.
  final reality = ref.watch(vpnProvider.select(
    (s) => s.phase == VpnPhase.on && s.stealth == GProtocol.reality ? s.tunnelId : null,
  ));
  if (reality != null) {
    final server = ref.read(gServersProvider).value?.servers.where((g) => '$gserverPrefix${g.id}' == reality).firstOrNull;
    final config = (await loadGStealth(reality))?.reality ?? '';
    final host = RegExp(r'^Address = (\S+)$', multiLine: true).firstMatch(config)?.group(1);
    if (host != null) return PublicIdentity(ip: host, country: server?.country, city: server?.city);
  }
  return lookupIdentity();
});
