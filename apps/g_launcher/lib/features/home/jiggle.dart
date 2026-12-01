/// The edit-mode jiggle, measured from iOS SpringBoard rather than guessed.
///
/// `-[SBIconView _addDefaultJitterAnimationsAnimated:]` drives three motions
/// at once: x and y translation of 0.4pt and a rotation of 0.03rad (1.72°).
/// Each runs on its own period, 134ms, 142ms and 128ms. Those periods share
/// no common beat for about twenty minutes, so the pattern never visibly
/// repeats, and every icon starts at its own phase so no two move together.
/// A widget tilts by 1.72° divided by its size, so a 4x4 widget moves 0.43°.
///
/// 6.1 drew one 240ms rotation with odd and even icons half a cycle apart,
/// which is why a full page looked like two groups marching in step.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class Jiggle {
  /// One clock for a whole surface. A linear ramp over twenty minutes, so
  /// [value] times this length is elapsed seconds and the wrap is never seen.
  static const Duration clock = Duration(minutes: 20);
  static final double _clockSeconds = clock.inMicroseconds / 1e6;

  static const double _amount = 0.4;
  static const double _tilt = 0.03;
  static const double _xPeriod = 0.134;
  static const double _yPeriod = 0.142;
  static const double _tiltPeriod = 0.128;

  /// The controller every jiggling surface owns.
  static AnimationController controller(TickerProvider vsync) =>
      AnimationController(vsync: vsync, duration: clock);

  /// Start or stop [c] to match [editing]. Stopping resets to rest.
  static void sync(AnimationController c, {required bool editing}) {
    if (editing && !c.isAnimating) {
      c.repeat();
    } else if (!editing && c.isAnimating) {
      c
        ..stop()
        ..value = 0;
    }
  }

  /// A stable phase in [0, 1) for [seed]. Seeded rather than random per
  /// build, so a rebuild in the middle of editing never makes an icon jump.
  static double phaseFor(Object seed) {
    var h = seed.hashCode & 0x7fffffff;
    // A small integer mix so neighbouring indexes land far apart.
    h = ((h ^ 61) ^ (h >> 16)) * 9;
    h = (h ^ (h >> 4)) * 0x27d4eb2d;
    h = h ^ (h >> 15);
    return (h & 0xffff) / 0x10000;
  }

  /// [child] jiggling on [clock] when [on].
  ///
  /// [span] is how many grid cells the item covers along its longer side:
  /// 1 for an icon, 4 for a 4x4 widget.
  static Widget wrap({
    required Animation<double> clock,
    required Object seed,
    required bool on,
    required Widget child,
    int span = 1,
  }) {
    final phase = phaseFor(seed);
    return AnimatedBuilder(
      animation: clock,
      builder: (context, c) {
        if (!on) return c!;
        final s = clock.value * _clockSeconds;
        const tau = math.pi * 2;
        final dx = _amount * math.sin(tau * (s / _xPeriod + phase));
        final dy = _amount * math.sin(tau * (s / _yPeriod + phase * 1.37));
        final angle =
            (_tilt / span) * math.sin(tau * (s / _tiltPeriod + phase * 0.71));
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(angle: angle, child: c),
        );
      },
      child: child,
    );
  }
}
