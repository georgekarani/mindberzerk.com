import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';
import 'tokens.dart';

/// Content arriving: fades in and rises a few points on a spring, once, the
/// first time it is built. [index] staggers siblings so a list lands in
/// order rather than all at once.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    super.key,
    this.index = 0,
    this.rise = 12,
  });

  final Widget child;

  /// Position among siblings; each step waits a little longer.
  final int index;

  /// How far below its place the child starts, in logical pixels.
  final double rise;

  /// Gap between siblings. Capped so a long list never waits.
  static const Duration step = Duration(milliseconds: 40);
  static const int _maxSteps = 8;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Springs.standardCurve.settle,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Springs.standardCurve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    final int steps = math.min(widget.index, Reveal._maxSteps);
    Future<void>.delayed(Reveal.step * steps, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (BuildContext context, Widget? child) => Opacity(
      opacity: _c.value.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, widget.rise * (1 - _t.value)),
        child: child,
      ),
    ),
  );
}

/// Tabs that keep their state but switch with a fade-through: the old tab
/// fades out quickly, then the new one fades in while growing from 96
/// percent. Only the visible tab ticks.
class FadeThroughStack extends StatefulWidget {
  const FadeThroughStack({
    required this.index,
    required this.children,
    super.key,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FadeThroughStack> createState() => _FadeThroughStackState();
}

class _FadeThroughStackState extends State<FadeThroughStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  int? _leaving;

  @override
  void didUpdateWidget(FadeThroughStack old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      _leaving = null;
      return;
    }
    _leaving = old.index;
    _c.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _leaving = null);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, _) {
        final double t = _c.value;
        // Outgoing uses the first 35 percent, incoming the rest.
        final double out = (1 - t / 0.35).clamp(0.0, 1.0);
        final double inT = Curves.easeOutCubic.transform(
          ((t - 0.35) / 0.65).clamp(0.0, 1.0),
        );
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            for (int i = 0; i < widget.children.length; i++)
              _layer(i, out: out, inT: inT),
          ],
        );
      },
    );
  }

  Widget _layer(int i, {required double out, required double inT}) {
    final bool current = i == widget.index;
    final bool leaving = i == _leaving;
    final Widget child = TickerMode(
      enabled: current,
      child: widget.children[i],
    );
    if (!current && !leaving) {
      return Offstage(child: child);
    }
    if (leaving) {
      return IgnorePointer(
        child: Opacity(opacity: out, child: child),
      );
    }
    return Opacity(
      opacity: _leaving == null ? 1 : inT,
      child: Transform.scale(
        scale: _leaving == null ? 1 : 0.96 + 0.04 * inT,
        child: child,
      ),
    );
  }
}

/// Swaps its child with a slide from the side the new [index] lies on, so
/// moving right through categories feels like moving right.
class DirectionalSwitcher extends StatefulWidget {
  const DirectionalSwitcher({
    required this.index,
    required this.child,
    super.key,
  });

  final int index;

  /// Must carry a key that changes with [index].
  final Widget child;

  @override
  State<DirectionalSwitcher> createState() => _DirectionalSwitcherState();
}

class _DirectionalSwitcherState extends State<DirectionalSwitcher> {
  int _direction = 1;

  @override
  void didUpdateWidget(DirectionalSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _direction = widget.index > old.index ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int direction = _direction;
    return AnimatedSwitcher(
      duration: GDesign.motion(context, const Duration(milliseconds: 320)),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[...previous, ?current],
      ),
      transitionBuilder: (Widget child, Animation<double> animation) {
        final bool incoming = child.key == widget.child.key;
        final double from = (incoming ? 0.12 : -0.12) * direction;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(from, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// A number that counts up to [value] the first time it shows, and glides
/// to each new value after that.
class CountUpText extends StatelessWidget {
  const CountUpText({
    required this.value,
    required this.format,
    required this.style,
    super.key,
  });

  final num value;
  final String Function(num value) format;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: value.toDouble()),
    duration: GDesign.motion(context, const Duration(milliseconds: 900)),
    curve: Curves.easeOutCubic,
    builder: (BuildContext context, double v, _) =>
        Text(format(v), style: style),
  );
}
