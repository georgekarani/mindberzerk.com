import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:g_launcher/features/gestures/vertical_swipe.dart';

/// Runs one drag of [steps] vertical deltas ending at [velocity] px/s.
SwipeDirection drag(List<double> steps, double velocity) {
  final swipe = VerticalSwipe()..start(DragStartDetails());
  for (final dy in steps) {
    swipe.update(DragUpdateDetails(
      globalPosition: Offset.zero,
      delta: Offset(0, dy),
      primaryDelta: dy,
    ));
  }
  return swipe.end(DragEndDetails(
    velocity: Velocity(pixelsPerSecond: Offset(0, velocity)),
    primaryVelocity: velocity,
  ));
}

void main() {
  test('a slow but long swipe up opens, the review case', () {
    expect(drag([-20, -20, -20], -120), SwipeDirection.up);
  });

  test('a short quick flick up opens', () {
    expect(drag([-10], -300), SwipeDirection.up);
  });

  test('a small wobble does nothing', () {
    expect(drag([-12, 8, -10], -60), SwipeDirection.none);
  });

  test('a long drag up released with a flick down reads as down', () {
    expect(drag([-80, 10], 400), SwipeDirection.down);
  });

  test('a slow swipe down closes', () {
    expect(drag([30, 30], 80), SwipeDirection.down);
  });

  test('travel resets between drags', () {
    final swipe = VerticalSwipe()..start(DragStartDetails());
    swipe.update(DragUpdateDetails(
        globalPosition: Offset.zero, delta: const Offset(0, -50), primaryDelta: -50));
    swipe.end(DragEndDetails(primaryVelocity: 0));
    swipe.start(DragStartDetails());
    swipe.update(DragUpdateDetails(
        globalPosition: Offset.zero, delta: const Offset(0, -20), primaryDelta: -20));
    expect(swipe.end(DragEndDetails(primaryVelocity: 0)), SwipeDirection.none);
  });
}
