import 'package:flutter/gestures.dart';

/// Which way a finished vertical drag went, if it counts as a swipe at all.
enum SwipeDirection { up, down, none }

/// Turns one vertical drag into a swipe, by speed OR by distance.
///
/// The desktop's swipe up used to fire only when the finger left the glass
/// faster than 400 px/s. A deliberate but unhurried swipe, the way most people
/// actually move, ends slower than that and did nothing, which a Fedora buyer
/// described as "can take a few tries before it opens". The edge handle never
/// had the problem because it already accepts travel as well as a fling, and
/// this brings the desktop, the GNOME overview and the Aqua shell to the same
/// rule.
///
/// Usage: forward the three drag callbacks, then read [end]'s answer.
class VerticalSwipe {
  /// Logical pixels of travel that count as a swipe even at walking pace.
  ///
  /// About a fingertip and a half. Shorter and a resting thumb that shifts
  /// would open Activities; longer and short phones need a second try again.
  static const double travel = 56;

  /// Lift-off speed that counts as a flick however short the travel was.
  static const double fling = 250;

  double _dy = 0;

  /// Resets the travel for a new drag.
  void start(DragStartDetails _) => _dy = 0;

  /// Accumulates the drag's vertical travel, negative being upward.
  void update(DragUpdateDetails d) => _dy += d.primaryDelta ?? 0;

  /// Classifies the finished drag.
  ///
  /// A fling decides on its own direction, so a short flick down after a
  /// long drag up still reads as down, which is what the finger meant last.
  SwipeDirection end(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v <= -fling) return SwipeDirection.up;
    if (v >= fling) return SwipeDirection.down;
    if (_dy <= -travel) return SwipeDirection.up;
    if (_dy >= travel) return SwipeDirection.down;
    return SwipeDirection.none;
  }
}
