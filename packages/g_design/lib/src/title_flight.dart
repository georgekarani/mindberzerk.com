import 'dart:math' as math;

import 'package:flutter/cupertino.dart'
    show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:flutter/material.dart';

import 'icons.dart';
import 'theme.dart';
import 'tokens.dart';

/// Hero tag shared by a page's title and the next page's back label, so the
/// title shrinks into the back button on push and grows back on pop.
Object titleHeroTag(String title) => 'g-title:$title';

/// A title that flies between a large heading and a back label.
///
/// Both ends use this widget with the same text; the flight lerps from the
/// large title style to the back label style as the top route's animation
/// runs, which reads correctly in both directions.
class TitleHero extends StatelessWidget {
  const TitleHero({
    required this.text,
    required this.child,
    super.key,
    this.enabled = true,
  });

  final String text;
  final Widget child;

  /// Off when this copy is not the one on screen (a collapsed large title).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Hero(
      tag: titleHeroTag(text),
      // Text has no size of its own to animate; lerp the style instead.
      flightShuttleBuilder:
          (
            BuildContext flight,
            Animation<double> animation,
            HeroFlightDirection _,
            BuildContext _,
            BuildContext _,
          ) {
            final GDesignTheme g = GDesignTheme.of(flight);
            return AnimatedBuilder(
              animation: animation,
              builder: (BuildContext _, Widget? _) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  text,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle.lerp(
                    g.largeTitle(),
                    g.body(),
                    Curves.easeInOut.transform(animation.value),
                  ),
                ),
              ),
            );
          },
      child: child,
    );
  }
}

/// Pull to refresh in the kit's own look: an accent ring that draws itself
/// as the page is pulled, spins while the work runs, and turns into a check
/// when it is done.
class GRefreshControl extends StatelessWidget {
  const GRefreshControl({required this.onRefresh, super.key});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => CupertinoSliverRefreshControl(
    onRefresh: onRefresh,
    refreshTriggerPullDistance: 96,
    refreshIndicatorExtent: 64,
    builder:
        (
          BuildContext context,
          RefreshIndicatorMode mode,
          double pulled,
          double trigger,
          double _,
        ) => _RefreshRing(
          mode: mode,
          progress: trigger <= 0 ? 0 : (pulled / trigger).clamp(0.0, 1.0),
        ),
  );
}

class _RefreshRing extends StatefulWidget {
  const _RefreshRing({required this.mode, required this.progress});

  final RefreshIndicatorMode mode;

  /// How far toward the trigger the page has been pulled, 0 to 1.
  final double progress;

  @override
  State<_RefreshRing> createState() => _RefreshRingState();
}

class _RefreshRingState extends State<_RefreshRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  bool get _working =>
      widget.mode == RefreshIndicatorMode.refresh ||
      widget.mode == RefreshIndicatorMode.armed;

  @override
  void didUpdateWidget(_RefreshRing old) {
    super.didUpdateWidget(old);
    if (_working && !_spin.isAnimating) {
      if (MediaQuery.disableAnimationsOf(context)) return;
      _spin.repeat();
    } else if (!_working && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final bool done = widget.mode == RefreshIndicatorMode.done;
    if (widget.mode == RefreshIndicatorMode.inactive) {
      return const SizedBox.shrink();
    }
    return Center(
      child: SizedBox.square(
        dimension: 28,
        child: AnimatedSwitcher(
          duration: GDesign.motion(context, GDesign.fast),
          transitionBuilder: (Widget child, Animation<double> a) =>
              ScaleTransition(scale: a, child: child),
          child: done
              ? Icon(
                  GIcons.check,
                  key: const ValueKey<String>('done'),
                  size: 22,
                  color: g.accentText,
                )
              : RotationTransition(
                  key: const ValueKey<String>('ring'),
                  turns: _spin,
                  child: CustomPaint(
                    painter: _Ring(
                      // Full sweep less a gap once armed, so the spin shows.
                      sweep: _working ? 0.8 : widget.progress,
                      track: g.text.withValues(alpha: 0.12),
                      ink: g.accent,
                    ),
                    size: const Size.square(28),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({required this.sweep, required this.track, required this.ink});

  final double sweep;
  final Color track;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 3;
    final Rect box = (Offset.zero & size).deflate(stroke / 2);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(box, 0, math.pi * 2, false, paint..color = track);
    if (sweep <= 0) return;
    canvas.drawArc(
      box,
      -math.pi / 2,
      math.pi * 2 * sweep,
      false,
      paint..color = ink,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.sweep != sweep || old.track != track || old.ink != ink;
}
