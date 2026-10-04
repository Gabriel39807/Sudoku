import 'dart:convert';

import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/data/wallet_storage.dart';
import 'package:flutter_app/features/economy/domain/consumable_purchase.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ShopConsumable offer(String id) =>
    ShopCatalog.allConsumables.firstWhere((c) => c.id == id);

/// Builds a container whose wallet starts as [initial] (saved before reading).
Future<(ProviderContainer, WalletNotifier)> start([Wallet initial = const Wallet()]) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(initial.toJson()),
  });
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final notifier = container.read(walletProvider.notifier);
  await notifier.ready;
  return (container, notifier);
}

void main() {
  group('buyConsumable', () {
    test('pays with tokens, grants the units and persists', () async {
      final (container, notifier) = await start(const Wallet(tokens: 40, gems: 7));
      final outcome = await notifier.buyConsumable(offer('hint_5'));
      expect(outcome, PurchaseOutcome.success);
      final w = container.read(walletProvider);
      expect(w.tokens, 8);
      expect(w.gems, 7);
      expect(w.hintConsumables, 5);
      final saved = await WalletStorage.load();
      expect(saved.tokens, 8);
      expect(saved.hintConsumables, 5);
    });

    test('pays with gems, grants the units and persists', () async {
      final (container, notifier) = await start(const Wallet(gems: 30, tokens: 3));
      final outcome = await notifier.buyConsumable(offer('revive'));
      expect(outcome, PurchaseOutcome.success);
      final w = container.read(walletProvider);
      expect(w.gems, 5);
      expect(w.tokens, 3);
      expect(w.reviveConsumables, 1);
      final saved = await WalletStorage.load();
      expect(saved.gems, 5);
      expect(saved.reviveConsumables, 1);
    });

    test('insufficient balance changes nothing', () async {
      final (container, notifier) = await start(const Wallet(tokens: 7, gems: 20));
      expect(await notifier.buyConsumable(offer('hint_1')), PurchaseOutcome.insufficientFunds);
      expect(await notifier.buyConsumable(offer('revive')), PurchaseOutcome.insufficientFunds);
      final w = container.read(walletProvider);
      expect(w.tokens, 7);
      expect(w.gems, 20);
      expect(w.hintConsumables, 0);
      expect(w.reviveConsumables, 0);
      final saved = await WalletStorage.load();
      expect(saved.tokens, 7);
      expect(saved.gems, 20);
    });

    test('cap reached refuses and does not charge', () async {
      final (container, notifier) = await start(
        const Wallet(gems: 500).withConsumable(ConsumableType.revive, 3),
      );
      expect(await notifier.buyConsumable(offer('revive')), PurchaseOutcome.inventoryFull);
      final w = container.read(walletProvider);
      expect(w.gems, 500);
      expect(w.reviveConsumables, 3);
    });

    test('a pack that would overflow is refused without charging', () async {
      final (container, notifier) = await start(
        const Wallet(tokens: 500).withConsumable(ConsumableType.hint, 28),
      );
      expect(await notifier.buyConsumable(offer('hint_5')), PurchaseOutcome.inventoryFull);
      expect(container.read(walletProvider).tokens, 500);
      expect(container.read(walletProvider).hintConsumables, 28);
    });

    test('two quick purchases are both applied', () async {
      final (container, notifier) = await start(const Wallet(tokens: 100));
      await Future.wait([
        notifier.buyConsumable(offer('eagle_eye')),
        notifier.buyConsumable(offer('eagle_eye')),
      ]);
      expect(container.read(walletProvider).eagleEyeConsumables, 2);
      expect(container.read(walletProvider).tokens, 92);
    });
  });

  group('addConsumable / consumeConsumable', () {
    test('every type can be added and consumed', () async {
      final (container, notifier) = await start();
      for (final type in ConsumableType.values) {
        expect(await notifier.addConsumable(type, 1), 1, reason: type.name);
        expect(container.read(walletProvider).countOf(type), 1, reason: type.name);
        expect(await notifier.consumeConsumable(type), isTrue, reason: type.name);
        expect(container.read(walletProvider).countOf(type), 0, reason: type.name);
      }
    });

    test('adding above the cap is clamped and reports what was added', () async {
      final (container, notifier) = await start(
        const Wallet().withConsumable(ConsumableType.errorShield, 4),
      );
      expect(await notifier.addConsumable(ConsumableType.errorShield, 3), 1);
      expect(container.read(walletProvider).errorShieldConsumables, 5);
      expect(await notifier.addConsumable(ConsumableType.errorShield, 2), 0);
      expect(container.read(walletProvider).errorShieldConsumables, 5);
    });

    test('adding zero or a negative amount does nothing', () async {
      final (container, notifier) = await start();
      expect(await notifier.addConsumable(ConsumableType.hint, 0), 0);
      expect(await notifier.addConsumable(ConsumableType.hint, -4), 0);
      expect(container.read(walletProvider).hintConsumables, 0);
    });

    test('consuming with none left fails and keeps zero', () async {
      final (container, notifier) = await start();
      expect(await notifier.consumeConsumable(ConsumableType.timeFreeze), isFalse);
      expect(container.read(walletProvider).timeFreezeConsumables, 0);
    });

    test('changes are persisted', () async {
      final (_, notifier) = await start();
      await notifier.addConsumable(ConsumableType.errorCheck, 4);
      await notifier.consumeConsumable(ConsumableType.errorCheck);
      expect((await WalletStorage.load()).errorCheckConsumables, 3);
    });

    test('legacy named methods still work with the new caps', () async {
      final (container, notifier) = await start();
      await notifier.addHints(100);
      expect(container.read(walletProvider).hintConsumables, Wallet.maxHints);
      await notifier.addAdvancedNotes(100);
      expect(container.read(walletProvider).advancedNoteConsumables, Wallet.maxAdvancedNotes);
      await notifier.addStreakShield(100);
      expect(container.read(walletProvider).streakShields, Wallet.maxStreakShields);
      expect(await notifier.consumeHint(), isTrue);
      expect(await notifier.consumeAdvancedNote(), isTrue);
      expect(await notifier.consumeStreakShield(), isTrue);
      expect(container.read(walletProvider).hintConsumables, Wallet.maxHints - 1);
    });
  });

  group('loading old saved data', () {
    test('a wallet saved by the previous version loads through the provider', () async {
      SharedPreferences.setMockInitialValues({
        'economy_wallet': jsonEncode({
          'souls': 250,
          'tokens': 12,
          'hintConsumables': 6,
          'advancedNoteConsumables': 2,
          'streakShields': 1,
          'ownedPremiumCosmetics': ['frame_neon'],
        }),
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(walletProvider.notifier).ready;
      final w = container.read(walletProvider);
      expect(w.gems, 250);
      expect(w.tokens, 12);
      expect(w.hintConsumables, 6);
      expect(w.reviveConsumables, 0);
      expect(w.ownedPremiumCosmetics, ['frame_neon']);
    });

    test('with nothing saved the wallet is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(walletProvider.notifier).ready;
      final w = container.read(walletProvider);
      expect(w.gems, 0);
      expect(w.tokens, 0);
    });
  });
}
