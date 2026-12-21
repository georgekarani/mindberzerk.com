/// Free trials, kept by a server: one per phone for each kind, ever.
///
/// Two kinds today. A Studio icon style (`studio:<styleId>`) and a paid
/// distro (`distro:<packId>`). Trying one never uses up the other.
///
/// The `glauncher-trials` Worker is the only judge of whether this phone has
/// had a trial: it keys on a hash of ANDROID_ID, which survives reinstalls and
/// clearing data, so deleting the app does not buy a second day. The app keeps
/// a copy of the answer so an offline phone still knows when its day ends, and
/// enforces it where the thing is resolved (icons in `effectiveThemeProvider`,
/// the distro in `activeThemeSpecProvider`), so an ended trial falls back
/// without rewriting what the person chose.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/icons/studio_styles.dart';
import '../../platform/pack_api.g.dart';
import '../cdn/pack_repository.dart';
import '../prefs/prefs_repository.dart';
import '../repositories/app_repository.dart';
import '../update/update_repository.dart' show appVersionProvider;
import 'bundle_offer.dart' show kAllDistrosSku;
import 'debug_unlocks.dart';
import 'entitlements.dart';

const _base = 'https://glauncher-trials.mindberzerk.workers.dev';
const _cacheKey = 'trials.v2';
const _timeout = Duration(seconds: 8);

/// Trial kinds, as the server names them.
const kStudioTrial = 'studio';
const kDistroTrial = 'distro';

/// The trial item id for a Studio style, as the server stores it.
String studioTrialItem(String styleId) => '$kStudioTrial:$styleId';

/// The trial item id for a distro, keyed by its pack id.
String distroTrialItem(String packId) => '$kDistroTrial:$packId';

/// One trial, as the server reported it.
@immutable
class Trial {
  const Trial(
      {required this.item, required this.startedAt, required this.endsAt});

  factory Trial.fromJson(Map<String, Object?> j) => Trial(
        item: j['item']! as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch(
            (j['startedAt']! as num).toInt()),
        endsAt:
            DateTime.fromMillisecondsSinceEpoch((j['endsAt']! as num).toInt()),
      );

  final String item;
  final DateTime startedAt;
  final DateTime endsAt;

  /// The style or pack id after the kind.
  String get target => item.substring(item.indexOf(':') + 1);

  Map<String, Object?> toJson() => {
        'item': item,
        'startedAt': startedAt.millisecondsSinceEpoch,
        'endsAt': endsAt.millisecondsSinceEpoch,
      };
}

/// What only the phone knows about its distro trial, written when it starts:
/// which spec and Play product the pack is, what it is called, and the distro
/// to go back to when the day is up. The server only knows the pack id.
@immutable
class DistroTrialInfo {
  const DistroTrialInfo({
    required this.packId,
    required this.specId,
    required this.sku,
    required this.name,
    required this.previousThemeId,
  });

  factory DistroTrialInfo.fromJson(Map<String, Object?> j) => DistroTrialInfo(
        packId: j['packId']! as String,
        specId: j['specId']! as String,
        sku: j['sku']! as String,
        name: j['name'] as String? ?? '',
        previousThemeId: j['previous'] as String?,
      );

  final String packId;
  final String specId;
  final String sku;
  final String name;

  /// Null when nothing had been chosen yet, which the engine reads as Ubuntu.
  final String? previousThemeId;

  Map<String, Object?> toJson() => {
        'packId': packId,
        'specId': specId,
        'sku': sku,
        'name': name,
        'previous': previousThemeId,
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
    this.trials = const {},
    this.skew = Duration.zero,
    this.converted = const {},
    this.distro,
  });

  /// Hash of ANDROID_ID the state belongs to. A cached state from another
  /// phone (restored from a backup) is ignored.
  final String? device;
  final bool enabled;
  final int hours;
  final Set<String> kinds;

  /// This phone's trials by kind.
  final Map<String, Trial> trials;

  /// Server time minus phone time at the last answer, so a phone clock set
  /// back does not stretch the day.
  final Duration skew;

  /// Kinds bought after their trial, reported once each.
  final Set<String> converted;

  /// The distro trial's local details, once one has been started here.
  final DistroTrialInfo? distro;

  DateTime get now => DateTime.now().add(skew);

  /// The trial of [kind] is running now.
  bool active(String kind) {
    final t = trials[kind];
    return t != null && now.isBefore(t.endsAt);
  }

  /// Time left on [kind], zero once ended.
  Duration left(String kind) =>
      active(kind) ? trials[kind]!.endsAt.difference(now) : Duration.zero;

  /// A trial of [kind] can be started: trials are on, the kind is offered,
  /// and this phone has never had one of it.
  bool canStart(String kind) =>
      enabled && kinds.contains(kind) && !trials.containsKey(kind);

  /// [styleId] is the style this phone is trying, and the day is not over.
  bool wearing(String styleId) =>
      active(kStudioTrial) &&
      trials[kStudioTrial]!.item == studioTrialItem(styleId);

  /// [packId] is the distro this phone is trying, and the day is not over.
  bool tryingDistro(String packId) =>
      active(kDistroTrial) &&
      trials[kDistroTrial]!.item == distroTrialItem(packId);

  /// [packId] was this phone's distro trial, and it is over.
  bool distroTrialEnded(String packId) =>
      trials[kDistroTrial]?.item == distroTrialItem(packId) &&
      !active(kDistroTrial);

  /// The Play product native must treat as owned while the distro trial runs,
  /// so the pack downloads and applies like a bought one.
  String? get activeDistroSku => active(kDistroTrial) ? distro?.sku : null;

  /// The soonest moment something changes: when a running trial ends.
  Duration? get nextEnd {
    Duration? soonest;
    for (final k in trials.keys) {
      if (!active(k)) continue;
      final l = left(k);
      if (soonest == null || l < soonest) soonest = l;
    }
    return soonest;
  }

  TrialState copyWith({
    Map<String, Trial>? trials,
    Set<String>? converted,
    DistroTrialInfo? distro,
  }) =>
      TrialState(
        device: device,
        enabled: enabled,
        hours: hours,
        kinds: kinds,
        trials: trials ?? this.trials,
        skew: skew,
        converted: converted ?? this.converted,
        distro: distro ?? this.distro,
      );

  Map<String, Object?> toJson() => {
        'device': device,
        'enabled': enabled,
        'hours': hours,
        'kinds': kinds.toList(),
        'trials': {for (final e in trials.entries) e.key: e.value.toJson()},
        'skew': skew.inMilliseconds,
        'converted': converted.toList(),
        'distro': distro?.toJson(),
      };

  static TrialState fromJson(Map<String, Object?> j) {
    final raw = j['trials'];
    return TrialState(
      device: j['device'] as String?,
      enabled: j['enabled'] as bool? ?? false,
      hours: (j['hours'] as num?)?.toInt() ?? 24,
      kinds: {...?(j['kinds'] as List?)?.whereType<String>()},
      trials: raw is Map
          ? {
              for (final e in raw.entries)
                if (e.value is Map)
                  e.key as String:
                      Trial.fromJson((e.value as Map).cast<String, Object?>()),
            }
          : const {},
      skew: Duration(milliseconds: (j['skew'] as num?)?.toInt() ?? 0),
      converted: {...?(j['converted'] as List?)?.whereType<String>()},
      distro: j['distro'] is Map
          ? DistroTrialInfo.fromJson(
              (j['distro']! as Map).cast<String, Object?>())
          : null,
    );
  }
}

/// Why starting a trial failed, for the message shown.
enum TrialError { offline, used, off, busy }

/// Holds the trial state: the cached copy at once, the server's answer as
/// soon as it arrives, and a timer that ends each trial on time.
class TrialNotifier extends Notifier<TrialState> {
  Timer? _end;
  String? _device;
  Map<String, String>? _phone;

  @override
  TrialState build() {
    ref.onDispose(() => _end?.cancel());
    // NO DEPENDENCY ON OWNERSHIP HERE. `ownedSkusProvider` reads this state
    // while it builds (every native push carries the trial pack), so a
    // listen in the other direction would be a cycle. Purchases arrive
    // through [trialConversionWatchProvider] instead.
    unawaited(_load());
    return const TrialState();
  }

  /// Ask the server again. Cheap; called when a store page opens.
  Future<void> refresh() async {
    final device = await _deviceId();
    if (device == null) return;
    final query =
        Uri(queryParameters: {'device': device, ...await _phoneInfo()}).query;
    final res = await _request('GET', '/trial?$query', null);
    if (res != null) _adopt(device, res.$2);
  }

  /// Start this phone's one Studio trial with [styleId]. Null on success.
  Future<TrialError?> startStudio(String styleId) =>
      _start(studioTrialItem(styleId));

  /// Start this phone's one distro trial. [previousThemeId] is the distro to
  /// return to when it ends. Null on success, and native is already told the
  /// pack may download when this returns.
  Future<TrialError?> startDistro(DistroTrialInfo info) async {
    // Written before the request: if the answer arrives, the details it
    // needs to grant the pack are already here.
    final before = state.distro;
    _set(state.copyWith(distro: info));
    final error = await _start(distroTrialItem(info.packId));
    // AWAITED here, not left to `_set`'s background push: the caller
    // downloads the pack next, and native re-checks ownership first.
    if (error == null) await pushNativeEntitlements(ref);
    if (error != null && before == null) {
      // Nothing started, so nothing to remember.
      _set(TrialState(
        device: state.device,
        enabled: state.enabled,
        hours: state.hours,
        kinds: state.kinds,
        trials: state.trials,
        skew: state.skew,
        converted: state.converted,
      ));
    }
    return error;
  }

  /// End the running trial of [kind] now. It is not given back.
  Future<void> endEarly(String kind) async {
    final device = await _deviceId();
    if (device == null) return;
    final res =
        await _request('POST', '/trial/end', {'device': device, 'kind': kind});
    if (res != null) _adopt(device, res.$2);
  }

  Future<TrialError?> _start(String item) async {
    final device = await _deviceId();
    if (device == null) return TrialError.offline;
    final res = await _request('POST', '/trial',
        {'device': device, 'item': item, ...await _phoneInfo()});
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
        final cached = TrialState.fromJson(
            (jsonDecode(raw) as Map).cast<String, Object?>());
        if (cached.device != null && cached.device == device) _set(cached);
      } on FormatException {
        // A corrupt cache is the same as none: the server answers next.
      }
    }
    await refresh();
  }

  /// Merge a server answer and persist it. Accepts both the full answer
  /// (`trials` by kind) and a single-trial answer (`kind` plus `trial`).
  void _adopt(String device, Map<String, Object?> body) {
    if (!ref.mounted) return;
    final serverNow = (body['now'] as num?)?.toInt();
    final trials = {...state.trials};
    final all = body['trials'];
    if (all is Map) {
      trials
        ..clear()
        ..addAll({
          for (final e in all.entries)
            if (e.value is Map)
              e.key as String:
                  Trial.fromJson((e.value as Map).cast<String, Object?>()),
        });
    }
    final one = body['trial'];
    final kind = body['kind'];
    if (kind is String && one is Map) {
      trials[kind] = Trial.fromJson(one.cast<String, Object?>());
    }

    final converted = {...state.converted};
    for (final e in [
      if (all is Map) ...all.entries,
      if (kind is String && one is Map) MapEntry(kind, one)
    ]) {
      if (e.value is Map && (e.value as Map)['converted'] == true) {
        converted.add(e.key as String);
      }
    }

    _set(TrialState(
      device: device,
      enabled: body['enabled'] as bool? ?? state.enabled,
      hours: (body['hours'] as num?)?.toInt() ?? state.hours,
      kinds: body['kinds'] is List
          ? {...(body['kinds']! as List).whereType<String>()}
          : state.kinds,
      trials: trials,
      skew: serverNow == null
          ? state.skew
          : Duration(
              milliseconds: serverNow - DateTime.now().millisecondsSinceEpoch),
      converted: converted,
      distro: state.distro,
    ));
  }

  /// Publish [next], persist it, arm the timer for the next ending, and tell
  /// native when the distro it may treat as owned has changed.
  void _set(TrialState next) {
    final skuBefore = state.activeDistroSku;
    state = next;
    if (next.device != null) {
      unawaited(ref
          .read(prefsStoreProvider)
          .write(_cacheKey, jsonEncode(next.toJson())));
    }
    _end?.cancel();
    final wait = next.nextEnd;
    if (wait != null) {
      // A fresh copy re-evaluates `active` for every watcher at the minute
      // the day is up, so icons and distro fall back without a restart.
      _end = Timer(wait + const Duration(seconds: 1), () {
        if (ref.mounted) _set(state.copyWith());
      });
    }
    if (next.activeDistroSku != skuBefore) {
      unawaited(pushNativeEntitlements(ref));
    }
  }

  /// Report a purchase after the trial of [kind], once.
  Future<void> reportConverted(String kind) async {
    final s = state;
    if (s.device == null ||
        !s.trials.containsKey(kind) ||
        s.converted.contains(kind)) {
      return;
    }
    // Marked here first: a buyer who is offline on the next cold start must
    // never be locked out because the report had not landed yet.
    _set(s.copyWith(converted: {...s.converted, kind}));
    await _request('POST', '/converted', {'device': s.device, 'kind': kind});
  }

  /// What kind of phone this is, for the panel's list of trials: model,
  /// Android version and app version. Nothing that identifies a person, and
  /// an empty map when the plugins cannot answer.
  Future<Map<String, String>> _phoneInfo() async {
    if (_phone != null) return _phone!;
    final info = <String, String>{};
    try {
      final a = await DeviceInfoPlugin().androidInfo;
      final maker = a.manufacturer.trim();
      final model = a.model.trim();
      final name = model.toLowerCase().startsWith(maker.toLowerCase())
          ? model
          : '$maker $model'.trim();
      if (name.isNotEmpty) info['model'] = name;
      info['os'] = 'Android ${a.version.release} (API ${a.version.sdkInt})';
    } catch (_) {
      // Not Android, or the plugin failed: the trial works without it.
    }
    try {
      final app = await ref.read(appVersionProvider.future);
      if (app.isNotEmpty) info['app'] = app;
    } catch (_) {
      // Same: optional.
    }
    return _phone = info;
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

  /// One JSON request. Null when the server could not be reached or did not
  /// answer JSON; a refusal with a body still returns it, so the caller sees
  /// the trial that is already on record.
  Future<(int, Map<String, Object?>)?> _request(
      String method, String path, Map<String, Object?>? body) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final req = await client
          .openUrl(method, Uri.parse('$_base$path'))
          .timeout(_timeout);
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

final trialProvider =
    NotifierProvider<TrialNotifier, TrialState>(TrialNotifier.new);

/// Whether [styleId] may be worn right now: free, owned, or this phone's
/// running trial. The one gate the icon resolver and the Styles page share.
final studioWearableProvider = Provider.family<bool, String>((ref, styleId) {
  final style = studioStyleIn(ref.watch(studioStylesProvider), styleId);
  if (style == null) {
    // A worn drop while the drop list is still loading on a cold start: an
    // owner keeps wearing it rather than flashing the distro's own look.
    return ref.watch(studioDropsLoadingProvider) &&
        ref.watch(studioUnlockedProvider);
  }
  if (style.free) return true;
  final trying = ref.watch(trialProvider.select((t) => t.wearing(styleId)));
  if (trying) return true;

  // ─── PLAY HAS NOT ANSWERED YET: KEEP WHAT WAS SAVED ────────────────────
  //
  // On a cold start the owned set is empty until Play's billing service
  // connects, which takes a moment online and never ends offline. Checking
  // ownership then dropped every paid style to the distro's own icons on
  // each restart, and kept it there with no network. A style is a look, not
  // a download, so until Play answers the saved choice stands, unless this
  // phone's own trial record already says its day with this style is over.
  final known = ref.watch(ownedSkusProvider.select((o) => o.hasValue));
  if (!known) {
    final trialOver = ref.watch(trialProvider.select(
      (t) => t.trials[kStudioTrial]?.item == studioTrialItem(styleId),
    ));
    return !trialOver;
  }
  return ref.watch(studioUnlockedProvider);
});

/// The distro whose trial is over and which this phone does not own, or null.
///
/// The one gate for distros: the theme engine wears [DistroTrialInfo.previousThemeId]
/// in its place, and the catalogue shows its card as locked even though the
/// pack is still on disk.
final distroTrialLockProvider = Provider<DistroTrialInfo?>((ref) {
  final info = ref.watch(trialProvider.select((t) => t.distro));
  if (info == null) return null;
  final ended =
      ref.watch(trialProvider.select((t) => t.distroTrialEnded(info.packId)));
  if (!ended) return null;
  final owned = ref.watch(ownedSkusProvider).asData?.value ?? const <String>{};
  if (owned.contains(info.sku) || owned.contains(kAllDistrosSku)) return null;

  // ─── CONVERTED MEANS BOUGHT ONCE, NOT OWNED NOW ─────────────────────────
  //
  // The flag is a sales figure for the panel and is never cleared, so it used
  // to keep the distro unlocked for good, refund or not. It only bridges the
  // moments before Play answers (a cold start offline), so a buyer is never
  // dropped back to their old distro by a missing network. Once Play has
  // answered, the owned set above is the only judge.
  final converted = ref.watch(
    trialProvider.select((t) => t.converted.contains(kDistroTrial)),
  );
  if (converted && !ref.watch(playConfirmedProvider)) return null;
  return info;
});

/// Whether [packId] is an installed PAID pack this phone no longer owns.
///
/// ─── WHY A REFUND USED TO KEEP THE DISTRO ───────────────────────────────────
///
/// Ownership is checked before the bytes are handed over, and nowhere after.
/// The theme engine loads whatever is installed, so a buyer who was refunded,
/// or charged back, kept the distro on disk and applied for good. This is the
/// second gate beside [distroTrialLockProvider], and the theme engine reads
/// both where every route to a distro passes through.
///
/// ─── IT LOCKS ONLY WHEN BOTH SIDES AGREE ───────────────────────────────────
///
/// Native decides availability (`PackInfo.unlocked`, from
/// `CdnIndex.isAvailable`, bundles included) and that rule is not re-derived
/// here. But the catalogue is
/// a snapshot: it can be read before the first entitlement push lands, and then
/// says "locked" for something the user owns. So the owned set is consulted as
/// well, and it can only ever VETO a lock, never cause one. A disagreement
/// therefore errs toward the paying user, and the next catalogue read settles
/// it.
///
/// Nothing is locked before Play has answered ([playConfirmedProvider]): an
/// empty set then means "not known yet", not "owns nothing".
final paidPackLockedProvider = Provider.family<bool, String>((ref, packId) {
  if (!ref.watch(playConfirmedProvider)) return false;

  final packs = ref.watch(catalogueProvider).value ?? const <PackInfo>[];
  PackInfo? pack;
  for (final p in packs) {
    if (p.packId == packId) pack = p;
  }
  final sku = pack?.sku;
  if (pack == null || sku == null || sku.isEmpty) return false;
  if (pack.installedVersion <= 0 || pack.unlocked) return false;

  final owned = {
    ...?ref.watch(ownedSkusProvider).value,
    if (ref.watch(trialProvider.select((t) => t.activeDistroSku)) case final s?)
      s,
  };
  if (owned.contains(sku)) return false;
  final bundles = ref.watch(bundlesProvider).value ?? const <BundleInfo>[];
  for (final b in bundles) {
    if (owned.contains(b.sku) &&
        (b.grantsAll || b.grantedPackIds.contains(packId))) {
      return false;
    }
  }
  return true;
});

/// Everything native must treat as owned: what Play says, debug unlocks, and
/// the distro on trial. Every push to native goes through here, so a purchase
/// of something else never takes the trial pack away mid-day.
Set<String> nativeEntitlements(Ref ref, Set<String> owned) => {
      ...owned,
      ...ref.read(debugUnlocksProvider),
      if (ref.read(trialProvider).activeDistroSku case final sku?) sku,
    };

/// Push the full owned set to native now. The push also re-reads the
/// catalogue, so cards lock and unlock with it.
Future<void> pushNativeEntitlements(Ref ref) async {
  final owned = ref.read(entitlementServiceProvider).ownedNow;
  await ref
      .read(packActionsProvider)
      .pushEntitlements(nativeEntitlements(ref, owned));
}

/// Reports a purchase made after a trial, once per kind, for the panel's
/// "Bought after" figure. Watched from `_Root` so it runs for the life of the
/// process; it is its own provider so the trial state never depends on
/// ownership (see [TrialNotifier.build]).
final trialConversionWatchProvider = Provider<void>((ref) {
  final trials = ref.read(trialProvider.notifier);
  ref.listen<bool>(studioUnlockedProvider, (_, owned) {
    if (owned) unawaited(trials.reportConverted(kStudioTrial));
  }, fireImmediately: true);
  ref.listen<AsyncValue<Set<String>>>(ownedSkusProvider, (_, next) {
    final owned = next.asData?.value ?? const <String>{};
    final sku = ref.read(trialProvider).distro?.sku;
    if (sku != null &&
        (owned.contains(sku) || owned.contains(kAllDistrosSku))) {
      unawaited(trials.reportConverted(kDistroTrial));
    }
  }, fireImmediately: true);
});
