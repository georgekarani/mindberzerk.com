import 'dart:async';

import 'package:flutter/foundation.dart';

/// Debug-only timing for work that runs off the frame: icon loads, the app
/// list, sticker rasterising. Collects per name and prints one line per name
/// every few seconds while anything was recorded, so a device test can read
/// where time goes without a profiler.
abstract final class PerfProbe {
  static final Map<String, _Stat> _stats = {};
  static final Map<String, _Stat> _sinceLaunch = {};

  /// Every name since launch, one per line, for an on-screen debug readout.
  static String summary() =>
      [for (final e in _sinceLaunch.entries) '${e.key}: ${e.value}'].join('\n');
  static Timer? _timer;

  /// Times [body] under [name]. A no-op wrapper in release builds.
  static Future<T> time<T>(String name, Future<T> Function() body) async {
    if (!kDebugMode) return body();
    final sw = Stopwatch()..start();
    try {
      return await body();
    } finally {
      add(name, sw.elapsedMicroseconds);
    }
  }

  /// Records one sample of [micros] under [name].
  static void add(String name, int micros) {
    if (!kDebugMode) return;
    (_stats[name] ??= _Stat()).add(micros);
    (_sinceLaunch[name] ??= _Stat()).add(micros);
    _timer ??= Timer(const Duration(seconds: 4), _flush);
  }

  static void _flush() {
    _timer = null;
    for (final e in _stats.entries) {
      debugPrint('perf ${e.key}: ${e.value}');
    }
    _stats.clear();
  }
}

class _Stat {
  int count = 0;
  int total = 0;
  int max = 0;

  void add(int us) {
    count++;
    total += us;
    if (us > max) max = us;
  }

  @override
  String toString() {
    final avg = count == 0 ? 0 : total / count / 1000;
    return 'n=$count avg=${avg.toStringAsFixed(1)}ms '
        'max=${(max / 1000).toStringAsFixed(1)}ms total=${(total / 1000).toStringAsFixed(0)}ms';
  }
}
