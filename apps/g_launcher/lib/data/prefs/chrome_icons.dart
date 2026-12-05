import 'launcher_prefs.dart';

/// The launcher's own buttons and what each one wears.
///
/// A button is the person's choice, not the distro's, so choices live in the
/// global bucket beside `iconOverrides` and follow them across every distro.
/// An absent slot means the distro's own drawing, which is why "Default" is a
/// removal rather than a stored value.
///
/// Pure functions over [LauncherPrefs], like `AppIdentity`, so a caller writes
/// them through `PrefsNotifier.edit` and promotion to the global bucket
/// happens on its own.
abstract final class ChromeIcons {
  /// The dock's or panel's way into every app.
  static const appGrid = 'appGrid';

  /// GNOME's top-left Activities button.
  static const activities = 'activities';

  /// The panel's start menu (Plasma's kickoff, Mint's Menu, Kali's menu).
  static const menu = 'menu';

  /// The panel's way into Quick Settings.
  static const quickSettings = 'quickSettings';

  static const slots = [appGrid, activities, menu, quickSettings];

  static const _glyph = 'glyph:';
  static const _plate = 'plate:';
  static const _image = 'image:';

  /// Encode a glyph choice. [plate] null or `none` stores the glyph bare.
  static String glyph(String id, {String? plate}) =>
      plate == null || plate == ChromePlate.none
          ? '$_glyph$id'
          : '$_glyph$id;$_plate$plate';

  /// Encode a photo choice. [path] is a file this app owns.
  static String image(String path) => '$_image$path';

  /// Set [slot] to [choice], or back to the distro's when [choice] is null.
  static LauncherPrefs set(LauncherPrefs p, String slot, String? choice) {
    final next = {...p.chromeIcons};
    if (choice == null) {
      next.remove(slot);
    } else {
      next[slot] = choice;
    }
    return p.copyWith(chromeIcons: next);
  }

  /// Every button back to the distro's.
  static LauncherPrefs resetAll(LauncherPrefs p) =>
      p.copyWith(chromeIcons: const {});

  /// Decode a stored value. Null for an absent or unreadable one, which the
  /// caller draws as the distro's own, so a value written by a newer build
  /// degrades to the default instead of to a blank button.
  static ChromeIconChoice? parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith(_image)) {
      final path = raw.substring(_image.length);
      return path.isEmpty ? null : ChromeIconChoice(imagePath: path);
    }
    if (!raw.startsWith(_glyph)) return null;
    String? glyph;
    var plate = ChromePlate.none;
    for (final part in raw.split(';')) {
      if (part.startsWith(_glyph)) glyph = part.substring(_glyph.length);
      if (part.startsWith(_plate)) plate = part.substring(_plate.length);
    }
    if (glyph == null || glyph.isEmpty) return null;
    return ChromeIconChoice(glyph: glyph, plate: plate);
  }
}

/// What a button's plate can be. Strings, so a CDN-delivered plate later needs
/// no migration.
abstract final class ChromePlate {
  static const none = 'none';
  static const glass = 'glass';
  static const mono = 'mono';
  static const pastel = 'pastel';

  static const all = [none, glass, mono, pastel];
}

/// One decoded button choice: a glyph on an optional plate, or a photo.
class ChromeIconChoice {
  const ChromeIconChoice({
    this.glyph,
    this.plate = ChromePlate.none,
    this.imagePath,
  });

  final String? glyph;
  final String plate;
  final String? imagePath;

  bool get isImage => imagePath != null;
}
