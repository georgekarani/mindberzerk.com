import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:g_recovery/core/prefs/prefs_keys.dart';
import 'package:g_recovery/core/prefs/prefs_store.dart';
import 'package:g_recovery/features/pro/pro_config.dart';
import 'package:g_recovery/features/pro/state/pro_providers.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Play, faked. Only what the controller calls.
class _FakeStore implements InAppPurchase {
  _FakeStore({this.owned = const <String>[]});

  final List<String> owned;
  final StreamController<List<PurchaseDetails>> _stream =
      StreamController<List<PurchaseDetails>>.broadcast();
  final List<PurchaseDetails> completed = <PurchaseDetails>[];
  PurchaseParam? bought;

  void emit(List<PurchaseDetails> batch) => _stream.add(batch);

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _stream.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: <ProductDetails>[
          ProductDetails(
            id: ProConfig.proUnlockId,
            title: 'G Recovery Pro',
            description: '',
            price: 'KES 300',
            rawPrice: 300,
            currencyCode: 'KES',
          ),
        ],
        notFoundIDs: const <String>[],
      );

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    emit(<PurchaseDetails>[for (final String id in owned) _purchase(id, PurchaseStatus.restored)]);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought = purchaseParam;
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed.add(purchase);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseDetails _purchase(String id, PurchaseStatus status) => PurchaseDetails(
  productID: id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: '',
    source: 'test',
  ),
  transactionDate: '0',
  status: status,
)..pendingCompletePurchase = true;

Future<(ProviderContainer, PrefsStore)> _container(
  _FakeStore store, {
  bool cached = false,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    GPrefsKeys.proUnlocked: cached,
  });
  final PrefsStore prefs = PrefsStore(await SharedPreferences.getInstance());
  final ProviderContainer c = ProviderContainer(
    overrides: [
      prefsStoreProvider.overrideWithValue(prefs),
      inAppPurchaseProvider.overrideWithValue(store),
    ],
  );
  addTearDown(c.dispose);
  return (c, prefs);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 700));

void main() {
  test('the product id is a one-time product id Play accepts', () {
    expect(RegExp(r'^[a-z0-9][a-z0-9_.]{0,39}$').hasMatch(ProConfig.proUnlockId), isTrue);
  });

  test('a restored purchase unlocks Pro, is acknowledged, and is cached', () async {
    final _FakeStore store = _FakeStore(owned: <String>[ProConfig.proUnlockId]);
    final (ProviderContainer c, PrefsStore prefs) = await _container(store);
    c.read(proProvider);
    await _settle();

    expect(c.read(proUnlockedProvider), isTrue);
    expect(c.read(proProvider).price, 'KES 300');
    expect(store.completed.single.productID, ProConfig.proUnlockId);
    expect(prefs.readBool(GPrefsKeys.proUnlocked), isTrue);
  });

  test('a refund revokes the cached unlock at the next start', () async {
    final _FakeStore store = _FakeStore();
    final (ProviderContainer c, PrefsStore prefs) = await _container(store, cached: true);
    expect(c.read(proProvider).unlocked, isTrue, reason: 'cache paints first');
    await _settle();

    expect(c.read(proUnlockedProvider), isFalse);
    expect(prefs.readBool(GPrefsKeys.proUnlocked), isFalse);
  });

  test('a purchase arriving later unlocks, and other products are ignored', () async {
    final _FakeStore store = _FakeStore();
    final (ProviderContainer c, _) = await _container(store);
    c.read(proProvider);
    await _settle();
    expect(c.read(proUnlockedProvider), isFalse);

    store.emit(<PurchaseDetails>[_purchase('something_else', PurchaseStatus.purchased)]);
    await _settle();
    expect(c.read(proUnlockedProvider), isFalse);

    store.emit(<PurchaseDetails>[_purchase(ProConfig.proUnlockId, PurchaseStatus.purchased)]);
    await _settle();
    expect(c.read(proUnlockedProvider), isTrue);
  });

  test('buy opens a non-consumable purchase for the configured product', () async {
    final _FakeStore store = _FakeStore();
    final (ProviderContainer c, _) = await _container(store);
    c.read(proProvider);
    await _settle();

    await c.read(proProvider.notifier).buy();
    expect(store.bought?.productDetails.id, ProConfig.proUnlockId);
  });

  test('a manual restore never revokes', () async {
    final _FakeStore store = _FakeStore(owned: <String>[ProConfig.proUnlockId]);
    final (ProviderContainer c, _) = await _container(store);
    c.read(proProvider);
    await _settle();
    expect(c.read(proUnlockedProvider), isTrue);

    store.emit(const <PurchaseDetails>[]);
    await c.read(proProvider.notifier).restore();
    await _settle();
    expect(c.read(proUnlockedProvider), isTrue);
  });
}
