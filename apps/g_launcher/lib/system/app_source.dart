/// Where an installed app came from, and opening its Play listing or sharing it.
///
/// Play Store and Share are offered only for apps Play installed. A system app or a sideloaded
/// APK has no listing to open or link to share, and a row that leads nowhere is
/// worse than no row. Native answers through `AppSourceBridge.kt`; the menu
/// pieces that use this are in `app_menu_parts.dart`.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('g_launcher/app_source');

abstract final class AppSource {
  /// Answers kept for the life of the process. An app's installer does not
  /// change without a reinstall, and a reinstall restarts nothing here that
  /// matters: the worst case is one menu that still shows the old answer.
  static final Map<String, bool> _fromPlay = {};

  /// The cached answer for [pkg], or null when it has not been asked yet.
  static bool? cachedFromPlay(String pkg) => _fromPlay[pkg];

  static Future<bool> fromPlay(String pkg) async {
    final known = _fromPlay[pkg];
    if (known != null) return known;
    bool answer;
    try {
      answer =
          await _channel
              .invokeMethod<bool>('fromPlay', {'package': pkg})
              .timeout(const Duration(seconds: 3)) ??
          false;
    } on PlatformException catch (e) {
      debugPrint('AppSource.fromPlay($pkg) failed: ${e.code} ${e.message}');
      answer = false;
    } on MissingPluginException {
      debugPrint('AppSource.fromPlay($pkg): no native handler');
      answer = false;
    } on TimeoutException {
      debugPrint('AppSource.fromPlay($pkg): native did not answer');
      answer = false;
    }
    return _fromPlay[pkg] = answer;
  }

  static Future<void> openListing(String pkg) => _call('openListing', pkg);

  static Future<void> share(String pkg, String label) =>
      _call('share', pkg, {'label': label});

  static Future<void> _call(
    String method,
    String pkg, [
    Map<String, Object?> extra = const {},
  ]) async {
    try {
      await _channel.invokeMethod<bool>(method, {'package': pkg, ...extra});
    } on PlatformException {
      // Nothing on the device took the intent. The menu has already closed,
      // and there is nothing useful to say that the missing store does not.
    } on MissingPluginException {
      // A test host with no native side.
    }
  }
}
