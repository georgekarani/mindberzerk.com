/// Play product IDs for G Recovery.
///
/// PRO_UNLOCK_ID is a PLACEHOLDER. `pro_unlock` is the id the retired 2.x Pro
/// used (see git history of STORE.md). Before release, check Play Console:
/// if `pro_unlock` exists and is active, keep it; if it was ever DELETED it
/// can never be reused, so pick a new id and change it here. Create it as a
/// ONE-TIME (managed, non-consumable) product. Never a subscription.
class ProConfig {
  const ProConfig._();

  /// PRO_UNLOCK_ID.
  static const String proUnlockId = 'pro_unlock';
}
