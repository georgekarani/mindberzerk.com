import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Spring presets. Motion shows where something came from or went to; none
/// of these overshoot for show.
abstract final class Springs {
  /// Critically damped: sheets, page chrome, selection thumbs.
  static const SpringDescription standard = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 39,
  );

  /// Quick and firm: presses, switches, small marks.
  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 700,
    damping: 53,
  );

  /// A hint of settle: shared photo zoom, restore landing.
  static const SpringDescription soft = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 26,
  );

  static final SpringCurve standardCurve = SpringCurve(standard);
  static final SpringCurve snappyCurve = SpringCurve(snappy);
  static final SpringCurve softCurve = SpringCurve(soft);
}

/// A spring expressed as a [Curve] so implicit animations can use it.
///
/// The spring runs from 0 to 1 at rest; [settle] is how long it takes to come
/// within 0.1 percent, and the animation duration should match it.
class SpringCurve extends Curve {
  SpringCurve(this.spring)
    : _sim = SpringSimulation(spring, 0, 1, 0),
      settle = _settleTime(spring);

  final SpringDescription spring;
  final SpringSimulation _sim;

  /// Time to rest, for the duration that pairs with this curve.
  final Duration settle;

  static Duration _settleTime(SpringDescription spring) {
    final SpringSimulation sim = SpringSimulation(
      spring,
      0,
      1,
      0,
      tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
    );
    double t = 0;
    while (!sim.isDone(t) && t < 3) {
      t += 1 / 120;
    }
    return Duration(milliseconds: (t * 1000).round());
  }

  @override
  double transformInternal(double t) =>
      _sim.x(t * settle.inMicroseconds / Duration.microsecondsPerSecond);
}

/// Haptics with intent. Every call site names what happened, not a strength.
abstract final class Haptics {
  /// A choice changed: tab, category, segment, selection toggle.
  static Future<void> select() => HapticFeedback.selectionClick();

  /// Something landed: restore finished, a switch flipped on.
  static Future<void> confirm() => HapticFeedback.lightImpact();

  /// Something is gone for good: permanent delete.
  static Future<void> destroy() => HapticFeedback.heavyImpact();

  /// A long press picked something up.
  static Future<void> lift() => HapticFeedback.mediumImpact();
}

/// Presses in on touch and springs back, the way system buttons respond.
///
/// Carries the button semantics so callers do not wrap it again.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.scale = 0.97,
    this.haptic = false,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Overrides the label read aloud. Leave null when the child has text.
  final String? semanticLabel;

  /// How far the child shrinks while held.
  final double scale;

  /// Plays [Haptics.select] on tap.
  final bool haptic;

  /// Exposed to screen readers for toggles and selectable tiles.
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  void _to(double target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _press.value = target;
      return;
    }
    _press.animateWith(
      SpringSimulation(Springs.snappy, _press.value, target, _press.velocity),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _to(widget.scale) : null,
        onTapUp: _enabled ? (_) => _to(1) : null,
        onTapCancel: _enabled ? () => _to(1) : null,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) Haptics.select();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                _to(1);
                Haptics.lift();
                widget.onLongPress!();
              },
        child: AnimatedBuilder(
          animation: _press,
          builder: (BuildContext context, Widget? child) =>
              Transform.scale(scale: _press.value, child: child),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Duration for a spring curve, or zero under reduced motion.
Duration springDuration(BuildContext context, SpringCurve curve) =>
    GDesign.motion(context, curve.settle);
