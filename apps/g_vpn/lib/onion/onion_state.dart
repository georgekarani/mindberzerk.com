
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../vpn/vpn_api.g.dart';
import '../vpn/vpn_controller.dart';

/// The ways into the Tor network, in the order the Ways in sheet lists them.
/// Ids match the native BridgeStage ids ("auto" and "custom" aside).
const onionWays = ['auto', 'direct', 'snowflake', 'obfs4', 'webtunnel', 'meek', 'custom'];

/// What the user chose for Onion mode, kept on this phone.
@immutable
class OnionSettings {
  const OnionSettings({this.way = 'auto', this.exitCountry, this.customBridges = const []});

  /// One of [onionWays].
  final String way;

  /// ISO country (lower case) the exit must be in; null for any.
  final String? exitCountry;

  /// Bridge lines for the "custom" way.
  final List<String> customBridges;

  OnionSettings copyWith({String? way, String? Function()? exitCountry, List<String>? customBridges}) => OnionSettings(
        way: way ?? this.way,
        exitCountry: exitCountry == null ? this.exitCountry : exitCountry(),
        customBridges: customBridges ?? this.customBridges,
      );
}

final onionSettingsProvider = AsyncNotifierProvider<OnionSettingsController, OnionSettings>(OnionSettingsController.new);

class OnionSettingsController extends AsyncNotifier<OnionSettings> {
  static const _way = 'gvpn.onion.way.v1';
  static const _exit = 'gvpn.onion.exit.v1';
  static const _custom = 'gvpn.onion.custom.v1';

  @override
  Future<OnionSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final way = prefs.getString(_way);
    return OnionSettings(
      way: onionWays.contains(way) ? way! : 'auto',
      exitCountry: prefs.getString(_exit),
      customBridges: prefs.getStringList(_custom) ?? const [],
    );
  }

  Future<void> setWay(String way) async {
    state = AsyncData((await future).copyWith(way: way));
    await (await SharedPreferences.getInstance()).setString(_way, way);
  }

  /// [code] null means any country.
  Future<void> setExitCountry(String? code) async {
    state = AsyncData((await future).copyWith(exitCountry: () => code));
    final prefs = await SharedPreferences.getInstance();
    code == null ? await prefs.remove(_exit) : await prefs.setString(_exit, code);
  }

  /// Saves pasted lines and switches to the custom way when any are left.
  Future<void> setCustomBridges(List<String> lines) async {
    final clean = [
      for (final l in lines.map((l) => l.trim()))
        if (l.isNotEmpty && !l.startsWith('#')) l,
    ];
    state = AsyncData((await future).copyWith(customBridges: clean, way: clean.isEmpty ? 'auto' : 'custom'));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_custom, clean);
    await prefs.setString(_way, clean.isEmpty ? 'auto' : 'custom');
  }
}

/// True from the moment Onion mode starts until it is off again.
final onionActiveProvider = Provider<bool>((ref) {
  final vpn = ref.watch(vpnProvider);
  return vpn.tunnelId == VpnController.onionId && vpn.phase != VpnPhase.off;
});

/// tor's own view: polled once a second while Onion mode runs (progress,
/// circuit, way in), read once otherwise (what last worked here).
final torInfoProvider = StreamProvider<TorInfo>((ref) async* {
  final api = ref.watch(vpnApiProvider);
  final active = ref.watch(onionActiveProvider);
  yield await api.torInfo();
  if (!active) return;
  while (true) {
    await Future<void>.delayed(const Duration(seconds: 1));
    yield await api.torInfo();
  }
});

/// What sites see in Onion mode: the exit relay of the circuit the device's
/// traffic uses, as (address, country code); null until tor knows it.
///
/// G VPN is outside its own tunnel, and tor gives each of its listeners its
/// own circuits, so a web lookup from the app would see a different exit.
/// tor's own answer is the true one.
final onionExitProvider = Provider<({String ip, String? country})?>((ref) {
  final on = ref.watch(vpnProvider.select((s) => s.tunnelId == VpnController.onionId && s.phase == VpnPhase.on));
  if (!on) return null;
  final ip = ref.watch(torInfoProvider.select((i) => i.value?.exitIp));
  if (ip == null) return null;
  final exit = ref.watch(torInfoProvider.select((i) => splitCircuit(i.value?.circuit ?? const []).exit));
  return (ip: ip, country: exit?.toUpperCase());
});

/// A circuit's hop codes split for display and the map: a hop with no
/// public country ("??") is the bridge.
({bool viaBridge, List<String> middles, String? exit}) splitCircuit(List<String> circuit) {
  final codes = [for (final c in circuit) c.length == 2 && c != '??' ? c : null];
  if (codes.isEmpty) return (viaBridge: false, middles: const [], exit: null);
  return (
    viaBridge: codes.first == null,
    middles: [for (final c in codes.sublist(0, codes.length - 1)) if (c != null) c],
    exit: codes.last,
  );
}
