import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/economy/presentation/shop_messages.dart';
import 'package:flutter_test/flutter_test.dart';

ShopConsumable offer(String id) =>
    ShopCatalog.allConsumables.firstWhere((c) => c.id == id);

void main() {
  group('ShopMessages', () {
    test('purchase confirmation names the units and the new stock', () {
      expect(ShopMessages.purchased(offer('hint_5'), 7), '+5 Pistas · tienes 7/30');
      expect(ShopMessages.purchased(offer('hint_1'), 1), '+1 Pista · tienes 1/30');
      expect(ShopMessages.purchased(offer('revive'), 2), '+1 Revivir · tienes 2/3');
    });

    test('insufficient funds says how many tokens are missing', () {
      const wallet = Wallet(tokens: 3);
      expect(ShopMessages.insufficientFunds(offer('hint_1'), wallet),
          'Te faltan 5 FICHAS para comprar Pista');
    });

    test('insufficient funds says how many gems are missing', () {
      const wallet = Wallet(gems: 20, tokens: 9999);
      expect(ShopMessages.insufficientFunds(offer('revive'), wallet),
          'Te faltan 5 GEMAS para comprar Revivir');
    });

    test('full inventory message when already at the cap', () {
      final wallet = const Wallet().withConsumable(ConsumableType.hint, 30);
      expect(ShopMessages.inventoryFull(offer('hint_1'), wallet),
          'Ya tienes el máximo de Pistas (30/30)');
    });

    test('no-room message when a pack would overflow the cap', () {
      final wallet = const Wallet().withConsumable(ConsumableType.hint, 28);
      expect(ShopMessages.inventoryFull(offer('hint_5'), wallet),
          'No hay espacio para 5 Pistas: tienes 28/30');
    });
  });
}
