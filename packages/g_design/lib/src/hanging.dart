import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// One photo hanging from a thin string, swinging with the phone.
///
/// It drops in on its string when it first appears and settles with a small
/// sway. [lift] pulls it up and away (kept); [release] snaps the string and
/// lets it fall (set aside). Give each photo its own key so the next one
/// drops in fresh.
///
/// [tilt] is the phone's roll in radians, 0 when upright; the photo hangs
/// along gravity, so tilting the phone swings it. Under reduced motion it
/// hangs still and enters and leaves with fades.
class HangingPhoto extends StatefulWidget {
  const HangingPhoto({
    required this.child,
    required this.aspectRatio,
    super.key,
    this.tilt,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;

  /// Width over height of the photo, so the frame matches it exactly.
  final double aspectRatio;
  final ValueListenable<double>? tilt;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<HangingPhoto> createState() => HangingPhotoState();
}

class HangingPhotoState extends State<HangingPhoto>
    with TickerProviderStateMixin {
  /// 0 above the screen, 1 hanging in place. Springs a little past 1.
  late final AnimationController _drop = AnimationController.unbounded(
    vsync: this,
  );

  /// 0 hanging, 1 gone (up for lift, down for release).
  late final AnimationController _leave = AnimationController(vsync: this);
  bool _falling = false;

  /// Pendulum state, radians and radians per second.
  double _angle = 0;
  double _velocity = 0;
  late final Ticker _swing = createTicker(_step);
  Duration _last = Duration.zero;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    // A small sideways kick on arrival so it sways in rather than sliding.
    _velocity = (math.Random().nextBool() ? 1 : -1) * 0.9;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_still) {
        _drop.value = 1;
        return;
      }
      _drop.animateWith(SpringSimulation(Springs.soft, 0, 1, 0));
      _swing.start();
    });
  }

  @override
  void dispose() {
    _swing.dispose();
    _drop.dispose();
    _leave.dispose();
    super.dispose();
  }

  /// Damped pendulum pulled toward where gravity hangs it.
  void _step(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 30);
    _last = now;
    if (dt == 0) return;
    final double target = (widget.tilt?.value ?? 0).clamp(-0.6, 0.6);
    const double stiffness = 38;
    const double damping = 2.2;
    final double accel =
        -stiffness * math.sin(_angle - target) - damping * _velocity;
    _velocity += accel * dt;
    _angle += _velocity * dt;
    setState(() {});
  }

  /// Pulls the photo up and out of view on its string. Completes when gone.
  Future<void> lift() async {
    _falling = false;
    _leave.duration = _still ? GDesign.fast : const Duration(milliseconds: 460);
    await _leave.animateTo(1, curve: Curves.easeInCubic);
  }

  /// Snaps the string and lets the photo fall. Completes when gone.
  Future<void> release() async {
    _falling = true;
    _velocity += _angle >= 0 ? 1.5 : -1.5;
    _leave.duration = _still ? GDesign.fast : const Duration(milliseconds: 560);
    await _leave.animateTo(1, curve: Curves.easeIn);
  }

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        // The string takes a fifth of the stage; the photo fits the rest.
        final double string = box.maxHeight * 0.2;
        double width = box.maxWidth * 0.78;
        double height = width / widget.aspectRatio;
        final double room = box.maxHeight - string - GDesign.space24;
        if (height > room) {
          height = room;
          width = height * widget.aspectRatio;
        }
        final double travel = string + height + GDesign.space48;

        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_drop, _leave]),
          builder: (BuildContext context, Widget? photo) {
            final double drop = _drop.value;
            final double leave = _leave.value;
            final double fade = _still ? 1 - leave : 1;

            // Lift moves the string and the photo together; a release keeps
            // the string, which retracts, while the photo falls past it.
            final double rise = _falling ? 0 : leave * travel;
            final double fall = _falling ? leave * box.maxHeight : 0;
            final double spin = _falling ? leave * _velocity.sign * 0.5 : 0;
            final double shown = _falling ? string * (1 - leave) : string;

            return Opacity(
              opacity: fade.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, -travel * (1 - drop) - rise),
                child: Transform.rotate(
                  angle: _angle,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: box.maxWidth,
                    height: box.maxHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: <Widget>[
                        // The string.
                        Positioned(
                          top: 0,
                          child: Container(
                            width: 1,
                            height: shown,
                            color: g.muted,
                          ),
                        ),
                        // The pin where string meets photo.
                        Positioned(
                          top: shown - 3,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: g.muted,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          top: string + fall,
                          child: Transform.rotate(
                            angle: spin,
                            child: SizedBox(
                              width: width,
                              height: height,
                              child: photo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          child: Pressable(
            onTap: widget.onTap,
            semanticLabel: widget.semanticLabel,
            scale: 0.98,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GDesign.tileRadius),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: g.shadow,
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(GDesign.tileRadius),
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The phone's roll from its accelerometer, smoothed, as a listenable for
/// [HangingPhoto.tilt]. The app feeds raw readings in with [add].
class TiltSignal extends ValueNotifier<double> {
  TiltSignal() : super(0);

  /// [x] and [y] are the accelerometer's first two axes in m/s². Upright,
  /// y carries gravity; the angle is where gravity points across the screen.
  void add(double x, double y) {
    if (x == 0 && y == 0) return;
    final double raw = math.atan2(-x, y);
    // A light low-pass filter: sensor noise would otherwise make the photo
    // tremble even on a table.
    value = value + (raw - value) * 0.25;
  }
}
