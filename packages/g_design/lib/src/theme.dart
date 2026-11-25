import 'package:flutter/material.dart';

import 'tokens.dart';

/// The palette and type an app hands to the shared widgets.
///
/// Registered once in `ThemeData.extensions`. Neutral greys carry everything;
/// [accent] is reserved for the primary action and for selection.
@immutable
class GDesignTheme extends ThemeExtension<GDesignTheme> {
  const GDesignTheme({
    required this.brightness,
    required this.ground,
    required this.grouped,
    required this.card,
    required this.fill,
    required this.material,
    required this.materialEdge,
    required this.hairline,
    required this.text,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.accentText,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.warning,
    required this.scrim,
    required this.shadow,
    required this.sans,
    required this.mono,
  });

  /// The approved light palette with a given accent.
  factory GDesignTheme.light({
    required Color accent,
    required Color accentText,
    required TextStyle sans,
    required TextStyle mono,
  }) => GDesignTheme(
    brightness: Brightness.light,
    ground: const Color(0xFFFFFFFF),
    grouped: const Color(0xFFF5F5F5),
    card: const Color(0xFFFFFFFF),
    fill: const Color(0xFFF2F2F2),
    material: const Color(0xB8FFFFFF),
    materialEdge: const Color(0x0F000000),
    hairline: const Color(0xFFEBEBEB),
    text: const Color(0xFF222222),
    muted: const Color(0xFF6A6A6A),
    faint: const Color(0xFFB0B0B0),
    accent: accent,
    accentText: accentText,
    onAccent: const Color(0xFFFFFFFF),
    danger: const Color(0xFFD92D20),
    onDanger: const Color(0xFFFFFFFF),
    success: const Color(0xFF1E8E3E),
    warning: const Color(0xFFB25E00),
    scrim: const Color(0x66000000),
    shadow: const Color(0x1F000000),
    sans: sans,
    mono: mono,
  );

  /// The approved dark palette with a given accent.
  factory GDesignTheme.dark({
    required Color accent,
    required Color accentText,
    required TextStyle sans,
    required TextStyle mono,
  }) => GDesignTheme(
    brightness: Brightness.dark,
    ground: const Color(0xFF000000),
    grouped: const Color(0xFF000000),
    card: const Color(0xFF1C1C1E),
    // One step above the card, so fills (segmented tracks, secondary
    // buttons, idle tiles) stay visible when they sit on a card.
    fill: const Color(0xFF2C2C2E),
    material: const Color(0xB81E1E20),
    materialEdge: const Color(0x14FFFFFF),
    hairline: const Color(0xFF2C2C2E),
    text: const Color(0xFFF5F5F7),
    muted: const Color(0xFFA1A1A6),
    faint: const Color(0xFF48484A),
    accent: accent,
    accentText: accentText,
    onAccent: const Color(0xFFFFFFFF),
    danger: const Color(0xFFFF453A),
    onDanger: const Color(0xFFFFFFFF),
    success: const Color(0xFF30D158),
    warning: const Color(0xFFFF9F0A),
    scrim: const Color(0x99000000),
    shadow: const Color(0x80000000),
    sans: sans,
    mono: mono,
  );

  final Brightness brightness;

  /// Plain screens: photo grids, the viewer, Home.
  final Color ground;

  /// Behind grouped lists, so the white cards read as cards.
  final Color grouped;

  /// Grouped list sections, sheets and solid fallbacks for material.
  final Color card;

  /// Search fields, segmented tracks, secondary buttons.
  final Color fill;

  /// Translucent chrome. Only bars, sheets and chips over photos use it.
  final Color material;
  final Color materialEdge;
  final Color hairline;

  /// Primary, secondary and tertiary text.
  final Color text;
  final Color muted;
  final Color faint;

  /// Fill for the primary action and selection marks.
  final Color accent;

  /// The accent where it sits as text or a small glyph on a surface.
  final Color accentText;
  final Color onAccent;
  final Color danger;
  final Color onDanger;
  final Color success;
  final Color warning;
  final Color scrim;
  final Color shadow;

  /// Base style for words. Size, weight and colour are set per role below.
  final TextStyle sans;

  /// Base style for numbers that tick, with tabular figures.
  final TextStyle mono;

  // ── Legacy names, kept until every screen is rebuilt. ────────────────────
  Color get glass => material;
  Color get glassBorder => materialEdge;
  Color get sheet => card;
  Color get raised => fill;
  Color get accentSoft => accent.withValues(alpha: 0.12);

  bool get isDark => brightness == Brightness.dark;

  /// The registered theme. Throws when an app forgot to register it, which is
  /// a wiring mistake to surface on the first frame rather than paper over.
  static GDesignTheme of(BuildContext context) {
    final GDesignTheme? theme = Theme.of(context).extension<GDesignTheme>();
    if (theme == null) {
      throw StateError('GDesignTheme is missing from ThemeData.extensions.');
    }
    return theme;
  }

  // ── Type roles. Tracking follows Apple's optical sizes. ──────────────────
  TextStyle _role(
    double size,
    double line,
    FontWeight weight,
    double tracking,
    Color? color,
  ) => sans.copyWith(
    fontSize: size,
    height: line / size,
    fontWeight: weight,
    letterSpacing: tracking,
    color: color ?? text,
  );

  TextStyle largeTitle({Color? color}) =>
      _role(GDesign.largeTitle, 41, FontWeight.w700, -0.68, color);

  TextStyle title1({Color? color}) =>
      _role(GDesign.title1, 34, FontWeight.w700, -0.5, color);

  TextStyle title2({Color? color}) =>
      _role(GDesign.title2, 28, FontWeight.w700, -0.35, color);

  TextStyle headline({Color? color}) =>
      _role(GDesign.headline, 22, FontWeight.w600, -0.2, color);

  TextStyle body({Color? color, FontWeight weight = FontWeight.w400}) =>
      _role(GDesign.body, 22, weight, -0.2, color);

  TextStyle footnote({Color? color, FontWeight weight = FontWeight.w400}) =>
      _role(GDesign.footnote, 18, weight, 0, color ?? muted);

  TextStyle caption({Color? color, FontWeight weight = FontWeight.w400}) =>
      _role(GDesign.caption2, 16, weight, 0, color ?? muted);

  /// Numbers that change in place, so digits do not shift as they count.
  TextStyle figures(TextStyle base) => base.copyWith(
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  /// Legacy 11 dp caps label. New screens use [footnote] in sentence case.
  TextStyle label({Color? color}) => sans.copyWith(
    fontSize: GDesign.label,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: GDesign.labelTracking,
    color: color ?? muted,
  );

  @override
  GDesignTheme copyWith({
    Brightness? brightness,
    Color? ground,
    Color? grouped,
    Color? card,
    Color? fill,
    Color? material,
    Color? materialEdge,
    Color? hairline,
    Color? text,
    Color? muted,
    Color? faint,
    Color? accent,
    Color? accentText,
    Color? onAccent,
    Color? danger,
    Color? onDanger,
    Color? success,
    Color? warning,
    Color? scrim,
    Color? shadow,
    TextStyle? sans,
    TextStyle? mono,
  }) => GDesignTheme(
    brightness: brightness ?? this.brightness,
    ground: ground ?? this.ground,
    grouped: grouped ?? this.grouped,
    card: card ?? this.card,
    fill: fill ?? this.fill,
    material: material ?? this.material,
    materialEdge: materialEdge ?? this.materialEdge,
    hairline: hairline ?? this.hairline,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    faint: faint ?? this.faint,
    accent: accent ?? this.accent,
    accentText: accentText ?? this.accentText,
    onAccent: onAccent ?? this.onAccent,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    scrim: scrim ?? this.scrim,
    shadow: shadow ?? this.shadow,
    sans: sans ?? this.sans,
    mono: mono ?? this.mono,
  );

  @override
  GDesignTheme lerp(covariant GDesignTheme? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return GDesignTheme(
      brightness: t < 0.5 ? brightness : other.brightness,
      ground: mix(ground, other.ground),
      grouped: mix(grouped, other.grouped),
      card: mix(card, other.card),
      fill: mix(fill, other.fill),
      material: mix(material, other.material),
      materialEdge: mix(materialEdge, other.materialEdge),
      hairline: mix(hairline, other.hairline),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      faint: mix(faint, other.faint),
      accent: mix(accent, other.accent),
      accentText: mix(accentText, other.accentText),
      onAccent: mix(onAccent, other.onAccent),
      danger: mix(danger, other.danger),
      onDanger: mix(onDanger, other.onDanger),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      scrim: mix(scrim, other.scrim),
      shadow: mix(shadow, other.shadow),
      sans: TextStyle.lerp(sans, other.sans, t) ?? other.sans,
      mono: TextStyle.lerp(mono, other.mono, t) ?? other.mono,
    );
  }
}
