/// The launcher's own buttons, drawn as the person chose (Settings > Icons >
/// Button icons), or as the distro draws them when nothing is chosen.
///
/// Chrome glyphs are Flutter vectors on purpose. App icons go through the
/// native pipeline because it owns their cache and pack lookup; a button is
/// one glyph at bar size with nothing to look up, the same as the Material
/// icon it replaces.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs/chrome_icons.dart';
import '../../engine/effective_theme.dart';

/// Glyphs a button can wear, by stored id. Append only: an id is stored in
/// prefs, so renaming one would drop every button that wears it.
const chromeGlyphs = <String, IconData>{
  'grid': Icons.grid_view_rounded,
  'apps': Icons.apps_rounded,
  'menu': Icons.menu_rounded,
  'dashboard': Icons.dashboard_outlined,
  'widgets': Icons.widgets_outlined,
  'circle': Icons.circle_outlined,
  'hexagon': Icons.hexagon_outlined,
  'star': Icons.star_outline_rounded,
  'bolt': Icons.bolt_rounded,
  'leaf': Icons.eco_outlined,
  'flame': Icons.local_fire_department_outlined,
  'rocket': Icons.rocket_launch_outlined,
  'terminal': Icons.terminal_rounded,
  'explore': Icons.explore_outlined,
  'blur': Icons.blur_on_rounded,
  'search': Icons.search_rounded,
  'tune': Icons.tune_rounded,
  'power': Icons.power_settings_new_rounded,
};

/// [slot]'s button: the saved choice, else [fallback].
///
/// Watches only its own slot, so changing one button does not rebuild the
/// others, and a theme that has not loaded yet draws [fallback] rather than an
/// empty box.
class ChromeIcon extends ConsumerWidget {
  const ChromeIcon({
    super.key,
    required this.slot,
    required this.size,
    required this.color,
    required this.fallback,
  });

  final String slot;

  /// The glyph size the distro's own drawing uses here.
  final double size;

  /// The ink the distro's own drawing uses here.
  final Color color;

  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final raw = ref.watch(
      effectiveThemeProvider.select((t) => t.value?.prefs.chromeIcons[slot]),
    );
    final accent = ref.watch(
      effectiveThemeProvider.select((t) => t.value?.palette.accent),
    );
    return ChromeIconView(
      choice: ChromeIcons.parse(raw),
      size: size,
      color: color,
      accent: accent,
      fallback: fallback,
    );
  }
}

/// A decoded choice, drawn. No `ref`, for widgets that hold none (GnomeDock,
/// whose golden tests run without a ProviderScope) and for previews of a
/// choice that is not saved yet.
class ChromeIconView extends StatelessWidget {
  const ChromeIconView({
    super.key,
    required this.choice,
    required this.size,
    required this.color,
    required this.fallback,
    this.accent,
  });

  final ChromeIconChoice? choice;
  final double size;
  final Color color;

  /// The distro's accent, which the pastel plate is made from. Falls back to
  /// [color] where no theme is to hand.
  final Color? accent;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final c = choice;
    if (c == null) return fallback;

    // A plate or a photo fills a circle a little larger than the bare glyph,
    // so the mark inside it lands at the size the bare glyph had.
    final plateSize = size * 1.35;

    if (c.isImage) {
      return ClipOval(
        child: Image.file(
          File(c.imagePath!),
          width: plateSize,
          height: plateSize,
          fit: BoxFit.cover,
          // A photo deleted behind the launcher's back reads as the default,
          // not as a broken-image box in the dock.
          errorBuilder: (_, __, ___) => fallback,
        ),
      );
    }

    final data = chromeGlyphs[c.glyph];
    if (data == null) return fallback;

    final (Color? fill, Color ink) = switch (c.plate) {
      ChromePlate.glass => (Colors.white.withValues(alpha: 0.22), Colors.white),
      ChromePlate.mono => (Colors.white, const Color(0xFF111111)),
      ChromePlate.pastel => (
          Color.lerp(accent ?? color, Colors.white, 0.62)!,
          Color.lerp(accent ?? color, Colors.black, 0.55)!,
        ),
      _ => (null, color),
    };

    if (fill == null) return Icon(data, size: size, color: ink);

    return Container(
      width: plateSize,
      height: plateSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Icon(data, size: size * 0.8, color: ink),
    );
  }
}
