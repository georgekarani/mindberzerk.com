package com.mindhunter.g_launcher.billing

/**
 * Play product IDs the app knows without the signed index.
 *
 * ─── ALL_DISTROS_BUNDLE_ID ──────────────────────────────────────────────────
 *
 * The one-time "All distros" bundle. Owning it counts as owning every paid
 * pack, present and future (see `CdnIndex.isUnlocked`, rule 4). That holds
 * whether or not the signed index carries an entitlement for it, so a missing
 * or stale index can never take the bundle away from someone who bought it.
 *
 * PLACEHOLDER. The value is the id the storefront already used
 * (`bundle_all_distros`), which the admin panel's product list records as
 * created in Play Console on 1 August 2026. If the console says otherwise,
 * create a ONE-TIME (managed) product with exactly this id, or change it here
 * AND in `lib/core/env.dart` (`Env.allDistrosBundleId`). The two must match;
 * `test/data/billing/product_config_test.dart` reads this file to check.
 *
 * Never a subscription.
 */
object ProductConfig {
    const val ALL_DISTROS_BUNDLE_ID: String = "bundle_all_distros"
}
