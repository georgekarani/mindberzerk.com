/// One free day of one paid Studio style, once per phone, kept by a server.
///
/// The `glauncher-trials` Worker is the only judge of whether this phone has
/// had its trial: it keys on a hash of ANDROID_ID, which survives reinstalls
/// and clearing data, so deleting the app does not buy a second day. The app
/// keeps a copy of the answer so an offline phone still knows when its day
/// ends, and enforces it where icons are resolved, so an expired trial
/// reverts the icons without touching what the person chose.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import 'studio_styles.dart';

const _base = 'https://glauncher-trials.mindberzerk.workers.dev';
const _cacheKey = 'trials.v1';
const _timeout = Duration(seconds: 8);

/// The trial item id for a Studio style, as the server stores it.
String studioTrialItem(String styleId) => 'studio:$styleId';

/// This phone's one trial, as the server reported it.
@immutable
class Trial {
  const Trial({required this.item, required this.startedAt, required this.endsAt});

  factory Trial.fromJson(Map<String, Object?> j) => Trial(
        item: j['item']! as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch((j['startedAt']! as num).toInt()),
        endsAt: DateTime.fromMillisecondsSinceEpoch((j['endsAt']! as num).toInt()),
      );

  final String item;
  final DateTime startedAt;
  final DateTime endsAt;

  Map<String, Object?> toJson() => {
        'item': item,
        'startedAt': startedAt.millisecondsSinceEpoch,
        'endsAt': endsAt.millisecondsSinceEpoch,
      };
}

/// What the server allows and what this phone has used.
@immutable
class TrialState {
  const TrialState({
    this.device,
    this.enabled = false,
    this.hours = 24,
    this.kinds = const {},
    this.trial,
    this.skew = Duration.zero,
    this.converted = false,
  });

  /// Hash of ANDROID_ID the state belongs to. A cached state from another
  /// phone (restored from a backup) is ignored.
  final String? device;
  final bool enabled;
  final int hours;
  final Set<String> kinds;
  final Trial? trial;

  /// Server time minus phone time at the last answer, so a phone clock set
  /// back does not stretch the day.
  final Duration skew;
  final bool converted;

  DateTime get now => DateTime.now().add(skew);

  /// The trial is running now.
  bool get active => trial != null && now.isBefore(trial!.endsAt);

  /// Time left, zero once ended.
  Duration get left => active ? trial!.endsAt.difference(now) : Duration.zero;

  /// A Studio trial can be started: trials are on, Studio is offered, and
  /// this phone has never had one.
  bool get canStartStudio => enabled && kinds.contains('studio') && trial == null;

  /// [styleId] is the style this phone is trying, and the day is not over.
  bool wearing(String styleId) => active && trial!.item == studioTrialItem(styleId);

  TrialState copyWith({
    bool? enabled,
    int? hours,
    Set<String>? kinds,
    Trial? trial,
    Duration? skew,
    bool? converted,
  }) =>
      TrialState(
        device: device,
        enabled: enabled ?? this.enabled,
        hours: hours ?? this.hours,
        kinds: kinds ?? this.kinds,
        trial: trial ?? this.trial,
        skew: skew ?? this.skew,
        converted: converted ?? this.converted,
      );

  Map<String, Object?> toJson() => {
        'device': device,
        'enabled': enabled,
        'hours': hours,
        'kinds': kinds.toList(),
        'trial': trial?.toJson(),
        'skew': skew.inMilliseconds,
        'converted': converted,
      };

  static TrialState fromJson(Map<String, Object?> j) => TrialState(
        device: j['device'] as String?,
        enabled: j['enabled'] as bool? ?? false,
        hours: (j['hours'] as num?)?.toInt() ?? 24,
        kinds: {...?(j['kinds'] as List?)?.whereType<String>()},
        trial: j['trial'] is Map ? Trial.fromJson((j['trial']! as Map).cast<String, Object?>()) : null,
        skew: Duration(milliseconds: (j['skew'] as num?)?.toInt() ?? 0),
        converted: j['converted'] as bool? ?? false,
      );
}

/// Why starting a trial failed, for the message shown.
enum TrialError { offline, used, off, busy }

/// Holds the trial state: the cached copy at once, the server's answer as
/// soon as it arrives, and a timer that ends the day on time.
class TrialNotifier extends Notifier<TrialState> {
  Timer? _end;
  String? _device;

  @override
  TrialState build() {
    ref.onDispose(() => _end?.cancel());
    // A purchase after a trial is reported once, for the conversion figure.
    ref.listen<bool>(studioUnlockedProvider, (_, owned) {
      if (owned) unawaited(_reportConverted());
    });
    unawaited(_load());
    return const TrialState();
  }

  /// Ask the server again. Cheap; called when the Styles page opens.
  Future<void> refresh() async {
    final device = await _deviceId();
    if (device == null) return;
    final body = await _send('GET', '/trial?device=$device');
    if (body == null) return;
    _adopt(device, body);
  }

  /// Start this phone's one trial with [styleId]. Null on success.
  Future<TrialError?> startStudio(String styleId) async {
    final device = await _deviceId();
    if (device == null) return TrialError.offline;
    final res = await _sendWithStatus(
      'POST',
      '/trial',
      {'device': device, 'item': studioTrialItem(styleId)},
    );
    if (res == null) return TrialError.offline;
    final (status, body) = res;
    _adopt(device, body);
    return switch (status) {
      201 => null,
      409 => TrialError.used,
      403 => TrialError.off,
      429 => TrialError.busy,
      _ => TrialError.offline,
    };
  }

  Future<void> _load() async {
    final device = await _deviceId();
    final raw = await ref.read(prefsStoreProvider).read(_cacheKey);
    if (raw != null && ref.mounted) {
      try {
        final cached = TrialState.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
        if (cached.device != null && cached.device == device) _set(cached);
      } on FormatException {
        // A corrupt cache is the same as none: the server answers next.
      }
    }
    await refresh();
  }

  /// Merge a server answer and persist it.
  void _adopt(String device, Map<String, Object?> body) {
    if (!ref.mounted) return;
    final serverNow = (body['now'] as num?)?.toInt();
    final trialJson = body['trial'];
    final next = TrialState(
      device: device,
      enabled: body['enabled'] as bool? ?? state.enabled,
      hours: (body['hours'] as num?)?.toInt() ?? state.hours,
      kinds: body['kinds'] is List ? {...(body['kinds']! as List).whereType<String>()} : state.kinds,
      trial: trialJson is Map ? Trial.fromJson(trialJson.cast<String, Object?>()) : state.trial,
      skew: serverNow == null
          ? state.skew
          : Duration(milliseconds: serverNow - DateTime.now().millisecondsSinceEpoch),
      converted: (trialJson is Map && trialJson['converted'] == true) || state.converted,
    );
    _set(next);
    unawaited(ref.read(prefsStoreProvider).write(_cacheKey, jsonEncode(next.toJson())));
  }

  /// Publish [next] and arm the timer that ends the trial on time, so the
  /// icons revert at the minute the day is up without a restart.
  void _set(TrialState next) {
    state = next;
    _end?.cancel();
    if (next.active) {
      // A fresh copy of the same state re-evaluates `active` for watchers.
      _end = Timer(next.left + const Duration(seconds: 1), () {
        if (ref.mounted) state = state.copyWith();
      });
    }
  }

  Future<void> _reportConverted() async {
    final s = state;
    if (s.trial == null || s.converted || s.device == null) return;
    final res = await _sendWithStatus('POST', '/converted', {'device': s.device});
    if (res != null && res.$1 == 200 && ref.mounted) {
      _set(state.copyWith(converted: true));
      unawaited(ref.read(prefsStoreProvider).write(_cacheKey, jsonEncode(state.toJson())));
    }
  }

  Future<String?> _deviceId() async {
    if (_device != null) return _device;
    try {
      final id = await ref.read(launcherHostApiProvider).trialDeviceId();
      // The server rejects anything else, so check here and fail quietly.
      if (RegExp(r'^[0-9a-f]{64}$').hasMatch(id)) _device = id;
    } catch (_) {
      // Native unavailable (tests, a broken build): no trial, never a crash.
    }
    return _device;
  }

  Future<Map<String, Object?>?> _send(String method, String path) async =>
      (await _sendWithStatus(method, path, null))?.$2;

  /// One JSON request. Null when the server could not be reached or did not
  /// answer JSON; a refusal with a body still returns it, so the caller sees
  /// the trial that is already on record.
  Future<(int, Map<String, Object?>)?> _sendWithStatus(
    String method,
    String path,
    Map<String, Object?>? body,
  ) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final req = await client.openUrl(method, Uri.parse('$_base$path')).timeout(_timeout);
      req.headers.contentType = ContentType.json;
      if (body != null) req.write(jsonEncode(body));
      final res = await req.close().timeout(_timeout);
      final text = await res.transform(utf8.decoder).join().timeout(_timeout);
      final json = jsonDecode(text);
      if (json is! Map) return null;
      return (res.statusCode, json.cast<String, Object?>());
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

final trialProvider = NotifierProvider<TrialNotifier, TrialState>(TrialNotifier.new);

/// Whether [styleId] may be worn right now: free, owned, or this phone's
/// running trial. The one gate the icon resolver and the Styles page share.
final studioWearableProvider = Provider.family<bool, String>((ref, styleId) {
  final style = studioStyleById(styleId);
  if (style == null) return false;
  if (style.free || ref.watch(studioUnlockedProvider)) return true;
  return ref.watch(trialProvider.select((t) => t.wearing(styleId)));
});
