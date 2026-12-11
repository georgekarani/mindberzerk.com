import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';

/// The few events G VPN logs, for the admin's analytics (BigQuery export).
///
/// How the app is used, never what anyone does online: which kind of server
/// and protocol a connection used, the server's country, why a connection
/// failed, which tool was opened. No addresses, no sites, no traffic.
/// Logging never blocks or fails the app.
abstract final class Events {
  static void connected({required String kind, required String protocol, String? serverCountry}) => _log('vpn_connect', {
        'kind': kind,
        'protocol': protocol,
        if (serverCountry != null && serverCountry.isNotEmpty) 'server_country': serverCountry,
      });

  static void connectFailed({required String kind, required String protocol, required String code}) {
    _log('vpn_connect_failed', {'kind': kind, 'protocol': protocol, 'code': code});
    // The reason also as its own event name, so it shows in the Events report
    // without registering `code` as a custom dimension.
    final slug = code.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
    _log('vpn_fail_${slug.length > 30 ? slug.substring(0, 30) : slug}', {'kind': kind});
  }

  /// The live server list could not load; [source] is what the app used
  /// instead: `cache`, `bundled` or `none`.
  static void serverList(String source) => _log('server_list_fallback', {'source': source});

  /// "Help someone connect": switched on or off, or a rule changed
  /// (`wifi_only_on`, `limit_1000`, ...).
  static void help(String action) => _log('help_connect', {'action': action});

  /// Share G VPN: the sheet opened (`open`), or a way picked (`qr`, `apk`,
  /// `link`), with [done] when the system share sheet reported a target.
  static void share(String method, {bool? done}) => _log('share_app', {
        'method': method,
        if (done != null) 'done': done ? 1 : 0,
      });

  /// The G Servers connection mode was changed to [mode].
  static void stealthMode(String mode) => _log('stealth_mode', {'mode': mode});

  /// Free servers did not connect and a G Server over Stealth did; [way] is
  /// `reality`, `amneziawg` or `wireguard`.
  static void stealthFallback(String way) => _log('stealth_fallback', {'way': way});

  /// Free servers did not connect and Onion mode was started instead.
  static void onionFallback() => _log('onion_fallback', const {});

  static void tool(String name) => _log('tool_open', {'tool': name});

  /// A page, tab or sheet came into view. See `ScreenObserver`.
  static void screen(String name) {
    unawaited(
      FirebaseAnalytics.instance.logScreenView(screenName: name, screenClass: name).catchError((Object _) {}),
    );
  }

  // Billing funnel: Pro opened, plans offered, a plan tapped, Play's answer.
  // Together they show where people drop out, whether sales are open or not.

  /// The Pro tab opened. [salesOpen] is false while Pro is not sold.
  static void proView({required bool salesOpen, required bool owned}) =>
      _log('pro_view', {'sales_open': salesOpen ? 1 : 0, 'owned': owned ? 1 : 0});

  /// Play answered the plans query: how many plans, or why none.
  static void proPlans({required int count, String? error}) => _log('pro_plans', {
        'count': count,
        if (error != null) 'error': error.length > 90 ? error.substring(0, 90) : error,
      });

  /// A plan was picked and Buy tapped. [period] is Play's ISO period (P1M).
  static void proBuy(String period) => _log('pro_buy_tap', {'period': period});

  /// Play's answer to a purchase: purchased, restored, pending, canceled or
  /// error.
  static void proResult(String status, {String? code}) => _log('pro_purchase', {
        'status': status,
        if (code != null) 'code': code.length > 90 ? code.substring(0, 90) : code,
      });

  /// Restore purchases tapped.
  static void proRestore() => _log('pro_restore', const {});

  /// A Pro-only action was tapped while the user is not Pro: [where] names
  /// the place (for example `link_checks`).
  static void proGate(String where) => _log('pro_gate', {'where': where});

  static void _log(String name, Map<String, Object> parameters) {
    unawaited(
      FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters).catchError((Object _) {}),
    );
  }
}
