import 'package:flutter/widgets.dart';

/// How far the phone's own font size may grow our text.
///
/// Android goes up to 2x, and the launcher followed it all the way: names were
/// taller than the icons they sit under and settings rows no longer fit. Larger
/// text still gets larger, up to the point where the layout holds.
abstract final class TextCaps {
  /// Every screen: setup, settings, sheets, menus.
  static const app = 1.3;

  /// App and folder names under an icon, the drawers that hold them, desktop
  /// widgets and the panel: everything drawn in a box that cannot grow.
  static const names = 1.15;

  /// The scaler a name is drawn with. Whatever sizes a cell must use this one
  /// too, or the box and the text disagree.
  static TextScaler namesOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: names);
}
