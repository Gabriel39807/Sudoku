import 'dart:convert';

import 'package:flutter_app/features/campaign/application/adventure_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/cosmetics/application/avatar_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> chestContainer({
  Wallet wallet = const Wallet(),
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(wallet.toJson()),
    // A level that is not a milestone and far from the next level up.
    'progression_level': 3,
    ...prefs,
  });
  final container = ProviderContainer();
  await container.read(adventureProvider.notifier).ready;
  await container.read(walletProvider.notifier).ready;
  await container.read(playerLevelProvider.notifier).ready;
  await container.read(avatarInventoryProvider.notifier).ready;
  await container.read(cosmeticInventoryProvider.notifier).ready;
  return container;
}

int stageOf(String chestId) => CampaignStage.fromLevel(chestById(chestId)!.level).datasetStage;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  AdventureNotifier adventure() => container.read(adventureProvider.notifier);
  Wallet wallet() => container.read(walletProvider);

  group('claiming a chest credits everything', () {
    setUp(() async {
      container = await chestContainer();
      addTearDown(container.dispose);
    });

    test('tokens, gems and hints of a mini chest', () async {
      final plan = chestById('s1_mini')!.generateReward(1);
      final before = wallet();
      final result = (await adventure().claimChest('s1_mini'))!;
      expect(wallet().tokens, before.tokens + plan.tokens);
      expect(wallet().gems, before.gems + plan.gems);
      expect(wallet().hintConsumables, before.hintConsumables + plan.hints);
      expect(result.reward.tokens, plan.tokens);
      expect(result.cosmetic, isNull);
    });

    test('advanced notes go to the inventory', () async {
      final plan = chestById('s4_boss_mini')!.generateReward(4);
      final before = wallet().advancedNoteConsumables;
      await adventure().claimChest('s4_boss_mini');
      expect(wallet().advancedNoteConsumables, before + plan.advancedNotes);
      expect(plan.advancedNotes, greaterThan(0));
    });

    test('roulette spins are added to the extra spins', () async {
      final plan = chestById('s4_boss_main')!.generateReward(4);
      expect(plan.spins, greaterThan(0));
      final before = await WheelStorage.getExtraSpins();
      await adventure().claimChest('s4_boss_main');
      expect(await WheelStorage.getExtraSpins(), before + plan.spins);
    });

    test('a chest can only be claimed once', () async {
      await adventure().claimChest('s1_mini');
      final tokens = wallet().tokens;
      final gems = wallet().gems;
      expect(await adventure().claimChest('s1_mini'), isNull);
      expect(wallet().tokens, tokens);
      expect(wallet().gems, gems);
      expect(adventure().isChestClaimed('s1_mini'), isTrue);
    });

    test('an unknown chest gives nothing', () async {
      expect(await adventure().claimChest('does_not_exist'), isNull);
    });

    test('the claim survives a restart', () async {
      await adventure().claimChest('s1_mini');
      final other = ProviderContainer();
      addTearDown(other.dispose);
      await other.read(adventureProvider.notifier).ready;
      expect(other.read(adventureProvider.notifier).isChestClaimed('s1_mini'), isTrue);
    });
  });

  group('inventory caps', () {
    test('hints beyond the cap are not added and the result says so', () async {
      container = await chestContainer(wallet: Wallet(hintConsumables: EconomyConfig.maxHints - 1));
      addTearDown(container.dispose);
      final plan = chestById('s4_boss_mini')!.generateReward(4);
      expect(plan.hints, greaterThan(1));
      final result = (await adventure().claimChest('s4_boss_mini'))!;
      expect(result.hintsAdded, 1);
      expect(result.hintsCutByCap, isTrue);
      expect(wallet().hintConsumables, EconomyConfig.maxHints);
    });
  });

  group('cosmetics', () {
    test('the completion chest always gives a cosmetic of its rarities and unlocks it', () async {
      container = await chestContainer();
      addTearDown(container.dispose);
      final result = (await adventure().claimChest('s4_complete'))!;
      final cosmetic = result.cosmetic!;
      expect(cosmetic.rarity.index, greaterThanOrEqualTo(2)); // epic or better (or the fallback)
      final avatars = container.read(avatarInventoryProvider);
      final backgrounds = container.read(cosmeticInventoryProvider);
      final owned = switch (cosmetic.kind) {
        MilestoneCosmeticKind.avatar => avatars.ownedAvatarIds.contains(cosmetic.id),
        MilestoneCosmeticKind.frame => avatars.ownedFrameIds.contains(cosmetic.id),
        MilestoneCosmeticKind.background => backgrounds.unlockedBackgrounds.contains(cosmetic.id),
      };
      expect(owned, isTrue);
      expect(result.duplicateOf, isNull);
    });

    test('opening the same chest again does not give another cosmetic', () async {
      container = await chestContainer();
      addTearDown(container.dispose);
      await adventure().claimChest('s4_complete');
      final owned = container.read(avatarInventoryProvider).ownedAvatarIds.length +
          container.read(avatarInventoryProvider).ownedFrameIds.length;
      await adventure().claimChest('s4_complete');
      expect(
        container.read(avatarInventoryProvider).ownedAvatarIds.length +
            container.read(avatarInventoryProvider).ownedFrameIds.length,
        owned,
      );
    });

    test('a duplicate pays 35 % of its price in gems', () async {
      container = await chestContainer();
      addTearDown(container.dispose);
      // The player owns every cosmetic.
      final avatars = container.read(avatarInventoryProvider.notifier);
      for (final a in AvatarCatalog.all) {
        await avatars.unlockAvatar(a.id);
      }
      for (final f in AvatarFrameCatalog.all) {
        await avatars.unlockFrame(f.id);
      }
      final backgrounds = container.read(cosmeticInventoryProvider.notifier);
      for (final b in BackgroundCatalog.all) {
        await backgrounds.unlockBackground(b.id);
      }
      final plan = chestById('s4_complete')!.generateReward(4);
      final gemsBefore = wallet().gems;

      final result = (await adventure().claimChest('s4_complete'))!;
      expect(result.cosmetic, isNull);
      expect(result.duplicateOf, isNotNull);
      expect(result.refundGems, greaterThan(0));
      expect(wallet().gems, gemsBefore + plan.gems + result.refundGems);
    });
  });

  group('pity', () {
    test('the counter is saved and counts the roll', () async {
      container = await chestContainer(prefs: {'adventure_chest_pity': 3});
      addTearDown(container.dispose);
      final plan = chestById('s1_world')!.generateReward(1);
      final expected = ChestPity.resolve(plan, 3);
      await adventure().claimChest('s1_world');
      expect(container.read(adventureProvider).chestPity, expected.pity);

      final other = ProviderContainer();
      addTearDown(other.dispose);
      await other.read(adventureProvider.notifier).ready;
      expect(other.read(adventureProvider).chestPity, expected.pity);
    });

    test('after 10 rolls without Epic the next chest gives an Epic', () async {
      container = await chestContainer(prefs: {'adventure_chest_pity': EconomyConfig.chestPityRolls});
      addTearDown(container.dispose);
      final result = (await adventure().claimChest('s1_world'))!;
      expect(result.pityGuaranteed, isTrue);
      expect(result.cosmetic!.rarity.name, 'epic');
      expect(container.read(adventureProvider).chestPity, 0);
    });

    test('a mini chest does not move the counter', () async {
      container = await chestContainer(prefs: {'adventure_chest_pity': 4});
      addTearDown(container.dispose);
      await adventure().claimChest('s1_mini');
      expect(container.read(adventureProvider).chestPity, 4);
    });
  });
}
