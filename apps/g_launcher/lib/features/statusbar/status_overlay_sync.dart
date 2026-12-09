/// Hands the worn pack to the native bar that draws over other apps.
///
/// ─── RESOLVED HERE, DRAWN THERE ────────────────────────────────────────────
///
/// `StatusOverlay.kt` draws the bar with a Canvas while another app is in
/// front, so it never wakes Flutter. Everything it needs is resolved here
/// once, while the desktop is up: colours after the pack's defaults and the
/// person's overrides, and the stickers rasterised to PNG, since Android has
/// no SVG decoder. Native keeps the last config across reboots.
///
/// Renders nothing. Mounted beside the desktop like `WidgetStageSync`, and
/// pushes only when the resolved config actually changes.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';

import '../../engine/effective_theme.dart';
import '../../system/notification_badges.dart';
import '../permissions/permission_guide.dart' show guideDeviceProvider;
import 'status_stickers.dart';

/// The bar over other apps, drawn natively through the gestures service.
/// Off for now: the home screen's Flutter bar is the one bar, and other apps
/// keep Android's. The native side stays in place for a later release.
const kBarOverApps = false;

/// True while the native bar is drawing the desktop's bar too (Full bar
/// mode with the gestures service on). The Flutter bar then leaves its strip
/// empty, so home and every other app show the one same drawing.
final nativeHomeBarProvider =
    NotifierProvider<NativeHomeBar, bool>(NativeHomeBar.new);

class NativeHomeBar extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) {
    if (v != state) state = v;
  }
}

class StatusOverlaySync extends ConsumerStatefulWidget {
  const StatusOverlaySync({super.key, required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<StatusOverlaySync> createState() => _StatusOverlaySyncState();
}

class _StatusOverlaySyncState extends ConsumerState<StatusOverlaySync> {
  static const _channel = MethodChannel('g_launcher/status_row');

  /// Sticker PNGs are drawn at this size and scaled down natively.
  static const _stickerPx = 128;

  static const _white = 0xFFFFFFFF; // theme-exempt: Android's own icon ink
  static const _black = 0xFF000000; // theme-exempt: hides Android's icons
  static const _lowRed = 0xFFFF5A5A; // theme-exempt: universal low battery

  String? _sent;
  int _generation = 0;

  /// The service can come on while the desktop is covered (the turn on
  /// guide), so the answer is re-read whenever the desktop returns.
  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onResume: () => unawaited(_readDrawsHome()));

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _readDrawsHome() async {
    try {
      final on = await _channel.invokeMethod<bool>('drawsHome') ?? false;
      if (mounted) ref.read(nativeHomeBarProvider.notifier).set(on);
    } on PlatformException {
      // No Activity this instant; the next push or resume asks again.
    } on MissingPluginException {
      // Native half not in this build.
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(stickerPrefsProvider).value;
    final pack = ref.watch(wornStickerPackProvider(widget.theme.spec.id));
    final folder =
        pack == null ? null : ref.watch(stickerFilesProvider(pack.id)).value;
    // Match my phone picks the battery by phone family.
    final family = ref.watch(guideDeviceProvider).value?.family ?? 'android';
    if (prefs != null) {
      unawaited(_push(prefs, pack, folder, family));
    }
    return const SizedBox.shrink();
  }

  Future<void> _push(
      StickerPrefs prefs, StickerPack? pack, String? folder, String family) async {
    final generation = ++_generation;
    final enabled = kBarOverApps && prefs.enabled && prefs.overApps && pack != null;
    final config = <String, Object?>{
      'enabled': enabled,
      'mode': prefs.overAppsMode,
      'riderNudge': prefs.riderNudge,
      'family': family,
    };

    if (enabled && folder != null) {
      config.addAll(_resolve(prefs, pack!, family));
      config['files'] = await _rasterise(pack!, folder);
    } else if (enabled) {
      // Files still downloading: wait for the folder rather than show a bar
      // without its stickers.
      return;
    }
    if (!mounted || generation != _generation) return;

    final json = jsonEncode(config);
    if (json == _sent) return;
    try {
      await _channel.invokeMethod<bool>('overlay', {'config': json});
      _sent = json;
      await _readDrawsHome();
    } on PlatformException {
      // No Activity attached this instant; the next build tries again.
    } on MissingPluginException {
      // Native half not in this build.
    }
  }

  /// Colours and choices, after the pack's defaults and the person's own.
  Map<String, Object?> _resolve(StickerPrefs prefs, StickerPack pack, String family) {
    final bar = pack.bar;
    final ink = prefs.whiteIcons ? _white : (bar.icons.color?.toARGB32() ?? _white);
    final bg = bar.background;
    final background = bg.kind == BarBackgroundKind.color && bg.color != null
        ? bg.color!.withValues(alpha: bg.alpha).toARGB32()
        : _black;
    final skin = resolveBatterySkin(pack, prefs, family);
    // An image frame cannot be drawn natively yet; it falls back to the pill
    // the desktop also uses while an image frame downloads.
    final style =
        skin.style == BatteryStyle.image ? BatteryStyle.pill : skin.style;
    return {
      'background': background,
      'ink': ink,
      'clock': prefs.whiteIcons
          ? _white
          : (bar.clock.color?.toARGB32() ?? _white),
      'clockBold': bar.clock.bold,
      'clockMono': bar.clock.mono,
      'battery': switch (prefs.batteryShape) {
        BatteryShape.ios => 'ios',
        BatteryShape.ring => 'ring',
        // A pack's battery picture travels as the `battery` file.
        _ => skin.style == BatteryStyle.image ? 'image' : style.name,
      },
      'frame': skin.frame?.toARGB32() ?? ink,
      'fill': skin.fill?.toARGB32() ?? pack.accent.toARGB32(),
      'low': skin.low?.toARGB32() ?? _lowRed,
      'text': skin.text?.toARGB32() ?? ink,
      'percent': skin.percent.name,
      'segments': skin.segments,
      'showBuddy': prefs.showBuddy,
      'showRider': prefs.showRider,
      'notifications': prefs.notifications,
      'appColours': prefs.appColours,
      'maxIcons': prefs.maxIcons,
      'motion': prefs.motion,
      // App colour: native samples the row under the bar in each app, so the
      // bar looks transparent everywhere; Pack: the pack's own colour.
      'appColour': prefs.background == BarColourChoice.app,
      'packBackground': bg.kind == BarBackgroundKind.color && bg.color != null,
      'iconSet': prefs.iconSet,
      'noteStyle': prefs.noteStyle,
      'showWifi': prefs.showWifi,
      'showSignal': prefs.showSignal,
      'showSound': prefs.showSound,
      // -1 follows the pack; otherwise the desktop bar at this strength.
      'bgAlpha': prefs.barOpacity ?? -1,
      'showBluetooth': prefs.showBluetooth,
      'showDnd': prefs.showDnd,
      'showAlarm': prefs.showAlarm,
      'showVpn': prefs.showVpn,
      'showAirplane': prefs.showAirplane,
      'showHotspot': prefs.showHotspot,
      'showLocation': prefs.showLocation,
      'showNetworkType': prefs.showNetworkType,
      'clockWeight': prefs.clockWeight,
      'clockFont': prefs.clockFont,
      // The launcher's badge look, for the Badge notification style.
      'badgeStyle': badgeStyleFor(widget.theme) == BadgeStyle.none
          ? BadgeStyle.count.name
          : badgeStyleFor(widget.theme).name,
      'badgeColor': badgeFill(
        badgeColorFor(widget.theme),
        widget.theme.palette.accent,
      ).toARGB32(),
      'badgeAlpha': badgeOpacityFor(widget.theme),
    };
  }

  /// The pack's stickers as PNGs, made once per pack version.
  /// Rasterised files per pack version. Measured at about 100 ms a push on
  /// the S22, and every choice in Settings pushes, so it is done once.
  /// Holds the Future, so pushes that arrive together share one run.
  static final Map<String, Future<Map<String, String>>> _rasterised = {};

  Future<Map<String, String>> _rasterise(StickerPack pack, String folder) {
    final key = '${pack.id}-v${pack.version}';
    return _rasterised[key] ??= _rasteriseNow(pack, folder).then((files) {
      // An empty result (files still landing) is not kept, so it retries.
      if (files.isEmpty) _rasterised.remove(key);
      return files;
    });
  }

  Future<Map<String, String>> _rasteriseNow(StickerPack pack, String folder) async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/status_overlay/${pack.id}-v${pack.version}');
    await dir.create(recursive: true);
    final out = <String, String>{};
    for (final role in const [
      StickerRole.buddy,
      StickerRole.rider,
      StickerRole.happy,
      StickerRole.sleepy,
      StickerRole.charging,
      StickerRole.battery,
    ]) {
      final src = pack.fileIn(folder, role);
      if (src == null) continue;
      final png = File('${dir.path}/$role.png');
      if (!png.existsSync() && !await _toPng(File(src), png)) continue;
      out[role] = png.path;
    }
    return out;
  }

  Future<bool> _toPng(File src, File out) async {
    try {
      final bytes = await src.readAsBytes();
      final ui.Image image;
      if (src.path.endsWith('.svg')) {
        final info = await vg.loadPicture(SvgBytesLoader(bytes), null);
        final size = info.size;
        final k = math.min(_stickerPx / size.width, _stickerPx / size.height);
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder)
          ..translate((_stickerPx - size.width * k) / 2,
              (_stickerPx - size.height * k) / 2)
          ..scale(k)
          ..drawPicture(info.picture);
        info.picture.dispose();
        image = await recorder.endRecording().toImage(_stickerPx, _stickerPx);
      } else {
        final codec =
            await ui.instantiateImageCodec(bytes, targetWidth: _stickerPx);
        image = (await codec.getNextFrame()).image;
      }
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return false;
      await out.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}
