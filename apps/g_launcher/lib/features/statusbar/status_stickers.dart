/// Status bar stickers: the packs, the person's choice, and which file the
/// battery rider shows right now.
///
/// ─── THE APP SHIPS NONE OF THEM ─────────────────────────────────────────────
///
/// Packs arrive as a signed list from the CDN (`StatusStickers.kt`) and a pack's
/// files are downloaded only when it is worn or previewed. Nothing here adds to
/// the APK beyond this code.
///
/// ─── STILL, ALWAYS ──────────────────────────────────────────────────────────
///
/// Files are still images (SVG, PNG or WebP). A sticker changes only when the
/// battery state it stands for changes, which the bar already learns from the
/// shared stats poller, so wearing a pack costs no extra wake-ups.
library;

import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../icons/studio_styles.dart' show studioUnlockedProvider;

/// What a pack file is for. Mirrored in `StatusStickers.ROLES`.
abstract final class StickerRole {
  /// Stands beside the clock.
  static const buddy = 'buddy';

  /// Sits on the battery: the everyday face.
  static const rider = 'rider';

  /// On the battery from [happyFrom] percent.
  static const happy = 'happy';

  /// On the battery below [sleepyBelow] percent.
  static const sleepy = 'sleepy';

  /// On the battery while plugged in.
  static const charging = 'charging';

  /// Dress the bar rather than ride the battery.
  static const battery = 'battery';
  static const background = 'background';
  static const wifi = 'wifi';
  static const cell = 'cell';
  static const mute = 'mute';

  static const happyFrom = 80;
  static const sleepyBelow = 20;

  /// The rider's role for a battery state. Charging wins over the level,
  /// because it changes what a low number means.
  static String forBattery({required int? percent, required bool charging}) {
    if (charging) return StickerRole.charging;
    if (percent == null) return rider;
    if (percent < sleepyBelow) return sleepy;
    if (percent >= happyFrom) return happy;
    return rider;
  }
}

/// Which characters a person wants on the bar.
abstract final class StickerCharacters {
  static const both = 'both';
  static const buddy = 'buddy';
  static const rider = 'rider';
  static const all = [both, buddy, rider];
}

/// One verified pack, as the phone holds it.
class StickerPack {
  const StickerPack({
    required this.id,
    required this.version,
    required this.from,
    required this.free,
    required this.accent,
    required this.names,
    required this.defaultFor,
    required this.files,
    required this.dir,
    this.bar = BarStyle.standard,
    this.category = 'cute',
  });

  final String id;
  final int version;

  /// The day phones start showing it. Packs can be published ahead.
  final DateTime from;
  final bool free;
  final Color accent;
  final Map<String, String> names;

  /// Distro ids that wear this pack until the person picks another.
  final List<String> defaultFor;

  /// Role to file name inside [dir].
  final Map<String, String> files;

  /// The local folder when this version's files are on the phone.
  final String? dir;

  /// Background, battery, icons and clock. Defaults to the plain look.
  final BarStyle bar;

  /// The picker's shelf: `cute`, `linux` or `seasonal`.
  final String category;

  String name(String languageCode) => names[languageCode] ?? names['en'] ?? id;

  bool liveOn(DateTime day) => !from.isAfter(day);

  bool has(String role) => files.containsKey(role);

  /// The file for [role] inside [folder]. A missing mood falls back to the
  /// everyday rider; the bar's own roles have no fallback.
  String? fileIn(String folder, String role) {
    const moods = {StickerRole.happy, StickerRole.sleepy, StickerRole.charging};
    final name =
        files[role] ?? (moods.contains(role) ? files[StickerRole.rider] : null);
    return name == null ? null : '$folder/$name';
  }

  static StickerPack? fromJson(Map<String, dynamic> j) {
    try {
      final parts = (j['from'] as String).split('-').map(int.parse).toList();
      final hex = int.parse((j['accent'] as String).substring(1), radix: 16);
      return StickerPack(
        id: j['id'] as String,
        version: j['version'] as int,
        from: DateTime(parts[0], parts[1], parts[2]),
        free: j['tier'] == 'free',
        accent: Color(0xFF000000 | hex),
        names: (j['names'] as Map).cast<String, String>(),
        defaultFor: (j['defaultFor'] as List).cast<String>(),
        files: (j['files'] as Map).cast<String, String>(),
        dir: j['dir'] as String?,
        bar: BarStyle.fromJson(j['bar'] as Map<String, dynamic>? ?? const {}),
        category: j['category'] as String? ?? 'cute',
      );
    } catch (_) {
      // Native already verified the list; a pack this build cannot read is
      // skipped rather than taking the others down with it.
      return null;
    }
  }
}

Color? _hex(Object? v) {
  if (v is! String || v.length != 7) return null;
  final n = int.tryParse(v.substring(1), radix: 16);
  return n == null ? null : Color(0xFF000000 | n);
}

/// How a pack dresses the bar. Native has already reduced it to values this
/// build knows (`StatusStickers.parseBar`); anything absent is the plain look.
class BarStyle {
  const BarStyle({
    this.background = const BarBackground(),
    this.battery = const BatterySkin(),
    this.icons = const IconSkin(),
    this.clock = const ClockSkin(),
  });

  static const standard = BarStyle();

  final BarBackground background;
  final BatterySkin battery;
  final IconSkin icons;
  final ClockSkin clock;

  static BarStyle fromJson(Map<String, dynamic> j) => BarStyle(
        background: BarBackground.fromJson(
            j['background'] as Map<String, dynamic>? ?? const {}),
        battery: BatterySkin.fromJson(
            j['battery'] as Map<String, dynamic>? ?? const {}),
        icons:
            IconSkin.fromJson(j['icons'] as Map<String, dynamic>? ?? const {}),
        clock:
            ClockSkin.fromJson(j['clock'] as Map<String, dynamic>? ?? const {}),
      );
}

enum BarBackgroundKind { none, color, image }

class BarBackground {
  const BarBackground(
      {this.kind = BarBackgroundKind.none,
      this.color,
      this.alpha = 1,
      this.repeat = false});

  final BarBackgroundKind kind;
  final Color? color;
  final double alpha;

  /// Tile the image along the bar instead of covering it.
  final bool repeat;

  static BarBackground fromJson(Map<String, dynamic> j) => BarBackground(
        kind: BarBackgroundKind.values.asNameMap()[j['kind']] ??
            BarBackgroundKind.none,
        color: _hex(j['color']),
        alpha: (j['alpha'] as num?)?.toDouble() ?? 1,
        repeat: j['fit'] == 'repeat',
      );
}

enum BatteryStyle { pill, outline, segments, capsule, ascii, image, ring }

enum PercentPlace { inside, beside, none }

class BatterySkin {
  const BatterySkin({
    this.style = BatteryStyle.pill,
    this.frame,
    this.fill,
    this.low,
    this.text,
    this.percent = PercentPlace.inside,
    this.segments = 5,
    this.inset = const [0.08, 0.2, 0.14, 0.2],
  });

  final BatteryStyle style;

  /// Null colours fall back: frame and text to the bar ink, fill to the
  /// pack's accent, low to the universal low red.
  final Color? frame;
  final Color? fill;
  final Color? low;
  final Color? text;
  final PercentPlace percent;
  final int segments;

  /// This skin with the number moved, for the person's own override.
  BatterySkin withPercent(PercentPlace place) => BatterySkin(
        style: style,
        frame: frame,
        fill: fill,
        low: low,
        text: text,
        percent: place,
        segments: segments,
        inset: inset,
      );

  /// For [BatteryStyle.image]: where the level sits inside the frame image,
  /// as fractions of its size: left, top, right, bottom.
  final List<double> inset;

  static BatterySkin fromJson(Map<String, dynamic> j) {
    final inset =
        (j['inset'] as List?)?.map((e) => (e as num).toDouble()).toList();
    return BatterySkin(
      style: BatteryStyle.values.asNameMap()[j['style']] ?? BatteryStyle.pill,
      frame: _hex(j['frame']),
      fill: _hex(j['fill']),
      low: _hex(j['low']),
      text: _hex(j['text']),
      percent:
          PercentPlace.values.asNameMap()[j['percent']] ?? PercentPlace.inside,
      segments: (j['segments'] as num?)?.toInt() ?? 5,
      inset: inset != null && inset.length == 4
          ? inset
          : const [0.08, 0.2, 0.14, 0.2],
    );
  }
}

enum BarIconStyle { filled, rounded, outlined }

class IconSkin {
  const IconSkin({this.style = BarIconStyle.filled, this.color});

  final BarIconStyle style;

  /// Null is the bar ink (white on the wallpaper).
  final Color? color;

  static IconSkin fromJson(Map<String, dynamic> j) => IconSkin(
        style:
            BarIconStyle.values.asNameMap()[j['style']] ?? BarIconStyle.filled,
        color: _hex(j['color']),
      );
}

class ClockSkin {
  const ClockSkin({this.color, this.bold = false, this.mono = false});

  final Color? color;
  final bool bold;
  final bool mono;

  static ClockSkin fromJson(Map<String, dynamic> j) => ClockSkin(
        color: _hex(j['color']),
        bold: j['bold'] as bool? ?? false,
        mono: j['mono'] as bool? ?? false,
      );
}

/// Android's own status bar on this phone, read natively from System UI
/// (`SystemBarMetrics.kt`), in physical pixels. The bar starts as an exact
/// copy of it: same height, centre line, side padding and icon size.
@immutable
class AndroidBar {
  const AndroidBar({
    required this.heightPx,
    required this.padTopPx,
    required this.padStartPx,
    required this.padEndPx,
    required this.iconPx,
    required this.clockPx,
    required this.lowLevel,
    required this.hidden,
    this.measuredMidPx,
  });

  /// The row's centre as Android places it, when the phone reports one.
  final double? measuredMidPx;

  final double heightPx;
  final double padTopPx;
  final double padStartPx;
  final double padEndPx;
  final double iconPx;
  final double clockPx;

  /// Android's low battery level, percent.
  final int lowLevel;

  /// Icons this phone keeps out of its bar, by Android's slot names.
  final Set<String> hidden;

  /// Centre of the row, physical pixels from the top.
  double get midPx => measuredMidPx ?? padTopPx + (heightPx - padTopPx) / 2;

  static AndroidBar? fromJson(Object? j) {
    if (j is! Map) return null;
    double n(String k) => (j[k] as num?)?.toDouble() ?? 0;
    if (n('height') <= 0) return null;
    return AndroidBar(
      heightPx: n('height'),
      padTopPx: n('padTop'),
      padStartPx: n('padStart'),
      padEndPx: n('padEnd'),
      iconPx: n('icon'),
      clockPx: n('clock'),
      lowLevel: (j['low'] as num?)?.toInt() ?? 15,
      hidden: {for (final v in (j['hidden'] as List? ?? const [])) if (v is String) v},
      measuredMidPx: (j['mid'] as num?)?.toDouble(),
    );
  }
}

/// The verified list plus the device facts the bar needs.
class StickerCatalogue {
  const StickerCatalogue({
    required this.barHeightPx,
    required this.packs,
    this.androidBar,
    this.studioIconSets = defaultStudioIconSets,
    this.studioBatteryShapes = const {},
  });

  static const empty = StickerCatalogue(barHeightPx: 0, packs: []);

  /// Studio until the admin says otherwise.
  static const defaultStudioIconSets = {IconSet.hyperos};

  /// Icon sets and battery shapes that need Studio, as set in the admin.
  final Set<String> studioIconSets;
  final Set<String> studioBatteryShapes;

  /// Android's status bar height in physical pixels; 0 when unknown.
  final int barHeightPx;

  /// Android's own bar measurements; null on builds that do not send them.
  final AndroidBar? androidBar;
  final List<StickerPack> packs;

  static Set<String>? _names(Object? studio, String key) {
    if (studio is! Map) return null;
    final list = studio[key];
    return list is List ? {for (final v in list) if (v is String) v} : null;
  }

  static StickerCatalogue parse(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return StickerCatalogue(
        barHeightPx: (j['barHeightPx'] as num?)?.toInt() ?? 0,
        androidBar: AndroidBar.fromJson(j['androidBar']),
        studioIconSets: _names(j['studio'], 'iconSets') ?? defaultStudioIconSets,
        studioBatteryShapes: _names(j['studio'], 'batteryShapes') ?? const {},
        packs: [
          for (final p in (j['packs'] as List? ?? const []))
            if (p is Map<String, dynamic>) StickerPack.fromJson(p),
        ].nonNulls.toList(),
      );
    } catch (_) {
      return empty;
    }
  }
}

class StickerCatalogueNotifier extends AsyncNotifier<StickerCatalogue> {
  @override
  Future<StickerCatalogue> build() => _load(refresh: false);

  /// Fetch the signed list (a 304 when nothing changed). Called when the
  /// Status bar page opens, never on a timer.
  Future<void> refresh() async {
    final next = await _load(refresh: true);
    state = AsyncData(next);
  }

  Future<StickerCatalogue> _load({required bool refresh}) async {
    try {
      final raw =
          await ref.read(launcherHostApiProvider).statusStickers(refresh);
      return StickerCatalogue.parse(raw);
    } catch (_) {
      return StickerCatalogue.empty;
    }
  }
}

final stickerCatalogueProvider =
    AsyncNotifierProvider<StickerCatalogueNotifier, StickerCatalogue>(
  StickerCatalogueNotifier.new,
);

/// The local folder of pack [id], downloading it first when needed. Null when
/// it cannot be had (offline on first use, or a file failed its hash).
final stickerFilesProvider =
    FutureProvider.family<String?, String>((ref, id) async {
  final cat = await ref.watch(stickerCatalogueProvider.future);
  final pack = cat.packs.firstWhereOrNull((p) => p.id == id);
  if (pack == null) return null;
  if (pack.dir != null) return pack.dir;
  try {
    final dir = await ref.read(launcherHostApiProvider).statusStickerFiles(id);
    return dir.isEmpty ? null : dir;
  } catch (_) {
    return null;
  }
});

/// What the person chose. Global, like the icon shape: a sticker is a taste,
/// not a property of the distro being imitated.
class StickerPrefs {
  const StickerPrefs({
    this.enabled = false,
    this.packId,
    this.size = defaultSize,
    this.characters = StickerCharacters.both,
    this.percent,
    this.whiteIcons = false,
    this.notifications = true,
    this.appColours = false,
    this.maxIcons = 3,
    this.overAppsMode = OverAppsMode.off,
    this.riderNudge = 0,
    this.batteryShape = BatteryShape.pack,
    this.motion = false,
    this.iconSet = IconSet.android,
    this.noteStyle = NoteStyle.icons,
    this.showWifi = true,
    this.showSignal = true,
    this.showSound = true,
    this.showBluetooth = true,
    this.showDnd = true,
    this.showAlarm = true,
    this.showVpn = true,
    this.showAirplane = true,
    this.showHotspot = true,
    this.showLocation = false,
    this.showNetworkType = false,
    this.clockWeight = ClockWeight.pack,
    this.clockFont = ClockFont.pack,
    this.background = BarColourChoice.app,
    this.barOpacity,
  });

  static const defaultSize = 26.0;
  static const minSize = 18.0;
  static const maxSize = 36.0;

  /// The three sizes the picker offers.
  static const sizes = {'small': 20.0, 'medium': 26.0, 'large': 32.0};

  /// How many notification icons the bar may show before a count.
  static const iconLimits = [2, 3, 5];

  final bool enabled;

  /// Null wears the distro's default pack, else the first free one.
  final String? packId;

  /// Sticker height in logical pixels.
  final double size;

  /// One of [StickerCharacters].
  final String characters;

  /// Where the battery number goes, over the pack's choice: `inside`,
  /// `beside` or `none`. Null keeps the pack's.
  final String? percent;

  /// Draw the status icons and clock white rather than in the pack's colour.
  final bool whiteIcons;

  /// Notification icons after the clock.
  final bool notifications;

  /// Tint them with each app's own colour instead of the bar's ink.
  final bool appColours;

  /// One of [iconLimits].
  final int maxIcons;

  /// Draw the bar over other apps too (through the gesture service).
  /// What other apps get: nothing, the pack's stickers on Android's own
  /// bar, or (advanced) the whole themed bar drawn over Android's.
  final String overAppsMode;

  /// True when anything is drawn over other apps.
  bool get overApps => overAppsMode != OverAppsMode.off;

  /// Fine tune, in dp, for the rider over Android's battery in other apps.
  /// Positive moves it left. See [riderNudgeRange].
  final double riderNudge;

  static const riderNudgeRange = 16.0;

  /// The battery's shape: the pack's, this phone's own skin (Match my
  /// phone), or iOS. One of [BatteryShape].
  final String batteryShape;

  bool get phoneBattery => batteryShape == BatteryShape.phone;

  /// The Wi-Fi, signal and clock style. One of [IconSet].
  final String iconSet;

  /// Notifications after the clock, as Samsung's own setting offers: one of
  /// [NoteStyle]. `none` hides them whatever [notifications] says.
  final String noteStyle;

  /// How solid the bar's background is on the desktop, 0 (see-through) to
  /// 1. Null follows the pack. In apps the bar stays solid so Android's own
  /// icons underneath never show through.
  final double? barOpacity;

  /// Per indicator, as Android's own "Status bar icons" lets you hide them.
  final bool showWifi;
  final bool showSignal;
  final bool showSound;
  final bool showBluetooth;
  final bool showDnd;
  final bool showAlarm;
  final bool showVpn;
  final bool showAirplane;
  final bool showHotspot;
  final bool showLocation;

  /// 4G/5G beside the signal. Needs the phone-state permission.
  final bool showNetworkType;

  /// One of [ClockWeight]; `pack` keeps the pack's own.
  final String clockWeight;

  /// One of [ClockFont]; `pack` keeps the pack's own.
  final String clockFont;

  /// The bar's background in other apps: the app's own colour (sampled, so
  /// the bar looks transparent) or the pack's. One of [BarColourChoice].
  final String background;

  /// Phase 5, opt in: the rider bobs gently. Never drawn with the screen off.
  final bool motion;

  bool get showBuddy => characters != StickerCharacters.rider;
  bool get showRider => characters != StickerCharacters.buddy;

  /// The named size nearest [size].
  String get sizeName => sizes.entries
      .reduce(
          (a, b) => (a.value - size).abs() <= (b.value - size).abs() ? a : b)
      .key;

  StickerPrefs copyWith({
    bool? enabled,
    String? packId,
    bool clearPack = false,
    double? size,
    String? characters,
    String? percent,
    bool clearPercent = false,
    bool? whiteIcons,
    bool? notifications,
    bool? appColours,
    int? maxIcons,
    String? overAppsMode,
    double? riderNudge,
    String? batteryShape,
    bool? motion,
    String? iconSet,
    String? noteStyle,
    bool? showWifi,
    bool? showSignal,
    bool? showSound,
    bool? showBluetooth,
    bool? showDnd,
    bool? showAlarm,
    bool? showVpn,
    bool? showAirplane,
    bool? showHotspot,
    bool? showLocation,
    bool? showNetworkType,
    String? clockWeight,
    String? clockFont,
    String? background,
    double? barOpacity,
    bool clearBarOpacity = false,
  }) =>
      StickerPrefs(
        enabled: enabled ?? this.enabled,
        packId: clearPack ? null : (packId ?? this.packId),
        size: size ?? this.size,
        characters: characters ?? this.characters,
        percent: clearPercent ? null : (percent ?? this.percent),
        whiteIcons: whiteIcons ?? this.whiteIcons,
        notifications: notifications ?? this.notifications,
        appColours: appColours ?? this.appColours,
        maxIcons: maxIcons ?? this.maxIcons,
        overAppsMode: overAppsMode ?? this.overAppsMode,
        riderNudge: riderNudge ?? this.riderNudge,
        batteryShape: batteryShape ?? this.batteryShape,
        motion: motion ?? this.motion,
        iconSet: iconSet ?? this.iconSet,
        noteStyle: noteStyle ?? this.noteStyle,
        showWifi: showWifi ?? this.showWifi,
        showSignal: showSignal ?? this.showSignal,
        showSound: showSound ?? this.showSound,
        showBluetooth: showBluetooth ?? this.showBluetooth,
        showDnd: showDnd ?? this.showDnd,
        showAlarm: showAlarm ?? this.showAlarm,
        showVpn: showVpn ?? this.showVpn,
        showAirplane: showAirplane ?? this.showAirplane,
        showHotspot: showHotspot ?? this.showHotspot,
        showLocation: showLocation ?? this.showLocation,
        showNetworkType: showNetworkType ?? this.showNetworkType,
        clockWeight: clockWeight ?? this.clockWeight,
        clockFont: clockFont ?? this.clockFont,
        background: background ?? this.background,
        barOpacity: clearBarOpacity ? null : (barOpacity ?? this.barOpacity),
      );

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        if (packId != null) 'packId': packId,
        'size': size,
        'characters': characters,
        if (percent != null) 'percent': percent,
        'whiteIcons': whiteIcons,
        'notifications': notifications,
        'appColours': appColours,
        'maxIcons': maxIcons,
        'overAppsMode': overAppsMode,
        'riderNudge': riderNudge,
        'batteryShape': batteryShape,
        'motion': motion,
        'iconSet': iconSet,
        'noteStyle': noteStyle,
        'showWifi': showWifi,
        'showSignal': showSignal,
        'showSound': showSound,
        'showBluetooth': showBluetooth,
        'showDnd': showDnd,
        'showAlarm': showAlarm,
        'showVpn': showVpn,
        'showAirplane': showAirplane,
        'showHotspot': showHotspot,
        'showLocation': showLocation,
        'showNetworkType': showNetworkType,
        'clockWeight': clockWeight,
        'clockFont': clockFont,
        'background': background,
        if (barOpacity != null) 'barOpacity': barOpacity,
      };

  static StickerPrefs fromJson(Map<String, dynamic> j) => StickerPrefs(
        enabled: j['enabled'] as bool? ?? false,
        packId: j['packId'] as String?,
        size: ((j['size'] as num?)?.toDouble() ?? defaultSize)
            .clamp(minSize, maxSize),
        characters: StickerCharacters.all.contains(j['characters'])
            ? j['characters'] as String
            : StickerCharacters.both,
        percent: const ['inside', 'beside', 'none'].contains(j['percent'])
            ? j['percent'] as String
            : null,
        whiteIcons: j['whiteIcons'] as bool? ?? false,
        notifications: j['notifications'] as bool? ?? true,
        appColours: j['appColours'] as bool? ?? false,
        maxIcons: iconLimits.contains(j['maxIcons']) ? j['maxIcons'] as int : 3,
        // Older builds stored a switch for the full bar; it now means
        // stickers, the mode that keeps Android's own bar.
        overAppsMode: OverAppsMode.parse(j['overAppsMode'] as String?) ??
            ((j['overApps'] as bool? ?? false) ? OverAppsMode.stickers : OverAppsMode.off),
        riderNudge: ((j['riderNudge'] as num?)?.toDouble() ?? 0)
            .clamp(-StickerPrefs.riderNudgeRange, StickerPrefs.riderNudgeRange),
        // Older builds stored Match my phone as a switch.
        batteryShape: BatteryShape.all.contains(j['batteryShape'])
            ? j['batteryShape'] as String
            : ((j['phoneBattery'] as bool? ?? false) ? BatteryShape.phone : BatteryShape.pack),
        motion: j['motion'] as bool? ?? false,
        iconSet: IconSet.all.contains(j['iconSet']) ? j['iconSet'] as String : IconSet.android,
        noteStyle: NoteStyle.all.contains(j['noteStyle']) ? j['noteStyle'] as String : NoteStyle.icons,
        showWifi: j['showWifi'] as bool? ?? true,
        showSignal: j['showSignal'] as bool? ?? true,
        showSound: j['showSound'] as bool? ?? true,
        showBluetooth: j['showBluetooth'] as bool? ?? true,
        showDnd: j['showDnd'] as bool? ?? true,
        showAlarm: j['showAlarm'] as bool? ?? true,
        showVpn: j['showVpn'] as bool? ?? true,
        showAirplane: j['showAirplane'] as bool? ?? true,
        showHotspot: j['showHotspot'] as bool? ?? true,
        showLocation: j['showLocation'] as bool? ?? false,
        showNetworkType: j['showNetworkType'] as bool? ?? false,
        clockWeight: ClockWeight.all.contains(j['clockWeight']) ? j['clockWeight'] as String : ClockWeight.pack,
        clockFont: ClockFont.all.contains(j['clockFont']) ? j['clockFont'] as String : ClockFont.pack,
        background: BarColourChoice.all.contains(j['background'])
            ? j['background'] as String
            : BarColourChoice.app,
        barOpacity: (j['barOpacity'] as num?)?.toDouble().clamp(0.0, 1.0),
      );
}

/// ─── ITS OWN KEY, NOT A PREFS FIELD ─────────────────────────────────────────
///
/// Global by nature and never per theme, so it needs none of the promotion
/// machinery in GlobalPrefs, the reasoning `HiddenLockNotifier` gives.
class StickerPrefsNotifier extends AsyncNotifier<StickerPrefs> {
  static const storageKey = 'statusBar.stickers.v1';

  @override
  Future<StickerPrefs> build() async {
    final raw = await ref.watch(prefsStoreProvider).read(storageKey);
    if (raw == null) return const StickerPrefs();
    try {
      return StickerPrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const StickerPrefs();
    }
  }

  Future<void> set(StickerPrefs next) async {
    state = AsyncData(next);
    await ref
        .read(prefsStoreProvider)
        .write(storageKey, jsonEncode(next.toJson()));
  }
}

final stickerPrefsProvider =
    AsyncNotifierProvider<StickerPrefsNotifier, StickerPrefs>(
  StickerPrefsNotifier.new,
);

/// Packs this person can wear today, in published order.
List<StickerPack> wearablePacks(StickerCatalogue cat,
    {required bool studio, DateTime? now}) {
  final t = now ?? DateTime.now();
  final today = DateTime(t.year, t.month, t.day);
  return [
    for (final p in cat.packs)
      if (p.liveOn(today) && (p.free || studio)) p,
  ];
}

/// The pack on the bar: the person's pick, else this distro's default, else
/// the first free pack.
StickerPack? wornPack(
  StickerCatalogue cat,
  StickerPrefs prefs, {
  required String themeId,
  required bool studio,
}) {
  final live = wearablePacks(cat, studio: studio);
  if (live.isEmpty) return null;
  final picked = prefs.packId;
  if (picked != null) {
    final p = live.firstWhereOrNull((p) => p.id == picked);
    if (p != null) return p;
  }
  return live.firstWhereOrNull((p) => p.defaultFor.contains(themeId)) ??
      live.firstWhereOrNull((p) => p.free) ??
      live.first;
}

/// The pack the custom bar wears for [themeId], or null when the bar is off.
///
/// Read synchronously from already-loaded values: the desktop's build must not
/// wait on storage, so the bar simply appears a frame later on a cold start.
final wornStickerPackProvider =
    Provider.family<StickerPack?, String>((ref, themeId) {
  final prefs = ref.watch(stickerPrefsProvider).value;
  if (prefs == null || !prefs.enabled) return null;
  final cat = ref.watch(stickerCatalogueProvider).value;
  if (cat == null) return null;
  return wornPack(cat, prefs,
      themeId: themeId, studio: ref.watch(studioUnlockedProvider));
});

/// Match my phone: the battery skins of the phone families most people here
/// carry, close copies drawn with the bar's own shapes. Null for a family
/// without a preset, which keeps the pack's battery.
BatterySkin? phoneBatterySkin(String family) => switch (family) {
      // One UI: grey pill, light level, the number inside.
      'samsung' => const BatterySkin(
          style: BatteryStyle.capsule,
          frame: Color(0xFF9A9AA0), // theme-exempt: One UI battery grey
          fill: Color(0xFFE8E8EC), // theme-exempt: One UI battery level
          text: Color(0xFF14161B), // theme-exempt: One UI battery number
        ),
      // HiOS and XOS: a thin outline, the percentage beside it.
      'transsion' => const BatterySkin(
          style: BatteryStyle.outline,
          frame: Color(0xFFFFFFFF), // theme-exempt: HiOS outline
          fill: Color(0xFFFFFFFF), // theme-exempt: HiOS level
          percent: PercentPlace.beside,
        ),
      // HyperOS: soft outline, the number inside the level.
      'xiaomi' => const BatterySkin(
          style: BatteryStyle.outline,
          frame: Color(0x80FFFFFF), // theme-exempt: HyperOS outline
          fill: Color(0xFFFFFFFF), // theme-exempt: HyperOS level
          text: Color(0xFF14161B), // theme-exempt: HyperOS number
        ),
      // ColorOS, realme UI, OxygenOS: outline, light level, number beside.
      'oppo' => const BatterySkin(
          style: BatteryStyle.outline,
          frame: Color(0xFFFFFFFF), // theme-exempt: ColorOS outline
          fill: Color(0xD9FFFFFF), // theme-exempt: ColorOS level
          percent: PercentPlace.beside,
        ),
      _ => null,
    };

/// The battery the bar draws: the pack's or this phone's, then the person's
/// own choice of where the number goes.
BatterySkin resolveBatterySkin(StickerPack pack, StickerPrefs prefs, String family) {
  final base = switch (prefs.batteryShape) {
        BatteryShape.phone => phoneBatterySkin(family),
        // The native bar draws the real iOS battery; Flutter's fallback and
        // the previews show the nearest shape it has.
        BatteryShape.ios => const BatterySkin(style: BatteryStyle.capsule),
        BatteryShape.ring => const BatterySkin(style: BatteryStyle.ring),
        _ => null,
      } ??
      pack.bar.battery;
  final place = prefs.percent;
  return place == null ? base : base.withPercent(PercentPlace.values.byName(place));
}

/// The choices for [StickerPrefs.overAppsMode].
abstract final class OverAppsMode {
  static const off = 'off';

  /// Android's own bar stays; the buddy sits by the camera and the rider on
  /// Android's battery. The default when turned on.
  static const stickers = 'stickers';

  /// Advanced: the whole themed bar covers Android's.
  static const full = 'full';

  static const all = [off, stickers, full];

  static String? parse(String? v) => all.contains(v) ? v : null;
}

/// The choices for [StickerPrefs.batteryShape].
abstract final class BatteryShape {
  static const pack = 'pack';
  static const phone = 'phone';
  static const ios = 'ios';
  static const ring = 'ring';
  static const all = [pack, phone, ios, ring];
}

/// The choices for [StickerPrefs.clockWeight].
abstract final class ClockWeight {
  static const pack = 'pack';
  static const light = 'light';
  static const regular = 'regular';
  static const bold = 'bold';
  static const all = [pack, light, regular, bold];
}

/// The choices for [StickerPrefs.clockFont].
abstract final class ClockFont {
  static const pack = 'pack';
  static const system = 'system';
  static const mono = 'mono';
  static const condensed = 'condensed';
  static const serif = 'serif';
  static const all = [pack, system, mono, condensed, serif];
}

/// The choices for [StickerPrefs.iconSet]. HyperOS follows (spec, 9 Dec).
abstract final class IconSet {
  static const android = 'android';
  static const ios = 'ios';
  static const hyperos = 'hyperos';
  static const all = [android, ios, hyperos];
}

/// The choices for [StickerPrefs.noteStyle], as Samsung's own setting.
abstract final class NoteStyle {
  static const icons = 'icons';
  static const dot = 'dot';

  /// The launcher's own badge style, colour and transparency, with the
  /// number of apps waiting.
  static const badge = 'badge';
  static const none = 'none';
  static const all = [icons, dot, badge, none];
}

/// The choices for [StickerPrefs.background]. Not [BarBackground], which is
/// a pack's own background.
abstract final class BarColourChoice {
  static const app = 'app';
  static const pack = 'pack';
  static const all = [app, pack];
}
