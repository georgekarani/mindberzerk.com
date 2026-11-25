import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'effects.dart';
import 'motion.dart';

/// Takes a snapshot of whatever a [RepaintBoundary] keyed by [boundary] is
/// showing, with its rectangle in global coordinates. Null when the boundary
/// is not on screen.
Future<(ui.Image, Rect)?> _snapshot(
  BuildContext context,
  GlobalKey boundary,
) async {
  final RenderObject? object = boundary.currentContext?.findRenderObject();
  if (object is! RenderRepaintBoundary || !object.attached) return null;
  final Rect rect = MatrixUtils.transformRect(
    object.getTransformTo(null),
    Offset.zero & object.size,
  );
  // Capped: the effect reads as dust long before it reads as resolution, and
  // a full 3x snapshot of the viewer is 6 MB of pixels for nothing.
  final double ratio = math.min(1.5, MediaQuery.devicePixelRatioOf(context));
  final ui.Image image = await object.toImage(pixelRatio: ratio);
  return (image, rect);
}

/// Breaks a photo into dust that drifts away on the wind.
///
/// Reserved for a permanent delete: nothing else in the apps may look like
/// this, so the effect always means "gone for good". Under [GEffects] lite or
/// reduced motion the snapshot simply fades.
abstract final class Dust {
  /// Covers the widget inside [boundary] with its own snapshot and scatters
  /// it. The returned future completes as soon as the snapshot is in place,
  /// so the caller can remove the real widget underneath straight away; the
  /// dust plays on by itself and cleans up after.
  static Future<void> scatter(BuildContext context, GlobalKey boundary) async {
    final bool lite =
        GEffects.liteOf(context) || MediaQuery.disableAnimationsOf(context);
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final (ui.Image, Rect)? shot = await _snapshot(context, boundary);
    if (shot == null) return;
    Haptics.destroy();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => IgnorePointer(
        child: _DustLayer(
          image: shot.$1,
          rect: shot.$2,
          lite: lite,
          onDone: () {
            entry.remove();
            shot.$1.dispose();
          },
        ),
      ),
    );
    overlay.insert(entry);
  }
}

class _DustLayer extends StatefulWidget {
  const _DustLayer({
    required this.image,
    required this.rect,
    required this.lite,
    required this.onDone,
  });

  final ui.Image image;
  final Rect rect;
  final bool lite;
  final VoidCallback onDone;

  @override
  State<_DustLayer> createState() => _DustLayerState();
}

class _DustLayerState extends State<_DustLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.lite ? 240 : 1400),
  );

  late final _Grains _grains = _Grains.of(widget.image);

  @override
  void initState() {
    super.initState();
    _t.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: widget.lite
            ? _FadePainter(widget.image, widget.rect, _t)
            : _DustPainter(widget.image, widget.rect, _grains, _t),
      ),
    );
  }
}

/// The particle field, computed once per snapshot.
class _Grains {
  _Grains(
    this.count,
    this.cell,
    this.rects,
    this.origin,
    this.drift,
    this.delay,
  );

  /// Splits the image into roughly 5000 square grains. Each grain keeps its
  /// own source rectangle, so it is drawn with its own pixels.
  factory _Grains.of(ui.Image image) {
    final int w = image.width;
    final int h = image.height;
    final double cell = math.max(2, math.sqrt(w * h / 5000)).floorToDouble();
    final int cols = (w / cell).ceil();
    final int rows = (h / cell).ceil();
    final int count = cols * rows;
    final math.Random random = math.Random(w * 31 + h);

    final Float32List rects = Float32List(count * 4);
    final Float32List origin = Float32List(count * 2);
    final Float32List drift = Float32List(count * 2);
    final Float32List delay = Float32List(count);

    int i = 0;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final double x = c * cell;
        final double y = r * cell;
        rects[i * 4] = x;
        rects[i * 4 + 1] = y;
        rects[i * 4 + 2] = math.min(x + cell, w.toDouble());
        rects[i * 4 + 3] = math.min(y + cell, h.toDouble());
        origin[i * 2] = x;
        origin[i * 2 + 1] = y;
        // The wind blows from the left: grains further right leave later,
        // with enough noise that the edge reads as crumbling, not a wipe.
        delay[i] = (x / w) * 0.45 + random.nextDouble() * 0.18;
        drift[i * 2] = 40 + random.nextDouble() * 120;
        drift[i * 2 + 1] = -(30 + random.nextDouble() * 150);
        i++;
      }
    }
    return _Grains(count, cell, rects, origin, drift, delay);
  }

  final int count;
  final double cell;
  final Float32List rects;
  final Float32List origin;

  /// Logical pixels each grain travels by the end of its life.
  final Float32List drift;

  /// Fraction of the animation before a grain starts to move.
  final Float32List delay;
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.image, this.rect, this.grains, this.t) : super(repaint: t);

  final ui.Image image;
  final Rect rect;
  final _Grains grains;
  final Animation<double> t;

  /// Fraction of the animation each grain spends in flight.
  static const double _life = 0.4;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = rect.width / image.width;
    final int n = grains.count;
    final Float32List transforms = Float32List(n * 4);
    final Int32List colors = Int32List(n);
    final double now = t.value;

    for (int i = 0; i < n; i++) {
      final double p = ((now - grains.delay[i]) / _life).clamp(0.0, 1.0);
      final double ease = 1 - math.pow(1 - p, 3).toDouble();
      final double s = scale * (1 - 0.5 * p);
      // A small sideways wobble so grains do not travel in ruler lines.
      final double wobble =
          math.sin((grains.origin[i * 2 + 1] + p * 40) * 0.08) * 6 * p;
      transforms[i * 4] = s;
      transforms[i * 4 + 1] = 0;
      transforms[i * 4 + 2] =
          rect.left + grains.origin[i * 2] * scale + grains.drift[i * 2] * ease;
      transforms[i * 4 + 3] =
          rect.top +
          grains.origin[i * 2 + 1] * scale +
          grains.drift[i * 2 + 1] * ease +
          wobble;
      final int alpha = (255 * (1 - p)).round();
      // White at the grain's opacity; modulate scales the pixels by it.
      colors[i] = (alpha << 24) | 0xFFFFFF;
    }

    canvas.drawRawAtlas(
      image,
      transforms,
      grains.rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_DustPainter old) => false;
}

class _FadePainter extends CustomPainter {
  _FadePainter(this.image, this.rect, this.t) : super(repaint: t);

  final ui.Image image;
  final Rect rect;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    paintImage(
      canvas: canvas,
      rect: rect,
      image: image,
      fit: BoxFit.fill,
      opacity: 1 - t.value,
    );
  }

  @override
  bool shouldRepaint(_FadePainter old) => false;
}

/// Sends a photo back where it came from: it lifts, shrinks and flies to
/// [target] (by default the top of the screen), landing with a light tap.
///
/// Used for restore. Like [Dust.scatter], the future completes once the
/// snapshot has taken the widget's place.
abstract final class Flight {
  static Future<void> home(
    BuildContext context,
    GlobalKey boundary, {
    Rect? target,
    Duration stagger = Duration.zero,
  }) async {
    final bool lite =
        GEffects.liteOf(context) || MediaQuery.disableAnimationsOf(context);
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final Size screen = MediaQuery.sizeOf(context);
    final double top = MediaQuery.paddingOf(context).top;
    final (ui.Image, Rect)? shot = await _snapshot(context, boundary);
    if (shot == null) return;

    final Rect to =
        target ??
        Rect.fromCenter(
          center: Offset(screen.width / 2, top + 8),
          width: 28,
          height: 28 * shot.$2.height / shot.$2.width,
        );

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => IgnorePointer(
        child: _FlightLayer(
          image: shot.$1,
          from: shot.$2,
          to: to,
          lite: lite,
          delay: stagger,
          onDone: () {
            entry.remove();
            shot.$1.dispose();
          },
        ),
      ),
    );
    overlay.insert(entry);
  }
}

class _FlightLayer extends StatefulWidget {
  const _FlightLayer({
    required this.image,
    required this.from,
    required this.to,
    required this.lite,
    required this.delay,
    required this.onDone,
  });

  final ui.Image image;
  final Rect from;
  final Rect to;
  final bool lite;
  final Duration delay;
  final VoidCallback onDone;

  @override
  State<_FlightLayer> createState() => _FlightLayerState();
}

class _FlightLayerState extends State<_FlightLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: widget.lite
        ? const Duration(milliseconds: 220)
        : const Duration(milliseconds: 620),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      _t.forward().whenComplete(() {
        if (!widget.lite) Haptics.confirm();
        widget.onDone();
      });
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _t,
        builder: (BuildContext context, Widget? _) {
          final double v = _t.value;
          if (widget.lite) {
            return CustomPaint(
              painter: _StillPainter(widget.image, widget.from, 1 - v, 0),
            );
          }
          // A short lift first, then an arc up to the target.
          final double lift = Curves.easeOut.transform(
            (v / 0.25).clamp(0.0, 1.0),
          );
          final double fly = Curves.easeInCubic.transform(
            ((v - 0.15) / 0.85).clamp(0.0, 1.0),
          );
          final Rect raised = Rect.fromCenter(
            center: widget.from.center,
            width: widget.from.width * (1 + 0.04 * lift),
            height: widget.from.height * (1 + 0.04 * lift),
          );
          final Rect at = Rect.lerp(raised, widget.to, fly)!;
          final double arc = math.sin(fly * math.pi) * -40;
          return CustomPaint(
            painter: _StillPainter(
              widget.image,
              at.shift(Offset(0, arc)),
              1 - 0.6 * fly,
              16 * (1 - fly),
            ),
          );
        },
      ),
    );
  }
}

class _StillPainter extends CustomPainter {
  _StillPainter(this.image, this.rect, this.opacity, this.radius);

  final ui.Image image;
  final Rect rect;
  final double opacity;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    paintImage(
      canvas: canvas,
      rect: rect,
      image: image,
      fit: BoxFit.fill,
      opacity: opacity.clamp(0.0, 1.0),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StillPainter old) =>
      old.rect != rect || old.opacity != opacity || old.radius != radius;
}
