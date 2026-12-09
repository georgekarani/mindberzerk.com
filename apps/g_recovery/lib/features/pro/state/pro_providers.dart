import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/logging.dart';
import '../../../core/prefs/prefs_keys.dart';
import '../../../core/prefs/prefs_store.dart';
import '../pro_config.dart';

/// WHETHER THIS ACCOUNT HAS PRO, ACCORDING TO PLAY.
///
/// Brought back from the 2.x controller retired in 3.0.0, with the product id
/// moved to [ProConfig] and two gaps closed:
///
///   1. A REFUND NOW REVOKES. The old controller only ever wrote `true`, so the
///      cached flag outlived a refund forever. The launch restore now clears
///      it when Play answers and the product is not among the purchases.
///   2. The store is injectable ([inAppPurchaseProvider]) so the rules here
///      are tested without Play.
///
/// ─── PLAY IS THE TRUTH, PREFERENCES ARE A CACHE OF IT ───────────────────────
///
/// The stored flag lets the first frame know the answer without a network
/// round trip. Play is asked every time this controller starts and whatever it
/// says overwrites the cache, in both directions.
///
/// ─── NOTHING IS GATED YET ───────────────────────────────────────────────────
///
/// No screen watches this provider, so billing is never connected and nothing
/// changes for current users. Which features Pro covers is George's decision
/// (STORE.md promised every recovery feature stays free), and the paywall is a
/// mockup waiting for approval: claude/mockups/g-recovery-pro.html.
class ProState {
  const ProState({
    required this.unlocked,
    required this.storeAvailable,
    this.price,
    this.busy = false,
    this.problem,
  });

  final bool unlocked;

  /// False on a device with no Play, and while the check is still running.
  final bool storeAvailable;

  /// From Play, in the user's own currency, or null until it answers. Never a
  /// literal in the UI.
  final String? price;

  final bool busy;

  /// Set when a purchase failed for a reason worth showing. Null when the user
  /// simply cancelled, which is not an error.
  final String? problem;

  ProState copyWith({
    bool? unlocked,
    bool? storeAvailable,
    String? price,
    bool? busy,
    String? problem,
    bool clearProblem = false,
  }) => ProState(
    unlocked: unlocked ?? this.unlocked,
    storeAvailable: storeAvailable ?? this.storeAvailable,
    price: price ?? this.price,
    busy: busy ?? this.busy,
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}

/// The store. Overridden in tests.
final Provider<InAppPurchase> inAppPurchaseProvider = Provider<InAppPurchase>(
  (Ref ref) => InAppPurchase.instance,
);

class ProController extends Notifier<ProState> {
  static const String sku = ProConfig.proUnlockId;

  StreamSubscription<List<PurchaseDetails>>? _purchases;

  /// True only while the launch restore is in flight. A batch Play delivers
  /// in that window is the full list of what the account owns, so the
  /// product's absence from it is a refund or a revoke, not silence.
  bool _restoring = false;

  @override
  ProState build() {
    final PrefsStore prefs = ref.watch(prefsStoreProvider);

    ref.onDispose(() {
      _purchases?.cancel();
      _purchases = null;
    });

    // Started, not awaited: build returns the cached answer for the first
    // frame and Play arrives a moment later.
    unawaited(_connect());

    return ProState(
      unlocked: prefs.readBool(GPrefsKeys.proUnlocked),
      storeAvailable: false,
    );
  }

  InAppPurchase get _store => ref.read(inAppPurchaseProvider);

  Future<void> _connect() async {
    final InAppPurchase store = _store;

    final bool available;
    try {
      available = await store.isAvailable();
    } catch (cause) {
      // No billing client yet, or no Play at all. Anything already unlocked
      // stays unlocked; nothing here may crash the app.
      GLog.w('billing unavailable', scope: 'pro', cause: cause);
      return;
    }
    if (!ref.mounted) return;
    if (!available) {
      state = state.copyWith(storeAvailable: false);
      return;
    }

    // Listened to BEFORE anything is bought or restored: purchases completed
    // on another device, restored ones and interrupted ones all arrive here.
    _purchases ??= store.purchaseStream.listen(
      _apply,
      onError: (Object error) {
        GLog.w('purchase stream failed', scope: 'pro', cause: error);
      },
    );

    state = state.copyWith(storeAvailable: true);

    try {
      final ProductDetailsResponse products = await store.queryProductDetails(
        <String>{sku},
      );
      final ProductDetails? product = products.productDetails
          .where((ProductDetails p) => p.id == sku)
          .firstOrNull;
      if (product == null) {
        // Almost always the product not yet created in Console, an unsigned
        // build, or an account that is not a tester on the track.
        GLog.w('product $sku not returned by the store', scope: 'pro');
      }
      if (!ref.mounted) return;
      state = state.copyWith(price: product?.price);
    } catch (cause) {
      GLog.w('product query failed', scope: 'pro', cause: cause);
    }

    // Asked on every start, not only when someone taps Restore. It is how a
    // reinstall, a new device and a refund all reach this app.
    _restoring = true;
    try {
      await store.restorePurchases();
      // Play delivers the restored batch on the stream; let it land before
      // the window closes.
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } catch (cause) {
      // Offline or Play erroring: no answer, so nothing is revoked.
      GLog.w('restore failed', scope: 'pro', cause: cause);
    } finally {
      _restoring = false;
    }
  }

  /// Handles everything Play sends, whatever prompted it.
  Future<void> _apply(List<PurchaseDetails> purchases) async {
    final bool fullList = _restoring;
    var mentioned = false;

    for (final PurchaseDetails purchase in purchases) {
      if (purchase.productID != sku) continue;
      mentioned = true;

      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(busy: true, clearProblem: true);

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _grant(true);
          state = state.copyWith(busy: false, clearProblem: true);

        case PurchaseStatus.canceled:
          // Somebody changed their mind. Not an error, so no message.
          state = state.copyWith(busy: false, clearProblem: true);

        case PurchaseStatus.error:
          state = state.copyWith(
            busy: false,
            problem:
                purchase.error?.message ??
                'The purchase could not be completed.',
          );
      }

      // COMPLETED, OR PLAY REFUNDS IT AFTER THREE DAYS. The single most
      // important line here; its absence is invisible until an unlock vanishes.
      if (purchase.pendingCompletePurchase) {
        await _store.completePurchase(purchase);
      }
    }

    // The launch restore answered and the product was not in it: refunded,
    // revoked, or never bought. The cached flag must follow Play.
    if (fullList && !mentioned && state.unlocked) {
      await _grant(false);
    }
  }

  Future<void> _grant(bool unlocked) async {
    await ref
        .read(prefsStoreProvider)
        .writeBool(GPrefsKeys.proUnlocked, value: unlocked);
    if (!ref.mounted) return;
    state = state.copyWith(unlocked: unlocked);
  }

  /// Opens Play's purchase sheet. The answer arrives through the stream.
  Future<void> buy() async {
    if (state.busy || state.unlocked) return;

    final InAppPurchase store = _store;
    state = state.copyWith(busy: true, clearProblem: true);

    ProductDetails? product;
    try {
      final ProductDetailsResponse products = await store.queryProductDetails(
        <String>{sku},
      );
      product = products.productDetails
          .where((ProductDetails p) => p.id == sku)
          .firstOrNull;
    } catch (cause) {
      GLog.w('product query failed', scope: 'pro', cause: cause);
    }

    if (product == null) {
      state = state.copyWith(
        busy: false,
        problem: 'This purchase is not available on this device right now.',
      );
      return;
    }

    // NON-CONSUMABLE. A one-time unlock is bought once and owned forever;
    // a consumable would let Play sell it again.
    await store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
  }

  /// Asks Play again, for someone who paid on another device or reinstalled.
  ///
  /// Grants only. It never revokes, because a manual restore can overlap a
  /// purchase in flight and its batch is not guaranteed to be the full list.
  Future<void> restore() async {
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      await _store.restorePurchases();
    } catch (cause) {
      GLog.w('restore failed', scope: 'pro', cause: cause);
    }
    if (!ref.mounted) return;
    state = state.copyWith(busy: false);
  }
}

final NotifierProvider<ProController, ProState> proProvider =
    NotifierProvider<ProController, ProState>(ProController.new);

/// The single question every gated surface asks.
final Provider<bool> proUnlockedProvider = Provider<bool>(
  (Ref ref) => ref.watch(proProvider).unlocked,
);
