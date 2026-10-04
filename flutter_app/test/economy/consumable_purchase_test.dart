import 'package:flutter_app/features/economy/domain/consumable_purchase.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

ShopConsumable offer(String id) =>
    ShopCatalog.allConsumables.firstWhere((c) => c.id == id);

void main() {
  group('Purchase with tokens', () {
    test('charges tokens and adds the units, gems untouched', () {
      const wallet = Wallet(tokens: 100, gems: 50);
      final item = offer('hint_1');
      expect(ConsumablePurchase.check(wallet, item), PurchaseOutcome.success);
      final after = ConsumablePurchase.apply(wallet, item);
      expect(after.tokens, 92);
      expect(after.gems, 50);
      expect(after.hintConsumables, 1);
    });

    test('a pack charges the pack price and adds every unit', () {
      const wallet = Wallet(tokens: 100);
      final after = ConsumablePurchase.apply(wallet, offer('hint_5'));
      expect(after.tokens, 68);
      expect(after.hintConsumables, 5);
    });

    test('works with exactly the needed balance', () {
      const wallet = Wallet(tokens: 6);
      final item = offer('error_check');
      expect(ConsumablePurchase.check(wallet, item), PurchaseOutcome.success);
      final after = ConsumablePurchase.apply(wallet, item);
      expect(after.tokens, 0);
      expect(after.errorCheckConsumables, 1);
    });

    test('streak shield and eagle eye are bought with tokens', () {
      const wallet = Wallet(tokens: 70);
      expect(ConsumablePurchase.apply(wallet, offer('streak_shield')).streakShields, 1);
      expect(ConsumablePurchase.apply(wallet, offer('eagle_eye')).eagleEyeConsumables, 1);
    });

    test('refuses when tokens are not enough, even with plenty of gems', () {
      const wallet = Wallet(tokens: 7, gems: 5000);
      expect(ConsumablePurchase.check(wallet, offer('hint_1')),
          PurchaseOutcome.insufficientFunds);
    });
  });

  group('Purchase with gems', () {
    test('charges gems and adds the units, tokens untouched', () {
      const wallet = Wallet(gems: 50, tokens: 9);
      final item = offer('revive');
      expect(ConsumablePurchase.check(wallet, item), PurchaseOutcome.success);
      final after = ConsumablePurchase.apply(wallet, item);
      expect(after.gems, 25);
      expect(after.tokens, 9);
      expect(after.reviveConsumables, 1);
    });

    test('error shield costs 12 and time freeze costs 10', () {
      const wallet = Wallet(gems: 100);
      final shield = ConsumablePurchase.apply(wallet, offer('error_shield'));
      expect(shield.gems, 88);
      expect(shield.errorShieldConsumables, 1);
      final freeze = ConsumablePurchase.apply(wallet, offer('time_freeze'));
      expect(freeze.gems, 90);
      expect(freeze.timeFreezeConsumables, 1);
    });

    test('refuses when gems are not enough, even with plenty of tokens', () {
      const wallet = Wallet(gems: 24, tokens: 5000);
      expect(ConsumablePurchase.check(wallet, offer('revive')),
          PurchaseOutcome.insufficientFunds);
    });
  });

  group('Inventory cap', () {
    test('refuses a purchase when the type is already at its cap', () {
      for (final type in ConsumableType.values) {
        final item = ShopCatalog.offersFor(type).first;
        var wallet = const Wallet(gems: 99999, tokens: 99999);
        wallet = wallet.withConsumable(type, type.cap);
        expect(ConsumablePurchase.check(wallet, item), PurchaseOutcome.inventoryFull,
            reason: type.name);
      }
    });

    test('refuses a pack that would overflow, but allows a single unit', () {
      final wallet = const Wallet(tokens: 500).withConsumable(ConsumableType.hint, 28);
      expect(ConsumablePurchase.check(wallet, offer('hint_5')), PurchaseOutcome.inventoryFull);
      expect(ConsumablePurchase.check(wallet, offer('hint_15')), PurchaseOutcome.inventoryFull);
      expect(ConsumablePurchase.check(wallet, offer('hint_1')), PurchaseOutcome.success);
    });

    test('a pack that fills the inventory exactly is allowed', () {
      final wallet = const Wallet(tokens: 500).withConsumable(ConsumableType.hint, 25);
      expect(ConsumablePurchase.check(wallet, offer('hint_5')), PurchaseOutcome.success);
      final after = ConsumablePurchase.apply(wallet, offer('hint_5'));
      expect(after.hintConsumables, Wallet.maxHints);
    });

    test('the cap check comes before the balance check', () {
      final wallet = const Wallet(tokens: 0).withConsumable(ConsumableType.hint, 30);
      expect(ConsumablePurchase.check(wallet, offer('hint_1')), PurchaseOutcome.inventoryFull);
    });

    test('space reports the free slots of a type', () {
      final wallet = const Wallet().withConsumable(ConsumableType.revive, 1);
      expect(ConsumablePurchase.space(wallet, ConsumableType.revive), 2);
      expect(ConsumablePurchase.space(wallet, ConsumableType.hint), 30);
    });

    test('space never goes below zero for a legacy over-cap wallet', () {
      // A wallet saved when the cap was different could hold more than the cap.
      final wallet = const Wallet().withConsumable(ConsumableType.streakShield, 9);
      expect(ConsumablePurchase.space(wallet, ConsumableType.streakShield), 0);
    });
  });
}
