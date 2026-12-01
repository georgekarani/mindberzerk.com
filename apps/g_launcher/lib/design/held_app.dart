/// The app you are holding: lit, and moving, while its menu is open.
///
/// ─── ONE PLACE, EVERY SURFACE ───────────────────────────────────────────────
///
/// A long press opens an app's menu from the dock, the home grid, the drawer,
/// a folder and the panel, on every distro. Animating each of those by hand
/// would be five copies of the same controller and the sixth surface would be
/// the one that forgot. So the menu says which app it is about ([heldAppProvider])
/// and [AppIcon] answers for itself: the held one moves, the rest dim.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the held app moves.
enum HeldMotion { bounce, pulse, wiggle, lift, none }

/// The component key of the app whose menu is open, or null.
final heldAppProvider = NotifierProvider<HeldApp, String?>(HeldApp.new);

class HeldApp extends Notifier<String?> {
  @override
  String? build() => null;

  void hold(String componentKey) => state = componentKey;

  /// Clears only if [componentKey] is still the one held, so a second menu
  /// opened from the first (More) is not undone when the first one closes.
  void release(String componentKey) {
    if (state == componentKey) state = null;
  }
}

/// The user's choice of [HeldMotion], one answer for every distro.
///
/// Stored on its own key rather than in the global prefs bucket: it is a
/// device preference with no distro default to fall back to, and keeping it out
/// of that bucket keeps it out of the promotion rules that bucket carries.
final heldMotionProvider =
    NotifierProvider<HeldMotionPref, HeldMotion>(HeldMotionPref.new);

class HeldMotionPref extends Notifier<HeldMotion> {
  static const _key = 'heldMotion';

  @override
  HeldMotion build() {
    _load();
    return HeldMotion.bounce;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = HeldMotion.values.asNameMap()[prefs.getString(_key)];
    if (saved != null && ref.mounted) state = saved;
  }

  Future<void> set(HeldMotion motion) async {
    state = motion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, motion.name);
  }
}

/// Marks a subtree whose icons must not react, such as the menu's own header:
/// the icon there is a label for the menu, not the app on the home screen.
class HeldExempt extends InheritedWidget {
  const HeldExempt({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HeldExempt>() != null;

  @override
  bool updateShouldNotify(HeldExempt oldWidget) => false;
}

/// Wraps one app's glyph: moves it when held, dims it when another is.
///
/// ─── THE TREE NEVER CHANGES SHAPE ───────────────────────────────────────────
///
/// Opacity and motion are always present, at rest when nothing is held.
/// Swapping a bare child for a wrapped one would remount the icon, and the
/// icon is an async bitmap: every icon on screen would flash on each hold.
class HeldGlyph extends ConsumerWidget {
  const HeldGlyph({
    super.key,
    required this.componentKey,
    required this.child,
  });

  final String componentKey;
  final Widget child;

  /// How far the others fade while one is held.
  static const double dimmed = 0.4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (HeldExempt.of(context)) return child;

    final held = ref.watch(heldAppProvider);
    final isHeld = held == componentKey;
    final motion = ref.watch(heldMotionProvider);
    // The phone's own "remove animations" wins: the held app only lifts,
    // which marks it without anything moving on a loop.
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final effective =
        reduce && motion != HeldMotion.none ? HeldMotion.lift : motion;

    return AnimatedOpacity(
      opacity: held == null || isHeld ? 1 : dimmed,
      duration: const Duration(milliseconds: 160),
      child: HeldMotionView(motion: isHeld ? effective : null, child: child),
    );
  }
}

/// Plays one [HeldMotion] on its child; null rests.
///
/// Public so the settings picker can show each choice moving in place.
class HeldMotionView extends StatefulWidget {
  const HeldMotionView({super.key, required this.motion, required this.child});

  final HeldMotion? motion;
  final Widget child;

  @override
  State<HeldMotionView> createState() => _HeldMotionViewState();
}

class _HeldMotionViewState extends State<HeldMotionView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(HeldMotionView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) _start();
  }

  /// Each motion's period. Lift plays once and holds; the rest loop.
  void _start() {
    _c.stop();
    _c.value = 0;
    switch (widget.motion) {
      case null:
      case HeldMotion.none:
        return;
      case HeldMotion.lift:
        _c.duration = const Duration(milliseconds: 180);
        _c.forward();
      case HeldMotion.bounce:
        _c.duration = const Duration(milliseconds: 900);
        _c.repeat();
      case HeldMotion.pulse:
        _c.duration = const Duration(milliseconds: 1100);
        _c.repeat();
      case HeldMotion.wiggle:
        _c.duration = const Duration(milliseconds: 320);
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
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        var dy = 0.0;
        var scale = 1.0;
        var angle = 0.0;
        switch (widget.motion) {
          case null:
          case HeldMotion.none:
            break;
          case HeldMotion.bounce:
            // One soft hop per period: up, and back down to rest.
            dy = -6 * math.sin(math.pi * t);
          case HeldMotion.pulse:
            scale = 1 + 0.08 * math.sin(math.pi * t);
          case HeldMotion.wiggle:
            angle = 0.07 * math.sin(2 * math.pi * t);
          case HeldMotion.lift:
            final e = Curves.easeOut.transform(t);
            dy = -3 * e;
            scale = 1 + 0.08 * e;
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
