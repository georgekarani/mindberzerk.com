/// Stealth on G Servers: the same phone and keys, carried so that traffic
/// filters do not recognise a VPN. Two ways, both run by the G Server once
/// backend/gvpn-server/install-stealth.sh has been run there:
///
/// * AmneziaWG: WireGuard with junk packets and changed headers.
/// * VLESS + Reality: looks like ordinary HTTPS to a well-known site.
///
/// The agent returns both with every registration; this file turns them
/// into config text the native side starts like a WireGuard config, keeps
/// them encrypted beside the WireGuard one, and decides the order to try.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../vpn/secrets.dart';

/// Marks configs the native side checks for a handshake after starting:
/// WireGuard over UDP comes "up" even when nothing gets through, and only a
/// handshake proves it works, so the next way can be tried.
const kCheckHandshake = '# CheckHandshake';

/// Countries where plain VPN protocols are widely blocked: Auto starts with
/// Stealth there. Elsewhere it starts with plain WireGuard, the fastest.
const kStealthFirstCountries = {'IR', 'RU', 'CN', 'TM', 'BY', 'MM', 'PK', 'EG', 'UZ'};

/// How a G Server connection is carried.
enum StealthMode {
  /// Stealth first where VPNs are blocked, plain WireGuard elsewhere.
  auto,

  /// Plain WireGuard only: the fastest.
  standard,

  /// Stealth always: hardest to block.
  stealth,
}

/// One way to carry a G Server connection, as the app reports it.
enum GProtocol { wireguard, amneziawg, reality }

/// A G Server's Stealth configs; either may be missing.
class GStealth {
  const GStealth({this.awg, this.reality});

  final String? awg;
  final String? reality;

  bool get any => awg != null || reality != null;

  Map<String, Object?> toJson() => {'awg': awg, 'reality': reality};

  static GStealth fromJson(Map<String, dynamic> j) =>
      GStealth(awg: j['awg'] as String?, reality: j['reality'] as String?);
}

const _storeKey = 'gvpn.gstealth.v1';

/// Builds both Stealth configs from a registration answer [j], for the
/// phone's [privateKey]. Missing parts in [j] leave that way out.
GStealth stealthFromRegistration(Map<String, dynamic> j, {required String privateKey, required String name}) {
  String? awg;
  final a = j['awg'];
  if (a is Map && a['endpoint'] is String && a['address'] is String) {
    String p(String key) => '${a[key]}';
    awg = [
      '[Interface]',
      '# Name = $name',
      kCheckHandshake,
      'PrivateKey = $privateKey',
      'Address = ${a['address']}',
      'DNS = ${j['dns']}',
      'Jc = ${p('jc')}',
      'Jmin = ${p('jmin')}',
      'Jmax = ${p('jmax')}',
      'S1 = ${p('s1')}',
      'S2 = ${p('s2')}',
      'H1 = ${p('h1')}',
      'H2 = ${p('h2')}',
      'H3 = ${p('h3')}',
      'H4 = ${p('h4')}',
      '',
      '[Peer]',
      'PublicKey = ${j['serverPublicKey']}',
      'AllowedIPs = ${j['allowedIps']}',
      'Endpoint = ${a['endpoint']}',
      'PersistentKeepalive = 25',
      '',
    ].join('\n');
  }
  String? reality;
  final r = j['reality'];
  if (r is Map && r['host'] is String && r['uuid'] is String && r['publicKey'] is String) {
    reality = [
      '[Interface]',
      '# Name = $name',
      'DNS = ${j['dns']}',
      '',
      '[Reality]',
      'Address = ${r['host']}',
      'Port = ${r['port'] ?? 443}',
      'UUID = ${r['uuid']}',
      'PublicKey = ${r['publicKey']}',
      'ShortId = ${r['shortId'] ?? ''}',
      'ServerName = ${r['serverName']}',
      'Flow = ${r['flow'] ?? 'xtls-rprx-vision'}',
      '',
    ].join('\n');
  }
  return GStealth(awg: awg, reality: reality);
}

/// Saves [stealth] for the G Server tunnel [tunnelId], encrypted like the
/// WireGuard config (both hold the phone's private key or its UUID).
Future<void> saveGStealth(String tunnelId, GStealth stealth) async {
  final prefs = await SharedPreferences.getInstance();
  final all = await _readAll(prefs);
  all[tunnelId] = stealth.toJson();
  await Secrets.write(prefs, _storeKey, jsonEncode(all));
}

Future<GStealth?> loadGStealth(String tunnelId) async {
  final all = await _readAll(await SharedPreferences.getInstance());
  final j = all[tunnelId];
  return j is Map<String, dynamic> ? GStealth.fromJson(j) : null;
}

Future<Map<String, dynamic>> _readAll(SharedPreferences prefs) async {
  try {
    final raw = await Secrets.read(prefs, _storeKey);
    return raw == null ? {} : (jsonDecode(raw) as Map<String, dynamic>);
  } on Object {
    return {};
  }
}

/// The ways to try for a G Server, in order, as (protocol, config text).
/// Reality first among the Stealth ways: it checks that a request gets
/// through before it reports up, and is the hardest to tell from browsing.
List<(GProtocol, String)> gServerAttempts({
  required String wireguard,
  required GStealth? stealth,
  required StealthMode mode,
  required String? country,
}) {
  final plain = (GProtocol.wireguard, wireguard);
  final hidden = [
    if (stealth?.reality case final r?) (GProtocol.reality, r),
    if (stealth?.awg case final a?) (GProtocol.amneziawg, a),
  ];
  final stealthFirst = mode == StealthMode.stealth ||
      (mode == StealthMode.auto && country != null && kStealthFirstCountries.contains(country.toUpperCase()));
  return switch (mode) {
    StealthMode.standard => [plain],
    _ when stealthFirst => [...hidden, plain],
    // Auto elsewhere: plain WireGuard, then Stealth if it does not shake hands.
    _ => [plain, ...hidden],
  };
}

/// The user's choice, kept on this phone.
final stealthModeProvider = NotifierProvider<StealthModeController, StealthMode>(StealthModeController.new);

class StealthModeController extends Notifier<StealthMode> {
  static const _key = 'gvpn.stealthMode';

  /// Set once the user picks, so a slow first read cannot undo their choice.
  bool _picked = false;

  @override
  StealthMode build() {
    saved().then((mode) {
      if (!_picked && mode != state) state = mode;
    });
    return StealthMode.auto;
  }

  /// The stored choice. Connect reads this rather than [state], which is
  /// still the default until storage answers after a cold start.
  Future<StealthMode> saved() async {
    final p = await SharedPreferences.getInstance();
    return StealthMode.values.where((m) => m.name == p.getString(_key)).firstOrNull ?? StealthMode.auto;
  }

  Future<void> set(StealthMode mode) async {
    _picked = true;
    state = mode;
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }
}
