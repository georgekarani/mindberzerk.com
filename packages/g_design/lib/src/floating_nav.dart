import 'package:flutter/material.dart';

import 'glass.dart';
import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

@immutable
class FloatingNavItem {
  const FloatingNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The floating tab bar: one material capsule, every tab labelled, the
/// selected tab in the accent.
///
/// Meant for `Scaffold.bottomNavigationBar` with `extendBody: true`, so the
/// body runs underneath and its bottom padding stops above the capsule.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    required this.items,
    required this.index,
    required this.onSelected,
    super.key,
  });

  final List<FloatingNavItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  /// Height the bar takes from the bottom of the screen, gesture area
  /// included.
  static double reserve(BuildContext context) =>
      GDesign.tabBarHeight +
      GDesign.tabBarInset +
      MediaQuery.viewPaddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final double gesture = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        GDesign.gutter,
        0,
        GDesign.gutter,
        gesture + GDesign.tabBarInset,
      ),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(GDesign.tabBarHeight / 2),
        shadow: true,
        child: SizedBox(
          height: GDesign.tabBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GDesign.space8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < items.length; i++)
                  Expanded(
                    child: _Cell(
                      item: items[i],
                      selected: i == index,
                      onTap: () {
                        if (i != index) Haptics.select();
                        onSelected(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Color tone = selected ? g.accentText : g.muted;
    final Duration duration = GDesign.motion(context, GDesign.fast);

    return Pressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: item.label,
      scale: 0.92,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // The chosen icon pops on a spring: a quick dip, then home.
            TweenAnimationBuilder<double>(
              key: ValueKey<bool>(selected),
              tween: Tween<double>(begin: selected ? 0.72 : 1, end: 1),
              duration: GDesign.motion(context, Springs.snappyCurve.settle),
              curve: Springs.snappyCurve,
              builder: (BuildContext context, double scale, Widget? child) =>
                  Transform.scale(scale: scale, child: child),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: tone),
                duration: duration,
                builder: (BuildContext context, Color? color, Widget? _) =>
                    Icon(item.icon, size: 24, color: color),
              ),
            ),
            const SizedBox(height: GDesign.space4),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: g.footnote(
                color: tone,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              // Long translations shrink to fit rather than being cut off.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(item.label, maxLines: 1, softWrap: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
