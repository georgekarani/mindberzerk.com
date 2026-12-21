/// Fonts tried, in order, for any glyph the active distro font lacks.
///
/// Every distro font (Ubuntu, Cantarell, Noto Sans and the rest) is Latin
/// first, and none carries Arabic script. Without this list, Persian, Arabic
/// and Urdu text fell through to the phone's own system font, so a Persian
/// screen mixed two unrelated typefaces: the distro's for Latin, Samsung's or
/// Xiaomi's for everything else. Vazirmatn is bundled (not fetched) because
/// the users who need it most may not reach the Google Fonts CDN.
///
/// Fallback only fills missing glyphs, so Latin text keeps the distro font.
const List<String> kScriptFallback = <String>['Vazirmatn'];
