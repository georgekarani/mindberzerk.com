import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'g_icons.dart';
import 'meridian.dart';

/// Motion for the moments between "off" and "on": the connect cards play
/// it, the map stays still. Everything here respects the system's
/// reduce-motion setting by holding still frames.

/// The VPN connect emblem: a ring sweeps around a shield that draws itself,
/// with a soft pulse behind. When [done] turns true the ring fades, the
/// shield fills with [doneTone] and a tick draws in.
class ShieldEmblem extends StatefulWidget {
  const ShieldEmblem({super.key, required this.done, required this.tone, required this.doneTone, this.size = 112});

  final bool done;
  final Color tone;
  final Color doneTone;
  final double size;

  @override
  State<ShieldEmblem> createState() => _ShieldEmblemState();
}

class _ShieldEmblemState extends State<ShieldEmblem> with TickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final _finish = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ShieldEmblem old) {
    super.didUpdateWidget(old);
    if (old.done != widget.done) _sync();
  }

  void _sync() {
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _spin.stop();
      _draw.value = 1;
      _finish.value = widget.done ? 1 : 0;
      return;
    }
    if (widget.done) {
      _draw.value = 1;
      _finish.forward();
      _spin.stop();
    } else {
      _finish.value = 0;
      if (!_draw.isCompleted) _draw.forward();
      if (!_spin.isAnimating) _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _draw.dispose();
    _finish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_spin, _draw, _finish]),
          builder: (context, _) => CustomPaint(
            painter: _ShieldPainter(
              spin: _spin.value,
              draw: Curves.easeInOut.transform(_draw.value),
              finish: _finish.value,
              tone: widget.tone,
              doneTone: widget.doneTone,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  _ShieldPainter({required this.spin, required this.draw, required this.finish, required this.tone, required this.doneTone});

  final double spin;
  final double draw;
  final double finish;
  final Color tone;
  final Color doneTone;

  /// The shield and tick on a 24-unit grid (the icon set's).
  static final _shield = Path()
    ..moveTo(12, 3.5)
    ..lineTo(19, 6)
    ..lineTo(19, 11.5)
    ..cubicTo(19, 16, 16, 19.3, 12, 20.5)
    ..cubicTo(8, 19.3, 5, 16, 5, 11.5)
    ..lineTo(5, 6)
    ..close();
  static final _tick = Path()
    ..moveTo(8.8, 12.2)
    ..lineTo(11.1, 14.5)
    ..lineTo(15.3, 9.9);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final fade = 1 - Curves.easeOut.transform((finish * 1.6).clamp(0.0, 1.0));

    // Pulse behind, while working.
    if (fade > 0) {
      final p = (spin * 2) % 1;
      canvas.drawCircle(c, r * (.55 + .45 * p), Paint()..color = tone.withValues(alpha: .16 * (1 - p) * fade));
      // Track and sweeping arc.
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(c, r, ring..color = tone.withValues(alpha: .13 * fade));
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), spin * 2 * math.pi - math.pi / 2, math.pi * .45, false,
          ring..color = tone.withValues(alpha: fade));
    }

    // Shield: drawn in, then filled on success.
    final scale = size.width * .42 / 24;
    canvas.save();
    canvas.translate(c.dx - 12 * scale, c.dy - 12 * scale);
    canvas.scale(scale);
    final grow = Curves.easeOutBack.transform(finish.clamp(0.0, 1.0));
    if (finish > 0) {
      canvas.save();
      canvas.translate(12, 12);
      canvas.scale(.6 + .4 * grow);
      canvas.translate(-12, -12);
      canvas.drawPath(_shield, Paint()..color = doneTone.withValues(alpha: finish.clamp(0.0, 1.0)));
      canvas.restore();
    }
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round
      ..color = Color.lerp(tone, doneTone, finish)!;
    canvas.drawPath(_part(_shield, draw), outline);
    final tickAt = ((finish - .35) / .65).clamp(0.0, 1.0);
    if (tickAt > 0) {
      canvas.drawPath(
        _part(_tick, Curves.easeOut.transform(tickAt)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }
    canvas.restore();
  }

  /// The first [t] (0..1) of [path]'s length.
  static Path _part(Path path, double t) {
    final out = Path();
    if (t <= 0) return out;
    for (final metric in path.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * t), Offset.zero);
    }
    return out;
  }

  @override
  bool shouldRepaint(_ShieldPainter old) =>
      old.spin != spin || old.draw != draw || old.finish != finish || old.tone != tone || old.doneTone != doneTone;
}

enum MotionStepState { done, active, pending }

/// One line of a connect's progress: a filled check, a live dot, or an
/// empty ring, with its label.
class MotionStep extends StatelessWidget {
  const MotionStep({super.key, required this.label, required this.state, required this.tone});

  final String label;
  final MotionStepState state;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final done = state == MotionStepState.done;
    final active = state == MotionStepState.active;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? tone : null,
            border: done ? null : Border.all(color: active ? tone : m.line, width: 2),
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(GIconsBold.check, size: 12, color: Colors.white)
              : active
                  ? _Breathing(color: tone)
                  : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: state == MotionStepState.pending ? m.muted : m.text,
            ),
          ),
        ),
      ]),
    );
  }
}

/// The live dot inside the active step.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.color});

  final Color color;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween(begin: .6, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color)),
      );
}

/// Onion mode's emblem: three layers that light up as tor reaches each
/// step (0, 1, 2; 3 when done), two dots orbiting while it works, and
/// [child] (the percent) in the middle.
class OnionEmblem extends StatefulWidget {
  const OnionEmblem({super.key, required this.step, required this.tone, required this.child, this.size = 112});

  final int step;
  final Color tone;
  final Widget child;
  final double size;

  @override
  State<OnionEmblem> createState() => _OnionEmblemState();
}

class _OnionEmblemState extends State<OnionEmblem> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 7200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(alignment: Alignment.center, children: [
          // Layers ease in as the step advances.
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.step.toDouble()),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, lit, _) => AnimatedBuilder(
              animation: _c,
              builder: (context, _) => CustomPaint(
                size: Size.square(widget.size),
                painter: _OnionPainter(t: _c.value, lit: lit, tone: widget.tone, working: widget.step < 3),
              ),
            ),
          ),
          widget.child,
        ]),
      ),
    );
  }
}

class _OnionPainter extends CustomPainter {
  _OnionPainter({required this.t, required this.lit, required this.tone, required this.working});

  /// 0..1 over one slow cycle; the orbits run at multiples of it.
  final double t;

  /// How many layers are lit, fractional while one eases in.
  final double lit;
  final Color tone;
  final bool working;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2 - 3;
    final radii = [outer, outer * .74, outer * .48];
    for (var i = 0; i < 3; i++) {
      final on = (lit - i).clamp(0.0, 1.0);
      final alpha = .25 + .75 * on;
      canvas.drawCircle(c, radii[i], Paint()..color = tone.withValues(alpha: (.05 + .04 * i) * alpha));
      canvas.drawCircle(
        c,
        radii[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = tone.withValues(alpha: alpha),
      );
    }
    if (!working) return;
    final a1 = t * 3 * 2 * math.pi - math.pi / 2;
    final a2 = -t * 2 * 2 * math.pi - math.pi / 2;
    canvas.drawCircle(c + Offset(math.cos(a1), math.sin(a1)) * radii[0], 4.5, Paint()..color = tone);
    canvas.drawCircle(c + Offset(math.cos(a2), math.sin(a2)) * radii[1], 3.5, Paint()..color = tone.withValues(alpha: .8));
  }

  @override
  bool shouldRepaint(_OnionPainter old) => old.t != t || old.lit != lit || old.tone != tone || old.working != working;
}

/// The route a Tor connection takes, as dots: You, then the three hops,
/// then the web. [reached] hops are lit (the exit and the web in
/// [doneTone]); a dot travels the line while [working].
class HopPath extends StatefulWidget {
  const HopPath({
    super.key,
    required this.labels,
    required this.reached,
    required this.tone,
    required this.doneTone,
    required this.working,
  });

  /// You, bridge or guard, relay, exit, web.
  final List<String> labels;
  final int reached;
  final Color tone;
  final Color doneTone;
  final bool working;

  @override
  State<HopPath> createState() => _HopPathState();
}

class _HopPathState extends State<HopPath> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(HopPath old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.working && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final n = widget.labels.length;
    Color dot(int i) {
      if (i == 0) return m.text;
      if (i > widget.reached) return m.line;
      return i >= n - 2 ? widget.doneTone : widget.tone;
    }

    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      const inset = 10.0;
      final span = w - inset * 2;
      return SizedBox(
        height: 40,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: inset, right: inset, top: 7, child: Container(height: 2, color: m.line)),
          if (widget.working)
            AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                // Travels only as far as tor has got.
                final reach = (widget.reached.clamp(1, n - 1)) / (n - 1);
                final x = inset + span * reach * Curves.easeInOut.transform(_c.value);
                return Positioned(
                  left: x - 6,
                  top: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.tone,
                      boxShadow: [BoxShadow(color: widget.tone.withValues(alpha: .3), spreadRadius: 4)],
                    ),
                  ),
                );
              },
            ),
          for (var i = 0; i < n; i++)
            Positioned(
              left: inset + span * i / (n - 1) - 30,
              width: 60,
              top: 0,
              child: Column(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dot(i),
                    border: Border.all(color: m.surface, width: 3),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: m.muted),
                ),
              ]),
            ),
        ]),
      );
    });
  }
}
