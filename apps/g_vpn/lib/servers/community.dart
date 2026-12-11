import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/events.dart';
import '../map/map_data.dart' show homePlaceProvider;
import '../vpn/community_server.dart';
import '../vpn/vpn_controller.dart';

/// Where the list comes from, tried in order. The second is the same Worker
/// on a mindberzerk.com name, for networks that block workers.dev. Each is
/// overridable per build like WHOAMI_URL.
const _bases = [
  String.fromEnvironment('COMMUNITY_URL', defaultValue: 'https://gvpn-servers.mindberzerk.workers.dev'),
  String.fromEnvironment('COMMUNITY_MIRROR_URL', defaultValue: 'https://gvpn-servers.mindberzerk.com'),
];

/// The last list that loaded, kept so a blocked network still has servers.
const _cacheKey = 'community.cache.v1';

/// Shipped with the app and refreshed before each release by
/// tool/update_bundled_servers.sh: the list of last resort.
const _bundledAsset = 'assets/servers/community.json';

class CommunityList {
  const CommunityList({required this.notice, required this.updatedAt, required this.servers, this.savedAt});

  /// Who runs these servers and what they keep, shown above the list.
  final String notice;
  final DateTime? updatedAt;
  final List<CommunityServer> servers;

  /// Set when the live list could not load and this is a saved copy: when
  /// the copy was made.
  final DateTime? savedAt;

  bool get isSaved => savedAt != null;
}

CommunityList _parse(String body, {DateTime? savedAt}) {
  final json = jsonDecode(body);
  if (json is! Map) throw const FormatException('Unexpected server list');
  final raw = json['servers'];
  final updatedAt = DateTime.tryParse('${json['updatedAt']}');
  return CommunityList(
    notice: json['notice'] is String ? json['notice'] as String : '',
    updatedAt: updatedAt,
    servers: raw is List ? raw.map(CommunityServer.fromJson).whereType<CommunityServer>().toList() : const [],
    savedAt: savedAt == null ? null : (updatedAt ?? savedAt),
  );
}

/// The live list, else the last one that loaded, else the bundled one.
///
/// A saved list reloads by itself once the VPN or Onion mode comes up: the
/// app's own requests then travel through the tunnel, past the block.
final communityProvider = FutureProvider<CommunityList>((ref) async {
  CommunityList? loaded;
  ref.listen<VpnPhase>(vpnProvider.select((s) => s.phase), (prev, next) {
    if (next == VpnPhase.on && prev != VpnPhase.on && (loaded == null || loaded!.isSaved)) {
      ref.invalidateSelf();
    }
  });

  try {
    // Ranked for the user's own country, even when asked through the tunnel.
    final cc = ref.read(homePlaceProvider).country;
    final body = await _get(cc == null ? '/community' : '/community?cc=$cc');
    unawaited(_save(body));
    return loaded = _parse(body);
  } on Object catch (error, stack) {
    final saved = await _savedList();
    if (saved != null) return loaded = saved;
    Events.serverList('none');
    Error.throwWithStackTrace(error, stack);
  }
});

/// The cached copy if it has servers, else the bundled one, else null.
Future<CommunityList?> _savedList() async {
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(_cacheKey);
  if (cached != null) {
    try {
      final m = jsonDecode(cached) as Map<String, dynamic>;
      final list = _parse(m['body'] as String, savedAt: DateTime.tryParse('${m['at']}') ?? DateTime.now());
      if (list.servers.isNotEmpty) {
        Events.serverList('cache');
        return list;
      }
    } on Object {
      // A corrupt copy falls through to the bundled list.
    }
  }
  try {
    final list = _parse(await rootBundle.loadString(_bundledAsset), savedAt: DateTime.now());
    if (list.servers.isNotEmpty) {
      Events.serverList('bundled');
      return list;
    }
  } on Object {
    // No bundled list in this build.
  }
  return null;
}

Future<void> _save(String body) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_cacheKey, jsonEncode({'body': body, 'at': DateTime.now().toIso8601String()}));
}

/// The server's .ovpn text, fetched at connect so a stale list never holds
/// a stale config.
Future<String> fetchCommunityConfig(String id) => _get('/community/$id.ovpn');

/// Tells the list Worker whether a free server connected from here, so it
/// can rank servers per country. Fire and forget: only the server id, the
/// result and the user's country are sent. [country] is where the user is
/// (from the last lookup with the VPN off); a success is reported through
/// the tunnel, where the Worker would otherwise see the server's country.
void reportCommunityResult(String id, {required bool ok, String? country}) {
  unawaited(() async {
    for (final base in _bases) {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      try {
        final request = await client.postUrl(Uri.parse('$base/report'));
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode({'id': id, 'ok': ok, if (country != null) 'country': country}));
        final response = await request.close().timeout(const Duration(seconds: 8));
        await response.drain<void>();
        if (response.statusCode == 200) return;
      } on Object {
        // Try the next address; a lost report only means a slower ranking.
      } finally {
        client.close(force: true);
      }
    }
  }());
}

/// GET [path] from the first address that answers.
Future<String> _get(String path) async {
  Object? last;
  for (final base in _bases) {
    try {
      return await _getFrom(base, path);
    } on Object catch (e) {
      last = e;
    }
  }
  throw last ?? const HttpException('No server list address');
}

Future<String> _getFrom(String base, String path) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    final response = await request.close().timeout(const Duration(seconds: 15));
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse('$base$path'));
    }
    return body;
  } finally {
    client.close(force: true);
  }
}
