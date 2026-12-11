import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Help someone connect": the phone as a Tor Snowflake volunteer proxy.
/// State lives on the Android side (HelpService); this reads and steers it.
class HelpStatus {
  const HelpStatus({
    this.on = false,
    this.active = false,
    this.paused,
    this.wifiOnly = true,
    this.chargingOnly = true,
    this.limitMb = 1000,
    this.today = 0,
    this.month = 0,
    this.monthBytes = 0,
  });

  factory HelpStatus.fromMap(Map<Object?, Object?> m) => HelpStatus(
        on: m['on'] == true,
        active: m['active'] == true,
        paused: m['paused'] as String?,
        wifiOnly: m['wifiOnly'] != false,
        chargingOnly: m['chargingOnly'] != false,
        limitMb: (m['limitMb'] as num?)?.toInt() ?? 1000,
        today: (m['today'] as num?)?.toInt() ?? 0,
        month: (m['month'] as num?)?.toInt() ?? 0,
        monthBytes: (m['monthBytes'] as num?)?.toInt() ?? 0,
      );

  /// The user switched it on.
  final bool on;

  /// The proxy is running right now (on, and the rules allow it).
  final bool active;

  /// Why it is waiting: "wifi", "charging", "limit" or "error".
  final String? paused;

  final bool wifiOnly;
  final bool chargingOnly;

  /// Monthly data limit in MB; 0 means no limit.
  final int limitMb;

  /// People helped today and this month, and bytes shared this month.
  final int today;
  final int month;
  final int monthBytes;
}

const _channel = MethodChannel('com.mindberzerk.gvpn/help');

Future<HelpStatus> _call(String method, [Map<String, Object?>? args]) async {
  final m = await _channel.invokeMapMethod<Object?, Object?>(method, args);
  return HelpStatus.fromMap(m ?? const {});
}

/// Live status, re-read every few seconds while something watches it.
final helpProvider = AsyncNotifierProvider.autoDispose<HelpController, HelpStatus>(HelpController.new);

class HelpController extends AsyncNotifier<HelpStatus> {
  @override
  Future<HelpStatus> build() async {
    final timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        state = AsyncData(await _call('status'));
      } on PlatformException {
        // Keep the last status.
      }
    });
    ref.onDispose(timer.cancel);
    return _call('status');
  }

  Future<void> setOn(bool on) async => state = AsyncData(await _call(on ? 'start' : 'stop'));

  Future<void> setRules({bool? wifiOnly, bool? chargingOnly, int? limitMb}) async {
    final s = state.value ?? const HelpStatus();
    state = AsyncData(await _call('setRules', {
      'wifiOnly': wifiOnly ?? s.wifiOnly,
      'chargingOnly': chargingOnly ?? s.chargingOnly,
      'limitMb': limitMb ?? s.limitMb,
    }));
  }
}
