import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's live state for the home screen bar, from `StatusFeed.kt`.
///
/// Every value arrives on Android's own broadcast or callback; nothing is
/// polled. The provider is autoDispose, so the native side registers only
/// while a bar on screen is watching and drops everything when it is not.
@immutable
class StatusFeedState {
  const StatusFeedState({
    this.transport = 'none',
    this.wifiLevel = -1,
    this.cellLevel = -1,
    this.mobileData = false,
    this.dataIn = false,
    this.dataOut = false,
    this.networkType = '',
    this.vpn = false,
    this.bluetooth = false,
    this.dnd = false,
    this.alarm = false,
    this.airplane = false,
    this.hotspot = false,
    this.location = false,
    this.ringer = ringerNormal,
    this.cellLevels = const [],
  });

  /// Android's ringer modes, as `AudioManager` numbers them.
  static const ringerSilent = 0;
  static const ringerVibrate = 1;
  static const ringerNormal = 2;

  /// `wifi`, `cellular` or `none`: what the phone is online through.
  final String transport;

  /// Wi-Fi bars, 0 to 4, or -1 when not on Wi-Fi.
  final int wifiLevel;

  /// SIM bars, 0 to 4, or -1 with no ready SIM.
  final int cellLevel;

  /// Android's "Mobile data" switch, or online through the SIM.
  final bool mobileData;

  /// Data moving in and out over the SIM: the arrows light up.
  final bool dataIn;
  final bool dataOut;

  /// `5G`, `4G`, `H+` and so on; empty without the phone state permission.
  final String networkType;

  final bool vpn;
  final bool bluetooth;
  final bool dnd;
  final bool alarm;
  final bool airplane;
  final bool hotspot;
  final bool location;

  /// Sound mode: [ringerSilent], [ringerVibrate] or [ringerNormal].
  final int ringer;

  /// One level per ready SIM, in slot order; empty with no SIM.
  final List<int> cellLevels;

  factory StatusFeedState.fromMap(Map<Object?, Object?> m) => StatusFeedState(
        transport: m['transport'] as String? ?? 'none',
        wifiLevel: m['wifiLevel'] as int? ?? -1,
        cellLevel: m['cellLevel'] as int? ?? -1,
        mobileData: m['mobileData'] as bool? ?? false,
        dataIn: m['dataIn'] as bool? ?? false,
        dataOut: m['dataOut'] as bool? ?? false,
        networkType: m['networkType'] as String? ?? '',
        vpn: m['vpn'] as bool? ?? false,
        bluetooth: m['bluetooth'] as bool? ?? false,
        dnd: m['dnd'] as bool? ?? false,
        alarm: m['alarm'] as bool? ?? false,
        airplane: m['airplane'] as bool? ?? false,
        hotspot: m['hotspot'] as bool? ?? false,
        location: m['location'] as bool? ?? false,
        ringer: m['ringer'] as int? ?? ringerNormal,
        cellLevels: [
          for (final v in (m['cellLevels'] as List<Object?>? ?? const []))
            if (v is int) v,
        ],
      );
}

const _channel = EventChannel('g_launcher/status_feed');

final statusFeedProvider = StreamProvider.autoDispose<StatusFeedState>((ref) {
  return _channel
      .receiveBroadcastStream()
      .map((e) => StatusFeedState.fromMap(e as Map<Object?, Object?>))
      .handleError((Object _) {}, test: (e) => e is MissingPluginException);
});
