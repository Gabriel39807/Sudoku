import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_purchase.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_app/features/economy/presentation/widgets/pack_carousel.dart';
import 'package:flutter_app/ui/currency/currency_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ShopPack _pack(String id) => ShopCatalog.packs.firstWhere((p) => p.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the approved packs, contents and prices', () {
    expect(
      [for (final p in ShopCatalog.packs) [p.id, p.currency, p.price, p.contents]],
      [
        ['pack_starter', CurrencyType.tokens, 48,
            {ConsumableType.hint: 5, ConsumableType.advancedNote: 10}],
        ['pack_rescue', CurrencyType.gems, 58,
            {ConsumableType.errorShield: 2, ConsumableType.timeFreeze: 2, ConsumableType.revive: 1}],
        ['pack_expert', CurrencyType.tokens, 99,
            {ConsumableType.hint: 15, ConsumableType.advancedNote: 10}],
      ],
    );
  });

  test('every pack only holds things that work, fits the inventory and saves money', () {
    for (final pack in ShopCatalog.packs) {
      for (final MapEntry(key: type, value: amount) in pack.contents.entries) {
        expect(type.isForSale, isTrue, reason: '${pack.id}: $type');
        expect(amount, lessThanOrEqualTo(type.cap), reason: '${pack.id}: $type');
      }
      expect(pack.price, lessThan(pack.separatePrice), reason: pack.id);
      expect(pack.price, greaterThan(pack.separatePrice * 0.8), reason: '${pack.id} gives too much');
    }
    expect([for (final p in ShopCatalog.packs) p.separatePrice], [56, 69, 114]);
  });

  test('buying a pack charges once and delivers everything', () {
    final pack = _pack('pack_rescue');
    const wallet = Wallet(gems: 100, tokens: 7);
    expect(ConsumablePurchase.checkPack(wallet, pack), PurchaseOutcome.success);

    final after = ConsumablePurchase.applyPack(wallet, pack);
    expect(after.gems, 42);
    expect(after.tokens, 7);
    expect(after.errorShieldConsumables, 2);
    expect(after.timeFreezeConsumables, 2);
    expect(after.reviveConsumables, 1);
  });

  test('a pack that does not fit completely or cannot be paid is refused', () {
    final pack = _pack('pack_starter');
    expect(ConsumablePurchase.checkPack(const Wallet(tokens: 47), pack),
        PurchaseOutcome.insufficientFunds);
    expect(
        ConsumablePurchase.checkPack(const Wallet(tokens: 500, advancedNoteConsumables: 6), pack),
        PurchaseOutcome.inventoryFull);
  });

  test('the wallet saves a bought pack', () async {
    SharedPreferences.setMockInitialValues({
      'economy_wallet': jsonEncode(const Wallet(tokens: 50).toJson()),
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(walletProvider.notifier);

    expect(await notifier.buyPack(_pack('pack_starter')), PurchaseOutcome.success);
    await notifier.reload();
    final wallet = container.read(walletProvider);
    expect((wallet.tokens, wallet.hintConsumables, wallet.advancedNoteConsumables), (2, 5, 10));
  });

  testWidgets('the shop opens with a carousel of packs that can be bought', (tester) async {
    SharedPreferences.setMockInitialValues({
      'economy_wallet': jsonEncode(const Wallet(tokens: 60).toJson()),
    });
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ShopScreen()),
    ));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PackCarousel), findsOneWidget);
    expect(find.text('Pack Arranque'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('buy-pack_starter')));
    await tester.pump(const Duration(seconds: 1));

    expect(container.read(walletProvider).tokens, 12);
    expect(container.read(walletProvider).hintConsumables, 5);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });
}
