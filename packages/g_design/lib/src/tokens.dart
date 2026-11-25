import 'package:flutter/widgets.dart';

/// Layout, shape, type and motion constants for every Mindberzerk app.
///
/// The language is Apple's system (type scale, materials on chrome only,
/// springs, haptics) with Airbnb's layout (photos lead, cards, a category
/// bar, one warm accent, generous space). Values are logical pixels drawn on
/// a 360 x 800 dp board.
abstract final class GDesign {
  /// Bundled faces. Package fonts resolve under `packages/<name>/`.
  static const String fontFamily = 'packages/g_design/Inter';
  static const String iconFamily = 'Lucide';
  static const String package = 'g_design';

  // Spacing, on an 8 pt grid with 4 pt half steps.
  static const double gutter = 20;
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  /// The smallest thing a thumb is asked to hit.
  static const double touch = 48;

  // Type scale. A screen uses at most three of these.
  static const double largeTitle = 34;
  static const double title1 = 28;
  static const double title2 = 22;
  static const double headline = 17;
  static const double body = 17;
  static const double footnote = 13;
  static const double caption = 13;
  static const double caption2 = 12;

  // Shapes.
  static const double cardRadius = 16;
  static const double tileRadius = 12;
  static const double buttonRadius = 12;
  static const double chipRadius = 14;
  static const double sheetRadius = 28;

  // Chrome.
  static const double navBarHeight = 44;
  static const double largeTitleHeight = 52;
  static const double tabBarHeight = 64;

  /// Gap between the tab bar and the screen sides and gesture area.
  static const double tabBarInset = 12;
  static const double categoryBarHeight = 64;
  static const double materialSigma = 24;
  static const double rowMinHeight = 52;
  static const double buttonHeight = 50;
  static const double pillHeight = 48;
  static const double chipHeight = 28;

  // Motion durations, used where a spring is not the right tool (fades).
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Curve enter = Curves.easeOutCubic;

  /// A duration that collapses to zero when the system asks for less motion.
  static Duration motion(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  // ── Legacy names, kept until every screen is rebuilt. ────────────────────
  static const double navHeight = tabBarHeight;
  static const double navInset = tabBarInset;
  static const double headerHeight = 48;
  static const double headerGap = 8;
  static const double glassSigma = materialSigma;
  static const double sheetPeek = 0.22;
  static const double sheetHalf = 0.5;
  static const double sheetFull = 0.92;
  static const double displayLarge = 64;
  static const double display = 56;
  static const double compact = 36;
  static const double title = title2;
  static const double headerTitle = 20;
  static const double label = 11;
  static const double labelTracking = 0.99;
}
