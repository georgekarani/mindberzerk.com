/// Android's own status bar, shown or hidden, in one place.
///
/// ─── WHY THERE WAS NOTHING HERE BEFORE ─────────────────────────────────────
///
/// Nothing in this app has ever called `SystemChrome`, so every distro ran
/// with whatever the device happened to be doing. That is the whole of the
/// Ubuntu duplication: `gnome_top_bar` already declines battery, wifi and
/// volume, so the icons on screen were Android's, sitting in the same row as
/// Activities. Two bars sharing a row, not one bar drawn twice.
///
/// ─── ONE CALL SITE, AND IT IS `HomeScreen` ─────────────────────────────────
///
/// Every shell resolves through the `data` branch of that build, which is the
/// same argument the widget stage and the single `PopScope` are placed there
/// by. A shell calling this itself would be five copies of a decision that is
/// the theme's.
///
/// ─── AND WHY THE APPLIED VALUE IS CACHED ───────────────────────────────────
///
/// It is read from a build, which runs on every prefs write. The channel call
/// is cheap but not free, and an unconditional one would cross the bridge a
/// few hundred times during a drag in edit mode.
///
/// ─── HIDDEN NATIVELY, "TRANSIENT BY SWIPE" ─────────────────────────────────
///
/// `SystemUiMode.manual` hid the bar with the legacy FULLSCREEN flag, and on
/// Android 11 and later a bar hidden that way comes back on the next TOUCH,
/// which the touch is spent on. Every first tap and swipe on the desktop went
/// to revealing the bar: double tap, the drawer swipe and the pages looked
/// dead, and the shade took two swipes. `StatusRow.kt` hides it with the
/// transient-by-swipe behaviour instead, so touches reach the desktop and only
/// a swipe from the top edge shows Android's bar, briefly and over the top.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener, ValueNotifier;

class StatusBarMode {
  const StatusBarMode._();

  static const _channel = MethodChannel('g_launcher/status_row');

  static bool? _applied;

  // Held so the listener is not collected; it lives as long as the app.
  // ignore: unused_field
  static AppLifecycleListener? _lifecycle;

  /// True while Android's bar shows over a bar this class hid. With transient
  /// bars Android draws its own over ours and takes it away again, so nothing
  /// sets this today; the custom bar still listens, so a ROM that reports the
  /// reveal can be wired here without touching the bar.
  static final ValueNotifier<bool> pulledDown = ValueNotifier(false);

  /// Show or hide the system status bar. The navigation bar is never touched.
  static void apply({required bool visible}) {
    _lifecycle ??= AppLifecycleListener(onResume: _reapply);
    if (_applied == visible) return;
    _applied = visible;
    unawaited(_set(visible));
  }

  /// Forget the cached value, for a caller that changed the mode behind this
  /// class's back.
  static void invalidate() => _applied = null;

  /// Opens the notification shade, for a swipe down on the custom bar.
  /// Debug readout: the native overlay and listener state, one line.
  static Future<String?> debugState() async {
    try {
      return await _channel.invokeMethod<String>('debugState');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Whether 4G/5G can be read (READ_PHONE_STATE granted).
  static Future<bool> phoneStateGranted() async {
    try {
      return await _channel.invokeMethod<bool>('phoneState') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens Android's own permission dialog for READ_PHONE_STATE.
  static Future<void> requestPhoneState() async {
    try {
      await _channel.invokeMethod<bool>('requestPhoneState');
    } on PlatformException {
      // No Activity this instant.
    } on MissingPluginException {
      // Native half not in this build.
    }
  }

  static Future<bool> expandShade() async {
    try {
      return await _channel.invokeMethod<bool>('expandShade') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Flutter re-applies its own last mode (edge to edge) on resume, which
  /// shows the bar again; a bar meant to be hidden is hidden again here.
  static void _reapply() {
    final applied = _applied;
    if (applied == false) unawaited(_set(false));
  }

  static Future<void> _set(bool visible) async {
    if (visible) {
      try {
        await _channel.invokeMethod<bool>('hide', {'hidden': false});
      } on Exception {
        // Fall through to Flutter's own call, which shows it as well.
      }
      // Both overlays, then edge to edge: the wallpaper runs under both bars,
      // which is what the shells lay out for by reading `viewPadding`.
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      return;
    }
    try {
      final done = await _channel.invokeMethod<bool>('hide', {'hidden': true});
      if (done == true) return;
    } on Exception {
      // Activity not attached yet: the older call is better than a bar left up.
    }
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const [SystemUiOverlay.bottom],
    );
  }
}
