import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:g_launcher/core/env.dart';
import 'package:g_launcher/data/billing/bundle_offer.dart';

/// ALL_DISTROS_BUNDLE_ID lives twice, once per language, because native
/// decides ownership and Dart decides what to ask Play about. If the two ever
/// differ, the storefront sells one product while native unlocks on another,
/// and a buyer pays for nothing. This keeps them equal.
void main() {
  test('the all-distros bundle id is the same in Dart and Kotlin', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/mindhunter/g_launcher/billing/ProductConfig.kt',
    ).readAsStringSync();
    final match =
        RegExp(r'ALL_DISTROS_BUNDLE_ID:\s*String\s*=\s*"([^"]+)"').firstMatch(kotlin);
    expect(match, isNotNull, reason: 'ProductConfig.ALL_DISTROS_BUNDLE_ID not found');
    expect(match!.group(1), Env.allDistrosBundleId);
  });

  test('the storefront sells the configured bundle', () {
    expect(kAllDistrosSku, Env.allDistrosBundleId);
  });

  test('the bundle id is a valid Play product id', () {
    // Play's rule, as CdnIndex.isSafeSku enforces it natively.
    expect(RegExp(r'^[a-z0-9][a-z0-9_]{0,63}$').hasMatch(Env.allDistrosBundleId), isTrue);
  });
}
