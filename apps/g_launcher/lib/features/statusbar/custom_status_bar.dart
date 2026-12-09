/// The custom status bar: Android's row, redrawn with a sticker pack.
///
/// ─── IT TAKES ANDROID'S ROW, NOT A NEW ONE ──────────────────────────────────
///
/// It is drawn only where the distro leaves the top row to Android
/// (`theme.statusBar`), and Android's bar is hidden while it is up. Distros
/// whose panel owns the row are left alone: two bars in one row is the
/// duplication `status_bar_mode.dart` was written to end.
///
/// The shell below is given the bar's height as its top padding, so every
/// desktop lays out exactly as it does under Android's bar. A larger sticker
/// makes the bar a little taller, and the desktop moves down with it.
///
/// ─── NO NEW WAKE-UPS ────────────────────────────────────────────────────────
///
/// Battery, charging, transport and mute come from `systemStatsProvider`, the
/// poller the panels already run; the clock from `clockProvider`, which ticks
/// once a minute. Stickers are still images.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' show DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../engine/effective_theme.dart';
import '../../system/notification_badges.dart';
import '../../system/status_bar_mode.dart';
import '../../system/system_stats.dart';
import '../panel/applets/panel_network.dart' show transportGlyph;
import '../permissions/permission_guide.dart' show guideDeviceProvider;
import 'status_overlay_sync.dart' show nativeHomeBarProvider;
import 'status_stickers.dart';

/// Whether the custom bar replaces Android's on this desktop right now.
bool customBarActive(WidgetRef ref, EffectiveTheme t) =>
    t.statusBar && ref.watch(wornStickerPackProvider(t.spec.id)) != null;

/// Wraps the shell. Always the same shape, active or not, so turning the bar
/// on or off never remounts the shell (the pager snap `home_screen` warns of).
class StatusStickerLayer extends ConsumerWidget {
  const StatusStickerLayer(
      {super.key, required this.theme, required this.child});

  final EffectiveTheme theme;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pack = theme.statusBar
        ? ref.watch(wornStickerPackProvider(theme.spec.id))
        : null;
    final prefs = ref.watch(stickerPrefsProvider).value ?? const StickerPrefs();
    final mq = MediaQuery.of(context);

    // The native bar draws the desktop in Full bar mode, at Android's own
    // height; this layer then only keeps the strip and its swipe.
    final native = pack != null && ref.watch(nativeHomeBarProvider);

    double barHeight = 0;
    if (pack != null) {
      final px = ref.watch(stickerCatalogueProvider).value?.barHeightPx ?? 0;
      final system = px > 0 ? px / mq.devicePixelRatio : 28.0;
      barHeight = native
          ? system
          : customBarHeight(
              system: system, sticker: prefs.size, rider: prefs.showRider);
    }

    // Native renders notification icons only while a bar shows them.
    ref
        .read(statusIconsProvider.notifier)
        .want(pack != null && prefs.notifications);

    final top = pack == null ? mq.padding.top : barHeight;
    return Stack(
      children: [
        MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(top: top),
            viewPadding: mq.viewPadding
                .copyWith(top: pack == null ? mq.viewPadding.top : barHeight),
          ),
          child: child,
        ),
        if (pack != null)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: barHeight,
            // Android's own bar can be pulled down over ours for a moment;
            // ours steps aside until it goes (see StatusBarMode.pulledDown).
            // A swipe down on the bar opens the shade in one move, as it does
            // under Android's own bar (which is hidden behind this one).
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) > 150) {
                  unawaited(StatusBarMode.expandShade());
                }
              },
              child: native
                  ? const SizedBox.expand()
                  : ValueListenableBuilder<bool>(
                      valueListenable: StatusBarMode.pulledDown,
                      builder: (context, pulled, bar) =>
                          Offstage(offstage: pulled, child: bar),
                      child: CustomStatusBar(pack: pack, prefs: prefs),
                    ),
            ),
          ),
      ],
    );
  }
}

/// Room for a rider sitting on the battery: the battery is [batteryHeight]
/// tall and [bottomGap] above the bar's foot, and the rider's feet overlap its
/// top edge by [perch].
const double batteryHeight = 16;
const double batteryWidth = 34;
const double bottomGap = 4;
const double perch = 4;

/// Air between the screen's top edge and the tallest sticker. Without it a
/// rider's ears touch the glass and read as cut off.
const double topGap = 6;

double customBarHeight(
    {required double system, required double sticker, required bool rider}) {
  final needed = topGap +
      (rider
          ? bottomGap + batteryHeight - perch + sticker
          : sticker + bottomGap);
  return needed > system ? needed : system;
}

/// The bar itself. Also used by the settings preview, so what is picked there
/// is exactly what the desktop shows.
class CustomStatusBar extends ConsumerWidget {
  const CustomStatusBar({
    super.key,
    required this.pack,
    required this.prefs,
    this.onScreen = true,
  });

  final StickerPack pack;
  final StickerPrefs prefs;

  /// True when drawn across the top of the real screen, so the buddy can sit
  /// beside the camera cutout. False for previews, which centre it instead.
  final bool onScreen;

  static const ink = Colors
      .white; // theme-exempt: sits on the wallpaper, like Android's own icons
  static const shadow = [
    Shadow(color: Color(0x66000000), blurRadius: 3)
  ]; // theme-exempt: legibility on any wallpaper

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(systemStatsProvider).value;
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final folder = ref.watch(stickerFilesProvider(pack.id)).value;
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final percent = stats?.batteryPercent;
    final charging = stats?.batteryCharging ?? false;
    final s = prefs.size;
    final bar = pack.bar;

    String? file(String role) =>
        folder == null ? null : pack.fileIn(folder, role);

    final buddyPath = prefs.showBuddy ? file(StickerRole.buddy) : null;
    final riderPath = prefs.showRider
        ? file(StickerRole.forBattery(percent: percent, charging: charging))
        : null;
    final packInk = prefs.whiteIcons ? null : bar.icons.color;
    final iconInk = packInk ?? ink;
    // A pack that sets its own ink has chosen it for its own background, so
    // the wallpaper shadow is only for the default white.
    final iconShadow = packInk == null ? shadow : null;
    final clockInk = prefs.whiteIcons ? null : bar.clock.color;
    final notes = prefs.notifications
        ? ref.watch(statusIconsProvider)
        : const StatusIcons();
    final shownNotes = notes.icons.take(prefs.maxIcons).toList();
    final moreNotes = notes.apps - shownNotes.length;
    final family = ref.watch(guideDeviceProvider).value?.family ?? 'android';
    final skin = resolveBatterySkin(pack, prefs, family);

    final clockStyle = TextStyle(
      color: clockInk ?? ink,
      fontSize: 14,
      fontWeight: bar.clock.bold ? FontWeight.w800 : FontWeight.w600,
      fontFamily: bar.clock.mono ? 'UbuntuMono' : null,
      height: 1,
      shadows: clockInk == null ? shadow : null,
    );

    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 14, bottomGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Text(_time(now, use24), style: clockStyle),
          ),
          // Notification icons take what the clock and the right side leave,
          // and are clipped rather than overflowing on a narrow phone or a
          // wide battery skin.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final n in shownNotes)
                    Padding(
                      padding: const EdgeInsets.only(left: 6, bottom: 1),
                      child: Image.memory(
                        n.png,
                        width: 14,
                        height: 14,
                        gaplessPlayback: true,
                        // White as rendered, then tinted: the bar's ink, or the app's
                        // own colour when the person chose app colours.
                        color: prefs.appColours && n.color != 0
                            ? Color((n.color & 0xFFFFFF) | 0xFF000000)
                            : iconInk,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  if (moreNotes > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 2),
                      child: Text(
                        '+$moreNotes',
                        style: TextStyle(
                            color: iconInk,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            shadows: iconShadow),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (stats?.muted ?? false)
            _BarIcon(
              image: file(StickerRole.mute),
              icon: _muteGlyph(bar.icons.style),
              color: iconInk,
              shadows: iconShadow,
            ),
          _BarIcon(
            image: file(stats?.transport == 'cellular'
                ? StickerRole.cell
                : StickerRole.wifi),
            icon: _transportGlyph(stats?.transport, bar.icons.style),
            color: iconInk,
            shadows: iconShadow,
          ),
          BatteryWithRider(
            skin: skin,
            percent: percent,
            charging: charging,
            accent: pack.accent,
            ink: iconInk,
            frameImage: skin.style == BatteryStyle.image
                ? file(StickerRole.battery)
                : null,
            rider: riderPath,
            riderSize: s,
            motion: prefs.motion,
          ),
        ],
      ),
    );

    final bg = bar.background;
    final bgImage = bg.kind == BarBackgroundKind.image
        ? file(StickerRole.background)
        : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (prefs.barOpacity != null && bgImage == null)
          ColoredBox(
            color: (bg.color ?? const Color(0xFF000000)) // theme-exempt: the bar's own black when the pack sets none
                .withValues(alpha: prefs.barOpacity),
          )
        else if (bg.kind == BarBackgroundKind.color && bg.color != null)
          ColoredBox(color: bg.color!.withValues(alpha: bg.alpha)),
        if (bgImage != null)
          Opacity(
            opacity: prefs.barOpacity ?? bg.alpha,
            child: bgImage.endsWith('.svg')
                ? SvgPicture.file(File(bgImage), fit: BoxFit.cover)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: FileImage(File(bgImage)),
                        fit: bg.repeat ? BoxFit.fitHeight : BoxFit.cover,
                        repeat: bg.repeat
                            ? ImageRepeat.repeatX
                            : ImageRepeat.noRepeat,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
          ),
        row,
        if (buddyPath != null)
          _Buddy(path: buddyPath, size: s * 1.1, onScreen: onScreen),
      ],
    );
  }

  static IconData _transportGlyph(String? transport, BarIconStyle style) =>
      switch ((transport, style)) {
        ('cellular', BarIconStyle.rounded) => Icons.signal_cellular_alt_rounded,
        ('cellular', BarIconStyle.outlined) =>
          Icons.signal_cellular_alt_outlined,
        ('cellular', _) => Icons.signal_cellular_alt,
        ('wifi', BarIconStyle.rounded) => Icons.wifi_rounded,
        ('wifi', BarIconStyle.outlined) => Icons.wifi_outlined,
        (_, _) => transportGlyph(transport),
      };

  static IconData _muteGlyph(BarIconStyle style) => switch (style) {
        BarIconStyle.rounded => Icons.volume_off_rounded,
        BarIconStyle.outlined => Icons.volume_off_outlined,
        BarIconStyle.filled => Icons.volume_off,
      };

  static String _time(DateTime t, bool use24) {
    final m = t.minute.toString().padLeft(2, '0');
    if (use24) return '${t.hour.toString().padLeft(2, '0')}:$m';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:$m';
  }
}

/// One status icon: the pack's own image when it ships one, else a glyph in
/// the pack's icon style.
class _BarIcon extends StatelessWidget {
  const _BarIcon(
      {required this.image,
      required this.icon,
      required this.color,
      required this.shadows});

  final String? image;
  final IconData icon;
  final Color color;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final path = image;
    return Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 1),
      child: path != null
          ? StickerImage(path: path, size: 15)
          : Icon(icon, size: 15, color: color, shadows: shadows),
    );
  }
}

/// The battery in a pack's skin with its rider: the bar's, and the picker's.
class BatteryWithRider extends StatelessWidget {
  const BatteryWithRider({
    super.key,
    required this.skin,
    required this.percent,
    required this.charging,
    required this.accent,
    required this.ink,
    required this.frameImage,
    required this.rider,
    required this.riderSize,
    this.motion = false,
  });

  /// The rider bobs (Phase 5, opt in).
  final bool motion;

  final BatterySkin skin;
  final int? percent;
  final bool charging;
  final Color accent;
  final Color ink;
  final String? frameImage;
  final String? rider;
  final double riderSize;

  static const _lowRed =
      Color(0xFFFF5A5A); // theme-exempt: the universal low battery red

  @override
  Widget build(BuildContext context) {
    final pct = percent;
    final level = ((pct ?? 0) / 100).clamp(0.0, 1.0);
    final low = pct != null && pct < StickerRole.sleepyBelow && !charging;
    final fill = low ? (skin.low ?? _lowRed) : (skin.fill ?? accent);
    final frame = skin.frame ?? ink;
    final text = skin.text ?? ink;
    final label = pct == null ? '' : '$pct';
    final textStyle = TextStyle(
      color: text,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      height: 1,
      shadows: skin.text == null ? CustomStatusBar.shadow : null,
    );

    // An image style whose frame has not downloaded yet draws as a pill.
    final style = skin.style == BatteryStyle.image && frameImage == null
        ? BatteryStyle.pill
        : skin.style;

    final Widget body = switch (style) {
      BatteryStyle.ascii => Text(
          // A trailing `+` while charging, the way `acpi` and most prompt
          // themes mark it, rather than a glyph from another visual language.
          '[${'#' * (level * 8).round()}${'-' * (8 - (level * 8).round())}] $label%${charging ? '+' : ''}',
          style: textStyle.copyWith(
              fontFamily: 'UbuntuMono',
              fontSize: 12,
              color: skin.fill ?? accent),
        ),
      BatteryStyle.segments => _Shell(
          frame: frame,
          radius: 4,
          child: Row(
            children: [
              for (var i = 0; i < skin.segments; i++) ...[
                if (i > 0) const SizedBox(width: 1.5),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: (i + 0.5) / skin.segments <= level
                          ? fill
                          : Colors.transparent, // theme-exempt: an empty cell
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      BatteryStyle.image => _ImageFrame(
          path: frameImage!,
          inset: skin.inset,
          level: level,
          fill: fill,
        ),
      _ => _Shell(
          frame: frame,
          radius: style == BatteryStyle.capsule ? batteryHeight / 2 : 6,
          // Outline keeps the frame and a thin fill; the others fill solid.
          borderWidth: style == BatteryStyle.outline ? 1.2 : 1.5,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: level,
              heightFactor: style == BatteryStyle.outline ? 0.7 : 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(
                      style == BatteryStyle.capsule ? batteryHeight / 2 : 3),
                ),
              ),
            ),
          ),
        ),
    };

    final ascii = style == BatteryStyle.ascii;
    final inside = !ascii && skin.percent == PercentPlace.inside;
    final beside = !ascii && skin.percent == PercentPlace.beside;

    final battery = SizedBox(
      width: ascii ? null : batteryWidth + 3,
      height: batteryHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (ascii)
            Padding(padding: const EdgeInsets.only(top: 2), child: body)
          else
            Row(
              children: [
                SizedBox(
                    width: batteryWidth, height: batteryHeight, child: body),
                if (style != BatteryStyle.image)
                  Container(
                    width: 3,
                    height: 6,
                    decoration: BoxDecoration(
                      color: frame,
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(2)),
                    ),
                  ),
              ],
            ),
          if (inside)
            Positioned(
              left: 0,
              width: batteryWidth,
              top: 0,
              bottom: 0,
              child: Center(
                  child: _Level(
                      label: label, charging: charging, style: textStyle)),
            ),
          if (rider != null)
            Positioned(
              left: ((ascii ? 0 : batteryWidth) - riderSize) / 2 +
                  (ascii ? 20 : 0),
              bottom: batteryHeight - perch,
              child: _Bob(
                enabled: motion,
                child: StickerImage(path: rider!, size: riderSize),
              ),
            ),
        ],
      ),
    );

    if (!beside) return battery;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 3),
          child: _Level(
              label: label.isEmpty ? '' : '$label%',
              charging: charging,
              style: textStyle.copyWith(fontSize: 12)),
        ),
        battery,
      ],
    );
  }
}

class _Level extends StatelessWidget {
  const _Level(
      {required this.label, required this.charging, required this.style});

  final String label;
  final bool charging;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (charging)
            Icon(Icons.bolt,
                size: 10, color: style.color, shadows: style.shadows),
          Text(label, style: style),
        ],
      );
}

/// A battery outline with something inside it.
class _Shell extends StatelessWidget {
  const _Shell(
      {required this.frame,
      required this.radius,
      required this.child,
      this.borderWidth = 1.5});

  final Color frame;
  final double radius;
  final double borderWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: batteryWidth,
        height: batteryHeight,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: frame, width: borderWidth),
        ),
        child: child,
      );
}

/// A pack's own battery picture, with the level filled behind it inside
/// [inset]. The picture is drawn over the fill, so its transparent window
/// shows the level.
class _ImageFrame extends StatelessWidget {
  const _ImageFrame(
      {required this.path,
      required this.inset,
      required this.level,
      required this.fill});

  final String path;
  final List<double> inset;
  final double level;
  final Color fill;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          final left = inset[0] * w;
          final top = inset[1] * h;
          final inner = w - left - inset[2] * w;
          return Stack(
            children: [
              Positioned(
                left: left,
                top: top,
                bottom: inset[3] * h,
                width: inner * level,
                child: ColoredBox(color: fill),
              ),
              Positioned.fill(
                  child: StickerImage(path: path, size: w, fit: BoxFit.fill)),
            ],
          );
        },
      );
}

/// The buddy, standing just right of the camera cutout the way the sticker
/// apps place it, or right of centre when the phone reports no cutout (and in
/// previews, which are not at the top of the screen).
class _Buddy extends StatelessWidget {
  const _Buddy(
      {required this.path, required this.size, required this.onScreen});

  final String path;
  final double size;
  final bool onScreen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        double left = box.maxWidth / 2 + 12;
        if (onScreen) {
          for (final f in MediaQuery.displayFeaturesOf(context)) {
            if (f.type == DisplayFeatureType.cutout &&
                f.bounds.top < box.maxHeight) {
              left = f.bounds.right + 4;
              break;
            }
          }
        }
        return Stack(
          children: [
            Positioned(
              left: left.clamp(0, box.maxWidth - size),
              bottom: bottomGap,
              child: StickerImage(path: path, size: size),
            ),
          ],
        );
      },
    );
  }
}

/// One still sticker from a verified pack folder.
class StickerImage extends StatelessWidget {
  const StickerImage(
      {super.key,
      required this.path,
      required this.size,
      this.fit = BoxFit.contain});

  final String path;
  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (path.endsWith('.svg')) {
      return SvgPicture.file(file, width: size, height: size, fit: fit);
    }
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.file(
      file,
      width: size,
      height: size,
      cacheWidth: px,
      fit: fit,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) =>
          SizedBox(width: size, height: size),
    );
  }
}

/// A gentle up and down for the rider. Off unless the person asked for it or
/// when the system asks for less motion; the ticker stops with the app.
class _Bob extends StatefulWidget {
  const _Bob({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Bob old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final on = widget.enabled && !MediaQuery.disableAnimationsOf(context);
    if (on && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!on && _c.isAnimating) {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -1.5 + 3 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}
