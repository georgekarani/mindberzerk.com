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
import '../drawer/app_icon.dart' show BadgeMark;
import '../../system/notification_badges.dart';
import '../../system/status_bar_mode.dart';
import '../../system/system_stats.dart';
import '../panel/applets/panel_network.dart' show transportGlyph;
import '../permissions/permission_guide.dart' show guideDeviceProvider;
import 'status_feed.dart';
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

    // Android's own height, so every desktop lays out exactly as it does
    // under Android's bar; the rider fits above the battery inside it.
    double barHeight = 0;
    if (pack != null) {
      final catalogue = ref.watch(stickerCatalogueProvider).value;
      final android = catalogue?.androidBar?.heightPx ?? 0;
      final px = android > 0 ? android : (catalogue?.barHeightPx ?? 0).toDouble();
      barHeight = px > 0 ? px / mq.devicePixelRatio : 28.0;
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
    // Live radio and indicator state; previews (onScreen false) skip it.
    final feed = onScreen ? ref.watch(statusFeedProvider).value : null;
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

    // Android's own bar on this phone (read natively from System UI): the
    // row sits on its centre line, between its paddings, at its sizes.
    // Previews have none and keep the designed defaults.
    final android =
        onScreen ? ref.watch(stickerCatalogueProvider).value?.androidBar : null;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final padStart = android == null ? 16.0 : android.padStartPx / dpr;
    final padEnd = android == null ? 14.0 : android.padEndPx / dpr;
    final glyph = android == null ? 15.0 : android.iconPx / dpr * 0.85;
    final clockSize = android == null ? 14.0 : android.clockPx / dpr;
    final hidden = android?.hidden ?? const <String>{};
    final rowHeight = glyph > batteryHeight ? glyph + 2 : batteryHeight + 2;
    final sound = feed != null
        ? feed.ringer != StatusFeedState.ringerNormal
        : (stats?.muted ?? false);

    final clockStyle = TextStyle(
      color: clockInk ?? ink,
      fontSize: clockSize,
      // The person's weight and font win over the pack's, as on the native bar.
      fontWeight: switch (prefs.clockWeight) {
        ClockWeight.light => FontWeight.w300,
        ClockWeight.regular => FontWeight.w400,
        ClockWeight.bold => FontWeight.w700,
        _ => bar.clock.bold ? FontWeight.w800 : FontWeight.w600,
      },
      fontFamily: switch (prefs.clockFont) {
        ClockFont.mono => 'UbuntuMono',
        ClockFont.condensed => 'sans-serif-condensed',
        ClockFont.serif => 'serif',
        ClockFont.system => null,
        _ => bar.clock.mono ? 'UbuntuMono' : null,
      },
      height: 1,
      shadows: clockInk == null ? shadow : null,
    );

    final row = Padding(
      padding: EdgeInsets.fromLTRB(padStart, 0, padEnd, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(_time(now, use24), style: clockStyle),
          // Notification icons take what the clock and the right side leave,
          // and are clipped rather than overflowing on a narrow phone or a
          // wide battery skin.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (prefs.noteStyle == NoteStyle.dot && notes.apps > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 6, bottom: 5),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(color: iconInk, shape: BoxShape.circle),
                      ),
                    ),
                  if (prefs.noteStyle == NoteStyle.badge && notes.apps > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 6, bottom: 1),
                      child: _NoteBadge(count: notes.apps),
                    ),
                  if (prefs.noteStyle == NoteStyle.icons)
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
                  if (prefs.noteStyle == NoteStyle.icons && moreNotes > 0)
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
          if (prefs.showSound && sound && !hidden.contains('volume'))
            _BarIcon(
              image: file(StickerRole.mute),
              icon: feed?.ringer == StatusFeedState.ringerVibrate
                  ? Icons.vibration_rounded
                  : _muteGlyph(bar.icons.style),
              color: iconInk,
              shadows: iconShadow,
            ),
          if (feed != null)
            ..._radioRow(feed, file, bar.icons.style, iconInk, iconShadow, hidden)
          else if (stats?.transport == 'cellular' ? prefs.showSignal : prefs.showWifi)
            _TransportIcon(
              image: file(stats?.transport == 'cellular'
                  ? StickerRole.cell
                  : StickerRole.wifi),
              set: prefs.iconSet,
              cellular: stats?.transport == 'cellular',
              fallback: _transportGlyph(stats?.transport, bar.icons.style),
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
            // Standing on the battery inside Android's height: no taller than
            // the room above it on the desktop.
            riderSize: android == null
                ? s
                : (android.midPx / dpr - batteryHeight / 2).clamp(8.0, s),
            motion: prefs.motion,
            lowLevel: android?.lowLevel,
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
        if (android != null)
          Positioned(
            left: 0,
            right: 0,
            top: android.midPx / dpr - rowHeight / 2,
            height: rowHeight,
            child: _BarScale(glyph: glyph, child: row),
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomGap,
            height: rowHeight,
            child: _BarScale(glyph: glyph, child: row),
          ),
        if (buddyPath != null)
          _Buddy(path: buddyPath, size: s * 1.1, onScreen: onScreen),
      ],
    );
  }

  /// Indicators, Wi-Fi, then the SIM (generation, arrows, bars), in the
  /// order Android lays them out towards the battery.
  List<Widget> _radioRow(
    StatusFeedState f,
    String? Function(String role) file,
    BarIconStyle style,
    Color ink,
    List<Shadow>? shadows,
    Set<String> hidden,
  ) {
    Widget glyph(IconData icon) =>
        _BarIcon(image: null, icon: icon, color: ink, shadows: shadows);
    final sims = f.cellLevels.isNotEmpty
        ? f.cellLevels
        : (f.cellLevel >= 0 ? [f.cellLevel] : const <int>[]);
    final cell = prefs.showSignal && sims.isNotEmpty && !f.airplane;
    return [
      if (prefs.showVpn && f.vpn && !hidden.contains('vpn')) glyph(Icons.vpn_key_rounded),
      if (prefs.showAlarm && f.alarm && !hidden.contains('alarm_clock')) glyph(Icons.alarm_rounded),
      if (prefs.showDnd && f.dnd && !hidden.contains('zen')) glyph(Icons.do_not_disturb_on_rounded),
      if (prefs.showBluetooth && f.bluetooth && !hidden.contains('bluetooth'))
        glyph(Icons.bluetooth_rounded),
      if (prefs.showHotspot && f.hotspot && !hidden.contains('hotspot'))
        glyph(Icons.wifi_tethering_rounded),
      if (prefs.showAirplane && f.airplane && !hidden.contains('airplane'))
        glyph(Icons.airplanemode_active_rounded),
      if (prefs.showWifi && f.transport == 'wifi')
        _TransportIcon(
          image: file(StickerRole.wifi),
          set: prefs.iconSet,
          cellular: false,
          level: f.wifiLevel,
          fallback: _transportGlyph('wifi', style),
          color: ink,
          shadows: shadows,
        ),
      if (cell && f.transport == 'cellular' && prefs.showNetworkType && f.networkType.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(right: 2, bottom: 2),
          child: Text(
            f.networkType,
            style: TextStyle(
                color: ink,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                height: 1,
                shadows: shadows),
          ),
        ),
      if (cell && f.transport == 'cellular')
        Padding(
          padding: const EdgeInsets.only(right: 2, bottom: 1),
          child: CustomPaint(
            size: const Size(8, 15),
            painter: _ArrowsPainter(
                up: f.dataOut, down: f.dataIn, color: ink),
          ),
        ),
      // One signal per SIM, slot 1 first, as Android shows them.
      if (cell)
        for (final level in sims)
          _TransportIcon(
            image: file(StickerRole.cell),
            set: prefs.iconSet,
            cellular: true,
            level: level,
            fallback: _transportGlyph('cellular', style),
            color: ink,
            shadows: shadows,
          ),
    ];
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
    final size = _BarScale.of(context);
    return Padding(
      padding: EdgeInsets.only(right: size * 0.3),
      child: path != null
          ? StickerImage(path: path, size: size)
          : Icon(icon, size: size, color: color, shadows: shadows),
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
    this.lowLevel,
  });

  /// The rider bobs (Phase 5, opt in).
  final bool motion;

  /// Android's own low battery level; null keeps the sleepy threshold.
  final int? lowLevel;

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
    final low = pct != null && pct <= (lowLevel ?? StickerRole.sleepyBelow - 1) && !charging;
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
      BatteryStyle.ring => CustomPaint(
          painter: _RingPainter(level: level, fill: fill, track: frame.withValues(alpha: 0.3)),
          child: Center(child: Text(label, style: textStyle.copyWith(fontSize: 8))),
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
    final ring = style == BatteryStyle.ring;
    final inside = !ascii && !ring && skin.percent == PercentPlace.inside;
    final beside = !ascii && !ring && skin.percent == PercentPlace.beside;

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
                    width: ring ? batteryHeight + 2 : batteryWidth,
                    height: ring ? batteryHeight + 2 : batteryHeight,
                    child: body),
                if (style != BatteryStyle.image && !ring)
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

/// Wi-Fi or signal in the person's icon set, matching the native bar. A
/// pack's own picture still wins. With a [level] (0 to 4) the unreached bars
/// are drawn faint, as Android does; without one, at full strength.
class _TransportIcon extends StatelessWidget {
  const _TransportIcon({
    required this.image,
    required this.set,
    required this.cellular,
    required this.fallback,
    required this.color,
    required this.shadows,
    this.level = -1,
  });

  final String? image;
  final String set;
  final bool cellular;
  final IconData fallback;
  final Color color;
  final List<Shadow>? shadows;
  final int level;

  @override
  Widget build(BuildContext context) {
    final path = image;
    if (path != null || (set == IconSet.android && level < 0)) {
      return _BarIcon(image: path, icon: fallback, color: color, shadows: shadows);
    }
    final size = _BarScale.of(context);
    return Padding(
      padding: EdgeInsets.only(right: size * 0.3),
      child: CustomPaint(
        size: Size(size * 16 / 15, size),
        painter: _SetPainter(
            set: set, cellular: cellular, color: color, level: level),
      ),
    );
  }
}

/// Mobile data's arrows: up for sending, down for receiving, each lit while
/// data moves that way and faint otherwise.
class _ArrowsPainter extends CustomPainter {
  _ArrowsPainter({required this.up, required this.down, required this.color});

  final bool up;
  final bool down;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mid = h * 0.55;
    final arm = h * 0.36;
    void arrow(double x, bool pointsUp, bool lit) {
      final p = Paint()
        ..color = lit ? color : color.withValues(alpha: 0.35)
        ..isAntiAlias = true;
      final tip = pointsUp ? mid - arm : mid + arm;
      final base = pointsUp ? mid - arm * 0.35 : mid + arm * 0.35;
      canvas.drawPath(
        Path()
          ..moveTo(x, tip)
          ..lineTo(x + w * 0.24, base)
          ..lineTo(x - w * 0.24, base)
          ..close(),
        p,
      );
      canvas.drawRect(
        Rect.fromLTRB(x - w * 0.08, pointsUp ? base : mid, x + w * 0.08,
            pointsUp ? mid : base),
        p,
      );
    }

    arrow(w * 0.27, true, up);
    arrow(w * 0.73, false, down);
  }

  @override
  bool shouldRepaint(_ArrowsPainter old) =>
      old.up != up || old.down != down || old.color != color;
}

/// iOS and HyperOS Wi-Fi and signal, the same shapes StatusOverlay.kt draws.
class _SetPainter extends CustomPainter {
  _SetPainter(
      {required this.set,
      required this.cellular,
      required this.color,
      this.level = -1});

  final String set;
  final bool cellular;
  final Color color;

  /// 0 to 4, or -1 for full strength (no level known).
  final int level;

  /// Lit up to the level, faint beyond it.
  Color _tone(int step) =>
      level < 0 || step < level ? color : color.withValues(alpha: 0.3);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..isAntiAlias = true;
    final h = size.height;
    if (cellular) {
      final hyper = set == IconSet.hyperos;
      final bar = size.width / (hyper ? 6.2 : 5.5);
      final gap = (size.width - bar * 4) / 3;
      for (var i = 0; i < 4; i++) {
        final bh = h * (hyper ? 0.25 + 0.25 * i : 0.3 + 0.2 * i) * 0.9;
        final l = i * (bar + gap);
        canvas.drawRRect(
          RRect.fromLTRBR(l, h - bh, l + bar, h, Radius.circular(hyper ? bar * 0.25 : bar / 2)),
          p..color = _tone(i),
        );
      }
      return;
    }
    // Wi-Fi reports 0 to 4 over three arcs and a dot.
    final arcs = level < 0 ? 3 : (level * 3 / 4).ceil();
    final cx = size.width / 2;
    final bottom = h * 0.95;
    if (set == IconSet.hyperos) {
      final band = h * 0.2;
      final wedge = Path()
        ..moveTo(cx, bottom)
        ..arcTo(Rect.fromCircle(center: Offset(cx, bottom), radius: band * 1.3), 3.927, 1.571, false)
        ..close();
      canvas.drawPath(wedge, p);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = band;
      for (var i = 1; i <= 2; i++) {
        final r = band * 1.3 + band * (0.4 + 1.4 * i) - band / 2;
        p.color = level < 0 || arcs >= i + 1 ? color : color.withValues(alpha: 0.3);
        canvas.drawArc(Rect.fromCircle(center: Offset(cx, bottom), radius: r), 3.927, 1.571, false, p);
      }
      return;
    }
    final stroke = h * 0.15;
    canvas.drawCircle(Offset(cx, bottom - stroke / 2), stroke * 0.75, p);
    p
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i <= 3; i++) {
      final r = h * (0.32 + 0.28 * (i - 1));
      p.color = level < 0 || arcs >= i ? color : color.withValues(alpha: 0.3);
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, bottom), radius: r), 3.927, 1.571, false, p);
    }
  }

  @override
  bool shouldRepaint(_SetPainter old) =>
      old.set != set ||
      old.cellular != cellular ||
      old.color != color ||
      old.level != level;
}

/// The ring battery: a faint track and the level clockwise from the top.
class _RingPainter extends CustomPainter {
  _RingPainter({required this.level, required this.fill, required this.track});

  final double level;
  final Color fill;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.13;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - stroke / 2,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(rect, 0, 6.2832, false, p..color = track);
    canvas.drawArc(rect, -1.5708, 6.2832 * level, false, p..color = fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.level != level || old.fill != fill || old.track != track;
}

/// The Badge notification style: the launcher's own badge with the count.
class _NoteBadge extends ConsumerWidget {
  const _NoteBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const SizedBox.shrink();
    final style = badgeStyleFor(theme);
    return BadgeMark(
      style: style == BadgeStyle.none ? BadgeStyle.count : style,
      iconSize: 30,
      count: count,
      fill: badgeFill(badgeColorFor(theme), theme.palette.accent),
      rim: const Color(0x00000000), // theme-exempt: no rim on the bar
      opacity: badgeOpacityFor(theme),
    );
  }
}

/// The bar's glyph size, Android's own on this phone, for every icon in it.
class _BarScale extends InheritedWidget {
  const _BarScale({required this.glyph, required super.child});

  final double glyph;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarScale>()?.glyph ?? 15;

  @override
  bool updateShouldNotify(_BarScale old) => old.glyph != glyph;
}
