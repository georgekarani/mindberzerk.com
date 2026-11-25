import 'package:flutter/widgets.dart';

/// The one icon set: Lucide line icons, one stroke weight, drawn as a font.
///
/// Named by what they mean in the apps, not by their Lucide names, so a glyph
/// can be swapped in one place. Lucide is ISC licensed; the licence ships in
/// `assets/fonts/Lucide-LICENSE.txt`.
abstract final class GIcons {
  static const String _family = 'Lucide';
  static const String _package = 'g_design';

  /// Lucide `image`.
  static const IconData photos = IconData(
    0xe0f6,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `video`.
  static const IconData video = IconData(
    0xe1a5,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `circle-dashed`.
  static const IconData status = IconData(
    0xe4b0,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `message-circle`.
  static const IconData messages = IconData(
    0xe116,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `file-text`.
  static const IconData docs = IconData(
    0xe0cc,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `audio-lines`.
  static const IconData audio = IconData(
    0xe55a,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `layout-grid`.
  static const IconData previews = IconData(
    0xe0ff,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `search`.
  static const IconData search = IconData(
    0xe151,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `house`.
  static const IconData home = IconData(
    0xe0f5,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `hard-drive`.
  static const IconData storage = IconData(
    0xe0ed,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `smartphone`.
  static const IconData device = IconData(
    0xe163,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `ellipsis`.
  static const IconData more = IconData(
    0xe0b6,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `chevron-left`.
  static const IconData back = IconData(
    0xe06e,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Lucide `chevron-right`.
  static const IconData forward = IconData(
    0xe06f,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Lucide `chevron-down`.
  static const IconData down = IconData(
    0xe06d,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `info`.
  static const IconData info = IconData(
    0xe0f9,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `share`.
  static const IconData share = IconData(
    0xe155,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `trash-2`.
  static const IconData trash = IconData(
    0xe18e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `check`.
  static const IconData check = IconData(
    0xe06c,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `x`.
  static const IconData close = IconData(
    0xe1b2,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `rotate-ccw`.
  static const IconData restore = IconData(
    0xe148,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `plus`.
  static const IconData add = IconData(
    0xe13d,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `folder`.
  static const IconData folder = IconData(
    0xe0d7,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `folder-open`.
  static const IconData folderOpen = IconData(
    0xe247,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `circle-help`.
  static const IconData help = IconData(
    0xe082,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `sun`.
  static const IconData sun = IconData(
    0xe178,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `moon`.
  static const IconData moon = IconData(
    0xe11e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `globe`.
  static const IconData globe = IconData(
    0xe0e8,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `languages`.
  static const IconData languages = IconData(
    0xe0fe,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `key-round`.
  static const IconData key = IconData(
    0xe4a3,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `shield`.
  static const IconData shield = IconData(
    0xe158,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `shield-check`.
  static const IconData shieldCheck = IconData(
    0xe1ff,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `server`.
  static const IconData server = IconData(
    0xe153,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `star`.
  static const IconData star = IconData(
    0xe176,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `settings`.
  static const IconData settings = IconData(
    0xe154,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `lock`.
  static const IconData lock = IconData(
    0xe10b,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `wifi`.
  static const IconData wifi = IconData(
    0xe1ae,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `battery`.
  static const IconData battery = IconData(
    0xe053,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `cpu`.
  static const IconData cpu = IconData(
    0xe0a9,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `memory-stick`.
  static const IconData memory = IconData(
    0xe445,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `thermometer`.
  static const IconData thermometer = IconData(
    0xe186,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `monitor`.
  static const IconData monitor = IconData(
    0xe11d,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `bluetooth`.
  static const IconData bluetooth = IconData(
    0xe05c,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `signal`.
  static const IconData signal = IconData(
    0xe25f,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `camera`.
  static const IconData camera = IconData(
    0xe064,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `radar`.
  static const IconData radar = IconData(
    0xe497,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `vibrate`.
  static const IconData vibrate = IconData(
    0xe223,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `volume-2`.
  static const IconData volume = IconData(
    0xe1ab,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `hand`.
  static const IconData touch = IconData(
    0xe1d7,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `bell`.
  static const IconData bell = IconData(
    0xe059,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `images`.
  static const IconData images = IconData(
    0xe5c4,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `music`.
  static const IconData music = IconData(
    0xe122,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `clock`.
  static const IconData clock = IconData(
    0xe087,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `hourglass`.
  static const IconData hourglass = IconData(
    0xe296,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `sparkles`.
  static const IconData sparkles = IconData(
    0xe412,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `eye`.
  static const IconData eye = IconData(
    0xe0ba,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `eye-off`.
  static const IconData eyeOff = IconData(
    0xe0bb,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `arrow-up-right`.
  static const IconData external = IconData(
    0xe04d,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `refresh-cw`.
  static const IconData refresh = IconData(
    0xe145,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `download`.
  static const IconData download = IconData(
    0xe0b2,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `upload`.
  static const IconData upload = IconData(
    0xe19e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `copy`.
  static const IconData copy = IconData(
    0xe09e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `scan`.
  static const IconData scan = IconData(
    0xe257,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `zap`.
  static const IconData zap = IconData(
    0xe1b4,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `gauge`.
  static const IconData gauge = IconData(
    0xe1bf,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `archive`.
  static const IconData archive = IconData(
    0xe041,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `filter`.
  static const IconData filter = IconData(
    0xe0dc,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `arrow-down-up`.
  static const IconData sort = IconData(
    0xe046,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `list`.
  static const IconData list = IconData(
    0xe106,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `grid-2x2`.
  static const IconData grid = IconData(
    0xe4ff,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// Lucide `undo-2`.
  static const IconData undo = IconData(
    0xe2a1,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Lucide `circle-check`.
  static const IconData checkCircle = IconData(
    0xe226,
    fontFamily: _family,
    fontPackage: _package,
  );
}
