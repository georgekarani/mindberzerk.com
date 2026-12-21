import 'package:flutter/material.dart';

import 'tokens/colors.dart';
import 'tokens/script_fallback.dart';

export 'tokens/colors.dart';
export 'tokens/radii.dart';
export 'tokens/script_fallback.dart';
export 'tokens/spacing.dart';
export 'tokens/typography.dart';

/// House ThemeData — applies to Settings, Themes, dialogs.
/// The desktop shells do NOT use this; they are painted from a ThemeSpec.
ThemeData buildGTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: GColors.bg,
    colorScheme: base.colorScheme.copyWith(
      surface: GColors.surface,
      primary: GColors.accent,
      error: GColors.danger,
    ),
    // Material replaces DefaultTextStyle with the text theme under every
    // Scaffold and dialog, so the script fallback has to live here as well as
    // at the app root.
    textTheme: base.textTheme.apply(
      bodyColor: GColors.text,
      displayColor: GColors.text,
      fontFamilyFallback: kScriptFallback,
    ),
    dividerColor: GColors.line,
    // InkRipple, not InkSparkle: the sparkle splash is shader-based and can
    // cost a frame on first touch on a budget device.
    splashFactory: InkRipple.splashFactory,
  );
}
