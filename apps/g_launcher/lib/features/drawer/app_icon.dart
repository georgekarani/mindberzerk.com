import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cdn/pack_repository.dart';
import '../../data/prefs/new_apps.dart';
import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../../design/theme_mark.dart';
import '../../engine/effective_theme.dart';
import '../../platform/launcher_api.g.dart';
import '../../system/notification_badges.dart';
import 'new_app_dot.dart';
import '../../design/held_app.dart';

/// Dart-side icon access, through Flutter's own [ImageCache].
///
/// ─── WHY AN ImageProvider AND NOT A FutureProvider ──────────────────────────
///
/// This used to be an auto-disposing `FutureProvider.family` of PNG bytes fed
/// to `Image.memory`. Closing the drawer unwatched every icon, so every open
/// paid for it again: one Pigeon round trip per app, a SHA-1 cache key on the
/// Android main thread, and a fresh PNG decode, because `Image.memory` keys the
/// image cache on the identity of a new `Uint8List`. Until each one landed the
/// tile drew nothing, which is the grid filling in over a second or two.
///
/// [AppIconImage] is keyed by [IconRequest], so the DECODED image stays in
/// Flutter's [ImageCache] between opens. A reopened drawer resolves every icon
/// synchronously, with no channel traffic and no decode. Native keeps its own
/// tiers for the first open after a process start.
///
/// ─── THIS FILE HAD A TWIN AT `features/icons/app_icon.dart` ─────────────────
///
/// The twin held the [IconRequest.cacheId] fix below and NOTHING IMPORTED IT.
/// Eight files import this path; zero imported that one. So the fix existed, was
/// correct, was carefully documented, and had never executed — every icon on
/// every device was served from a family keyed on `(componentKey, sizePx)`
/// alone.
///
/// That is the worst shape a bug can take in this codebase, and it is the third
/// instance of it: written, right, unwired. `IconPackPage`, `ThemeSource` and
/// this. When something here looks finished, check that something imports it.

class AppIconImage extends ImageProvider<IconRequest> {
  const AppIconImage(this.request, this.api, {this.measureFill = false});

  final IconRequest request;
  final LauncherHostApi api;

  /// Measure the artwork margin while decoding (see [fillOf]). Phone homes only.
  final bool measureFill;

  /// Fill scales measured at decode time, keyed like the image itself.
  ///
  /// Kept beside the image cache rather than in it because [ImageInfo] has no
  /// room for it. Bounded: the oldest entry goes first, and an icon whose
  /// scale was dropped while its image stayed cached draws at 1.0, which is
  /// the correct size, only with its margin.
  static final Map<IconRequest, double> _fill = <IconRequest, double>{};
  static const int _fillCap = 4096;

  /// The measured fill scale for [request], or null before its first decode.
  static double? fillOf(IconRequest request) => _fill[request];

  @override
  Future<IconRequest> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<IconRequest>(request);

  @override
  ImageStreamCompleter loadImage(
          IconRequest key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load(key, decode));

  Future<ImageInfo> _load(IconRequest key, ImageDecoderCallback decode) async {
    final bytes = await api.getIcon(key.componentKey, key.sizePx);
    // A failed load is not cached by ImageCache, so the next build asks again.
    if (bytes == null) throw StateError('No icon for ${key.componentKey}');

    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(buffer);
    final frame = await codec.getNextFrame();
    codec.dispose();

    // Measured once per decoded icon, before the frame is published, so the
    // first frame the tile sees already has its scale.
    if (measureFill && !_fill.containsKey(key)) {
      final scale = await _measureFill(frame.image);
      if (_fill.length >= _fillCap) _fill.remove(_fill.keys.first);
      _fill[key] = scale;
    }
    return ImageInfo(image: frame.image);
  }

  static Future<double> _measureFill(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return 1.0;
    return fillScaleFor(
      data.buffer.asUint8List(),
      width: image.width,
      height: image.height,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppIconImage &&
      other.request == request &&
      other.measureFill == measureFill;

  @override
  int get hashCode => Object.hash(request, measureFill);
}

@immutable
class IconRequest {
  const IconRequest(this.componentKey, this.sizePx, this.cacheId);

  final String componentKey;
  final int sizePx;

  /// WHAT THE BYTES WERE RENDERED WITH, as one opaque string.
  ///
  /// It has to mirror `IconCache.cacheKey` on the native side, which is
  /// (componentKey, updateToken, themeId, sizePx, style fingerprint,
  /// systemIconPack). Anything native keys on and Dart does not is a stale icon
  /// that native would happily have re-rendered if anyone had asked.
  ///
  /// Composed in [AppIcon.build] from four things:
  ///   * `EffectiveTheme.iconCacheId` — themeId and the IconStyle fingerprint
  ///   * `prefs.systemIconPack`       — the third-party pack, if any
  ///   * the pack generation counter  — a downloaded pack landing
  ///   * `AppEntry.updateToken`       — the app itself changing its icon
  ///
  /// ─── THIS FIELD IS THE FIX, AND ITS ABSENCE WAS A REAL BUG ───────────────
  ///
  /// The key used to be (componentKey, sizePx) only, which describes WHICH icon
  /// and HOW BIG, and says nothing about how it was drawn. Native's cache is
  /// keyed properly — `IconCache.cacheKey` folds in themeId and the whole
  /// IconStyle fingerprint — so the platform side was always correct. The
  /// problem was that Dart never asked it again: `setIconTheme` evicted native's
  /// memory tier, and this provider went on serving the Uint8List it resolved
  /// under the previous theme, from the same family key, to the same widgets.
  ///
  /// It has been getting away with it because Riverpod 3 auto-disposes by
  /// default, so a theme switch that rebuilt the whole shell often left every
  /// icon provider momentarily unwatched and therefore disposed. That is a
  /// coincidence of rebuild ordering, not a mechanism. Anything that kept one
  /// listener alive across the switch — a dock that does not rebuild, a
  /// preview pane, a drawer already on screen — served the old bitmap.
  ///
  /// Including it here makes the Dart key say the same thing the native key
  /// says, which is the only arrangement that cannot drift. Images under an
  /// old id are no longer asked for and age out of the [ImageCache].
  final String cacheId;

  @override
  bool operator ==(Object other) =>
      other is IconRequest &&
      other.componentKey == componentKey &&
      other.sizePx == sizePx &&
      other.cacheId == cacheId;

  @override
  int get hashCode => Object.hash(componentKey, sizePx, cacheId);
}

/// How far to enlarge an icon so its ARTWORK fills its box, for a phone home.
///
/// ─── WHY THE ART, NOT THE BOX ───────────────────────────────────────────────
///
/// An icon bitmap often carries a transparent margin: an icon pack's round
/// plate drawn at two thirds of the canvas, a legacy icon inset for its mask.
/// On a desktop that margin is the gap between icons. On a phone home (Pocket)
/// the icons ARE the layout: a phone's dock, grid and App Library show each
/// icon edge to edge in its square, and a box made bigger to compensate only
/// makes the dock and the tiles bigger while the icons stay small.
///
/// So the margin is measured, once per icon, from the alpha of the bitmap the
/// platform returned (in [AppIconImage], at decode time), and the icon is
/// drawn enlarged by exactly enough to bring its artwork to the edge of its
/// box. Clamped: never shrinks, and never more
/// than 1.6x, so an icon that is genuinely small artwork on a large canvas does
/// not turn into a blur.
double fillScaleFor(Uint8List rgba, {required int width, required int height}) {
  if (width <= 0 || height <= 0) return 1.0;
  // A faint shadow or anti-aliased rim is not artwork.
  const threshold = 24;
  // ─── EDGES INWARD, NOT EVERY PIXEL (ANR) ──────────────────────────────
  //
  // This runs on the main isolate for every icon on a cold drawer, which on
  // the merged platform and UI thread is Android's main thread. Walking every
  // pixel cost the whole bitmap per icon. Scanning from each edge and stopping
  // at the first opaque pixel finds the same box while touching only the
  // margin plus one line, which for a typical icon is a small share of it.
  bool opaque(int x, int y) => rgba[(y * width + x) * 4 + 3] > threshold;

  var minY = -1;
  for (var y = 0; y < height && minY < 0; y++) {
    for (var x = 0; x < width; x++) {
      if (opaque(x, y)) {
        minY = y;
        break;
      }
    }
  }
  if (minY < 0) return 1.0;

  var maxY = minY;
  for (var y = height - 1; y > minY; y--) {
    var hit = false;
    for (var x = 0; x < width; x++) {
      if (opaque(x, y)) {
        hit = true;
        break;
      }
    }
    if (hit) {
      maxY = y;
      break;
    }
  }

  var minX = width - 1;
  for (var x = 0; x < width; x++) {
    var hit = false;
    for (var y = minY; y <= maxY; y++) {
      if (opaque(x, y)) {
        hit = true;
        break;
      }
    }
    if (hit) {
      minX = x;
      break;
    }
  }

  var maxX = minX;
  for (var x = width - 1; x > minX; x--) {
    var hit = false;
    for (var y = minY; y <= maxY; y++) {
      if (opaque(x, y)) {
        hit = true;
        break;
      }
    }
    if (hit) {
      maxX = x;
      break;
    }
  }
  final cx = width / 2, cy = height / 2;
  // The furthest visible pixel from the centre, on either axis, as a share of
  // the half-canvas: 1.0 means the art already touches the edge.
  final reach = [
    (cx - minX) / cx,
    (maxX + 1 - cx) / cx,
    (cy - minY) / cy,
    (maxY + 1 - cy) / cy,
  ].reduce((a, b) => a > b ? a : b);
  if (reach <= 0) return 1.0;
  return (1 / reach).clamp(1.0, 1.6);
}

/// Applies the active theme's icon style natively and drops the memory cache.
///
/// Call this on theme switch. Bump [themeId] whenever the style changes: it is
/// part of every cache key, and a stale id means stale icons.
final setIconThemeProvider = Provider<Future<void> Function(String, IconStyle)>(
  (ref) {
    return (themeId, style) =>
        ref.read(launcherHostApiProvider).setIconTheme(themeId, style);
  },
);

/// One themed app icon.
///
/// Deliberately NOT animated on first paint. A drawer where 40 icons each fade
/// in on their own schedule looks like a slow web page. Cached icons resolve in
/// microseconds and should appear instantly; only genuinely cold ones show the
/// placeholder, and they should be rare after first run.
class AppIcon extends ConsumerWidget {
  const AppIcon({
    super.key,
    required this.entry,
    required this.size,
    this.showBadge = true,
  });

  final AppEntry entry;

  /// Draw the notification badge when there is one.
  ///
  /// True nearly everywhere, and the exceptions are the surfaces where an icon
  /// is standing in for something rather than being the thing you tap: a
  /// folder's four-up preview, the settings previews, the setup wizard. A badge
  /// on a folder's thumbnail claims the FOLDER has that many notifications,
  /// which is not what it means.
  ///
  /// There is a size floor below this as well, because most of those callers
  /// are also drawing small and a threshold catches the ones that forget.
  final bool showBadge;

  /// Logical pixels. The native side is asked for the DEVICE-pixel size, since
  /// upscaling a 96px bitmap to 144px looks exactly as bad as it sounds.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeldGlyph(
        // Moves while this app's menu is open, dims while another's is.
        // See held_app.dart.
        componentKey: entry.componentKey,
        child: _icon(context, ref),
      );

  Widget _icon(BuildContext context, WidgetRef ref) {
    final dpr = MediaQuery.devicePixelRatioOf(context);

    // A phone home draws each icon's artwork edge to edge (see
    // [AppIconImage.fillOf]), so it asks for a bitmap big enough to enlarge
    // without blurring.
    final fill = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue && t.requireValue.phoneHome,
      ),
    );
    final sizePx = (size * dpr * (fill ? 1.5 : 1.0)).round();

    // ── WHAT THESE BYTES WERE DRAWN WITH ──────────────────────────────────
    //
    // Read HERE rather than passed in as a constructor argument, deliberately.
    // AppIcon is built from the drawer, the home grid, the dock, folder tiles,
    // the settings previews and the setup wizard; threading a cache id through
    // all of them means every one of those is a place to forget it, and
    // forgetting it looks like nothing at all until someone switches theme with
    // that surface on screen.
    //
    // `.select` keeps this cheap. `effectiveThemeProvider` re-emits on EVERY
    // prefs write — hiding an app, nudging a column, toggling verbose boot — and
    // without the selector every icon on the phone would rebuild each time. With
    // it, only a change that actually alters how icons are DRAWN gets through.
    // `hasValue`, NOT `asData`, and that difference is a bug fix.
    //
    // `asData` is null while a provider is REFRESHING, not only while it is
    // loading for the first time. `effectiveThemeProvider` is a FutureProvider
    // that awaits a platform call, so every single prefs write sends it back
    // through loading: create a folder, move an icon, nudge a column, and for
    // the length of that round trip this selector returned ''.
    //
    // An empty cache id is a DIFFERENT family key, so every icon on screen
    // stopped watching its bitmap and asked native for a new one under the
    // empty key, rendering `SizedBox.shrink()` until it arrived. Every icon in
    // the drawer blanked and re-decoded on every write, which is the flicker
    // that reads as the whole screen refreshing on every action.
    //
    // `hasValue` is true through a refresh, because Riverpod carries the
    // previous value into the loading state. So the id holds steady, the key
    // does not change, and nothing re-requests. `requireValue` cannot throw
    // here: it is guarded by the same `hasValue`.
    final styleId = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? t.requireValue.iconCacheId : '',
      ),
    );

    // A pack landing does not change the style id: a hero or brand pack keeps
    // its own id, and that is what an UPDATE means. But native clears its disk
    // tier on any pack install, so those bitmaps genuinely have to be re-made.
    // The counter is what tells Dart to ask again; without it the launcher shows
    // the old artwork until the process dies, which is indistinguishable from
    // the download having failed.
    final packGeneration = ref.watch(iconPackGenerationProvider);

    // ── THE THIRD-PARTY PACK, AND WHY IT IS NOT IN iconCacheId ────────────
    //
    // `iconCacheId` documents itself as covering EVERY field of `IconStyle`,
    // and `systemIconPack` is deliberately not one — it names an installed APK
    // rather than theme content. Folding it in there would quietly break that
    // contract and make the next person wonder which fields the rule covers.
    //
    // It has to be in the DART key regardless, because native already has it in
    // its own. Without this line, choosing an icon pack changed the native cache
    // key, native stood ready to render every icon afresh, and Dart went on
    // serving the bitmaps it already held. The picker would have looked
    // completely inert on any surface that was already on screen.
    // Same refresh-retention rule as `styleId` above, and the same bug if it
    // is written with `asData`.
    final systemPack = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? (t.requireValue.prefs.systemIconPack ?? '-') : '-',
      ),
    );

    // This app's own icon choice (G2b), selected down to its one key so a
    // change re-requests one icon, not the drawer.
    final override = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue
            ? (t.requireValue.prefs.iconOverrides[entry.componentKey] ?? '-')
            : '-',
      ),
    );

    final request = IconRequest(
      entry.componentKey,
      sizePx,
      // updateToken is the app changing its OWN icon, which native keys on
      // and Dart did not. Update WhatsApp, get WhatsApp's old icon until
      // something else happened to move the key.
      '$styleId|$systemPack|$packGeneration|${entry.updateToken}|$override',
    );
    final image = AppIconImage(
      request,
      ref.read(launcherHostApiProvider),
      measureFill: fill,
    );

    final drawn = SizedBox(
      width: size,
      height: size,
      child: Opacity(
        // Suspended apps grey out rather than disappear — hiding them makes
        // people think the app was uninstalled.
        opacity: entry.isSuspended ? 0.4 : 1.0,
        child: Image(
          image: image,
          width: size,
          height: size,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          // Nothing until the first frame, as before. A cached icon has its
          // frame synchronously, so a reopened drawer never shows this.
          frameBuilder: (context, child, frame, _) {
            if (frame == null) return const SizedBox.shrink();
            final scale = fill ? (AppIconImage.fillOf(request) ?? 1.0) : 1.0;
            // Enlarged in paint only: the box, and every badge anchored to
            // it, stay exactly [size].
            return scale == 1.0
                ? child
                : Transform.scale(scale: scale, child: child);
          },
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );

    // ── THE NEW-APP DOT ──────────────────────────────────────────────────
    //
    // Only inside a drawer (see NewAppDotScope), and watched down to a bool for
    // THIS app, so an install rebuilds the one icon it concerns. Top LEFT, the
    // opposite corner to the notification badge, so both can show at once
    // without one reading as the other.
    final isNew = NewAppDotScope.enabledOf(context) &&
        ref.watch(
          newAppsProvider.select((keys) => keys.contains(entry.componentKey)),
        );
    final art =
        isNew && size >= _badgeFloor ? _NewDot(art: drawn, size: size) : drawn;

    // ── THE BADGE ────────────────────────────────────────────────────────
    //
    // Gated three ways before anything is watched, and the ORDER is chosen so
    // the cheap tests come first: an icon that is too small, or a caller that
    // said no, never subscribes to the counts at all.
    //
    // The size floor is not arbitrary. A badge on a 20dp folder thumbnail is a
    // coloured speck that reads as a rendering artefact, and the number inside
    // a counted one would be sub-pixel. 28 is roughly where a dot is still
    // legible as a deliberate mark.
    if (!showBadge || size < _badgeFloor) return art;

    // Resolved per distro, then the user's override. `.select` for the same
    // reason as the cache id above: effectiveThemeProvider re-emits on every
    // prefs write and without a selector every icon on the phone would rebuild.
    final style = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? badgeStyleFor(t.requireValue) : BadgeStyle.none,
      ),
    );
    if (style == BadgeStyle.none) return art;

    // The person turned this app's count off (G2). Selected down to this one
    // key, so muting one app rebuilds one icon.
    final muted = ref.watch(
      globalPrefsProvider.select(
        (g) => g.value?.badgeMuted?.contains(entry.componentKey) ?? false,
      ),
    );
    if (muted) return art;

    // Watched with a selector down to THIS app's number, so a notification
    // arriving for one app rebuilds one icon rather than every icon in the
    // drawer. Without it, a chatty group chat would rebuild the whole grid on
    // every message.
    final count = ref.watch(
      badgeCountsProvider.select(
        (c) => badgeFor(c, entry.packageName, entry.userSerial),
      ),
    );
    if (count <= 0) return art;

    return _Badged(art: art, size: size, style: style, count: count);
  }

  /// Below this, a badge is a speck rather than a mark. See the note above.
  static const double _badgeFloor = 28;
}

/// An icon with the new-app dot in its top-left corner.
class _NewDot extends ConsumerWidget {
  const _NewDot({required this.art, required this.size});

  final Widget art;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? t.requireValue.palette.accent : null,
      ),
    );
    if (accent == null) return art;
    final d = size * 0.2;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: art),
          Positioned(
            left: -d * 0.2,
            top: -d * 0.2,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                // A thin ring in the icon's own shadow colour keeps the dot
                // legible on an accent-coloured icon.
                border: Border.all(
                  color: const Color(
                    0x66000000,
                  ), // theme-exempt: neutral separation ring on any accent
                  width: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An icon with its notification badge.
///
/// Split out so [AppIcon] returns early in the common case and this subtree is
/// not even constructed for the overwhelming majority of icons, which have no
/// notifications.
class _Badged extends ConsumerWidget {
  const _Badged({
    required this.art,
    required this.size,
    required this.style,
    required this.count,
  });

  final Widget art;
  final double size;
  final BadgeStyle style;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(effectiveThemeProvider);
    if (!theme.hasValue) return art;
    final p = theme.requireValue.palette;

    final colorName = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? badgeColorFor(t.requireValue) : 'accent',
      ),
    );
    final opacity = ref.watch(
      effectiveThemeProvider.select(
        (t) => t.hasValue ? badgeOpacityFor(t.requireValue) : 1.0,
      ),
    );
    final fill = badgeFill(colorName, p.accent);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: art),
          BadgeMark.positioned(
            style: style,
            iconSize: size,
            count: count,
            fill: fill,
            rim: p.bgBottom.withValues(alpha: 0.85),
            opacity: opacity,
          ),
        ],
      ),
    );
  }
}

/// One badge, drawn the same on an icon and in the Settings preview.
///
/// Proportional to the icon, not a fixed dp: the same badge sits on a 32dp
/// dock icon and a 64dp drawer icon. 99+ rather than a number that would
/// not fit; nobody distinguishes 214 from 217 unread.
class BadgeMark extends StatelessWidget {
  const BadgeMark({
    super.key,
    required this.style,
    required this.iconSize,
    required this.count,
    required this.fill,
    required this.rim,
    this.opacity = 1,
  });

  final BadgeStyle style;
  final double iconSize;
  final int count;
  final Color fill;

  /// Separates the badge from whatever it lands on; without it an accent dot
  /// on an accent icon disappears.
  final Color rim;

  /// How solid the whole badge is, 0.3 to 1.
  final double opacity;

  /// [BadgeMark] placed where its style belongs on an icon of [iconSize].
  static Widget positioned({
    required BadgeStyle style,
    required double iconSize,
    required int count,
    required Color fill,
    required Color rim,
    double opacity = 1,
  }) {
    final mark = BadgeMark(
      opacity: opacity,style: style, iconSize: iconSize, count: count, fill: fill, rim: rim);
    final d = iconSize * 0.42;
    return switch (style) {
      // Low on the corner, so the icon's top stays clear.
      BadgeStyle.pill => Positioned(right: -d * 0.3, bottom: -d * 0.15, child: mark),
      // Folded over the corner, inside the artwork.
      BadgeStyle.corner => Positioned(right: 0, top: 0, child: mark),
      // Under the icon, centred, like a dock's running indicator.
      BadgeStyle.underline => Positioned(left: 0, right: 0, bottom: -iconSize * 0.14, child: Center(child: mark)),
      // Top-right and slightly outside: a badge inset into the icon covers
      // the corner, where many logos put something.
      _ => Positioned(right: -d * 0.18, top: -d * 0.18, child: mark),
    };
  }

  @override
  Widget build(BuildContext context) =>
      opacity >= 1 ? _shape() : Opacity(opacity: opacity, child: _shape());

  Widget _shape() {
    final ink = fill.computeLuminance() > 0.5
        ? const Color(0xFF12080D) // theme-exempt: mirrors ChromeColors.onAccent
        : const Color(0xFFFFFFFF); // theme-exempt: mirrors ChromeColors.onAccent
    final label = count > 99 ? '99+' : '$count';
    final d = iconSize * 0.42;

    Widget number(Color color, double font) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(color: color, fontSize: font, height: 1, fontWeight: FontWeight.w700),
          ),
        );

    switch (style) {
      case BadgeStyle.none:
        return const SizedBox.shrink();
      case BadgeStyle.dot:
        final s = iconSize * 0.28;
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: rim, width: s * 0.12),
          ),
        );
      case BadgeStyle.glow:
        final s = iconSize * 0.24;
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: fill.withValues(alpha: 0.7), blurRadius: s * 0.9, spreadRadius: s * 0.15)],
          ),
        );
      case BadgeStyle.count:
        return Container(
          constraints: BoxConstraints(minWidth: d),
          height: d,
          padding: EdgeInsets.symmetric(horizontal: d * 0.22),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(d),
            border: Border.all(color: rim, width: d * 0.10),
          ),
          alignment: Alignment.center,
          child: number(ink, d * 0.58),
        );
      case BadgeStyle.pill:
        final h = d * 0.78;
        return Container(
          constraints: BoxConstraints(minWidth: h * 1.7),
          height: h,
          padding: EdgeInsets.symmetric(horizontal: h * 0.35),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(h),
            boxShadow: [BoxShadow(color: const Color(0x55000000), blurRadius: h * 0.4, offset: Offset(0, h * 0.1))], // theme-exempt: lift
          ),
          alignment: Alignment.center,
          child: number(ink, h * 0.62),
        );
      case BadgeStyle.ring:
        return Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            color: rim,
            shape: BoxShape.circle,
            border: Border.all(color: fill, width: d * 0.12),
          ),
          alignment: Alignment.center,
          child: number(fill, d * 0.5),
        );
      case BadgeStyle.corner:
        final s = iconSize * 0.4;
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(iconSize * 0.22),
              bottomLeft: Radius.circular(s * 0.6),
            ),
          ),
          alignment: Alignment.center,
          padding: EdgeInsets.only(left: s * 0.18, bottom: s * 0.18),
          child: number(ink, s * 0.5),
        );
      case BadgeStyle.underline:
        // Wider with more waiting, up to three steps.
        final steps = count.clamp(1, 3);
        return Container(
          width: iconSize * (0.16 + 0.1 * steps),
          height: iconSize * 0.07,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(iconSize)),
        );
    }
  }
}

/// The brand glyph for a launcher-owned drawer entry, chosen by the active theme.
///
/// **Superseded by `ThemeSpec.logo`.** [LauncherBrandIcon] no longer calls this;
/// it reads the theme's own light/dark logo pair as DATA. Kept only so any
/// remaining caller compiles — point those at `theme.spec.logo` and delete this.
///
/// This is a bundled ASSET, not a native package icon: launcher entries have no
/// component key, so they never go through [AppIcon] / native `getIcon`.
String launcherBrandAsset(String themeSpecId) {
  return switch (themeSpecId) {
    'ubuntu-24-04' => 'assets/svg/ubuntu2410.svg',
    _ => 'assets/brand/mindhunter_mark.webp',
  };
}

/// Renders the active theme's brand mark at drawer-icon size, for the launcher's
/// own entries (which have no component key and never touch native `getIcon`).
///
/// Two rendering paths, chosen by whether the theme ships a logo:
///
///  - **Theme HAS a logo** ([ThemeSpec.logo]): pick the surface-matched variant.
///    On a LIGHT surface it renders as authored (the light variant is dark-ink
///    art that reads on a pale background). On a DARK surface it is tinted to
///    `onDark`, because a coloured mark can go muddy on dark chrome and a
///    whitened silhouette guarantees contrast and matches the gear beside it.
///    Surface brightness is read from `onDark`'s own luminance (the colour is,
///    by definition, the one legible on this theme's surface).
///
///  - **Theme has NO logo**: fall back to the Mindhunter mark. HERE srcIn earns
///    its place — one monochrome silhouette, tinted to `onDark`, legible on any
///    theme, reading as chrome the same as the Device Settings gear, until that
///    distro ships its own logo.
class LauncherBrandIcon extends StatelessWidget {
  const LauncherBrandIcon({super.key, required this.theme, required this.size});

  final EffectiveTheme theme;
  final double size;

  @override
  Widget build(BuildContext context) {
    final onDark = theme.palette.onDark;

    // onDark is the colour chosen to read on this theme's chrome, so its own
    // luminance IS that chrome's brightness, read backwards. A light onDark
    // (white on Ubuntu's aubergine) means a dark surface. No new theme field
    // needed to know which artwork to show.
    final surfaceIsDark = onDark.computeLuminance() > 0.5;

    // ─── RESOLVED, NOT COMPOSED HERE ────────────────────────────────────
    //
    // This read `theme.spec.logo` and handed `logo.dark` straight to
    // `Image.asset`. Correct while every theme shipped in the APK, and silently
    // broken the day a free distro could be republished over the CDN: the same
    // field then arrives as a bare `logo_dark.webp`, the asset bundle has no
    // such entry, and the Activities button in the dock throws into the console
    // on every rebuild while drawing nothing. See [ThemeSpec.logoAsset], which
    // exists because this was the third reader to make the same mistake.
    final mark = theme.spec.logoAsset(onDarkSurface: surfaceIsDark);

    return SizedBox(
      width: size,
      height: size,
      child: ThemeMark(
        asset: mark,
        size: size,
        // BOTH variants are drawn as authored. Each one is already art for the
        // surface it names, which is the whole reason [ThemeLogo] ships two;
        // knocking the dark one out to onDark turned Ubuntu's orange mark into
        // a white circle in the dock. The fallback below keeps its tint,
        // because the Mindhunter mark IS a monochrome silhouette.
        tint: null,
        // No logo, or artwork that would not open: the Mindhunter mark, tinted.
        // HERE srcIn earns its place unconditionally, because one monochrome
        // silhouette has to read on every distro.
        fallback: Image.asset(
          'assets/brand/mindhunter_mark.webp',
          width: size,
          height: size,
          color: onDark,
          colorBlendMode: BlendMode.srcIn,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}
