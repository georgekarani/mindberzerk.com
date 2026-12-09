/// Build-time configuration. Nothing secret lives here - this ships inside the
/// APK and anyone can read it.
///
/// Override at build time:
///   flutter build appbundle --dart-define=CDN_BASE=https://cdn.example.com
class Env {
  static const cdnBase = String.fromEnvironment(
    'CDN_BASE',
    defaultValue: 'https://cdn.mindhunter.app',
  );

  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://api.mindhunter.app',
  );

  /// Public half of the ed25519 pair that signs CDN content.
  /// The private half never leaves your CI secrets.
  static const contentPublicKey = String.fromEnvironment('CONTENT_PUBLIC_KEY');

  static const isProd = bool.fromEnvironment('dart.vm.product');

  /// ALL_DISTROS_BUNDLE_ID: the one-time Play product that unlocks every
  /// paid distro and icon pack, present and future. Never a subscription.
  ///
  /// PLACEHOLDER, kept equal to the id the storefront already sold under. The
  /// admin panel's product list records `bundle_all_distros` as created in
  /// Play Console; if it is not there, create it as a one-time (managed)
  /// product with exactly this id, or change it here AND in
  /// `ProductConfig.ALL_DISTROS_BUNDLE_ID` (Kotlin). Not a dart-define on
  /// purpose: native decides ownership from its own copy, and a build-time
  /// override on one side only would split the two.
  /// `test/data/billing/product_config_test.dart` checks they match.
  static const allDistrosBundleId = 'bundle_all_distros';
}
