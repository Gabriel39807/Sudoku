import 'dart:convert';

import 'package:flutter_app/features/cosmetics/application/avatar_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/progression/domain/progression_curve.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the player at [level] with [prefs] on top of the saved data.
Future<ProviderContainer> start({
  int level = 1,
  Wallet wallet = const Wallet(),
  Map<String, Object> prefs = const {},
  bool claimed = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'progression_level': level,
    'progression_xp': 0,
    'progression_total_xp': 0,
    'economy_wallet': jsonEncode(wallet.toJson()),
    // Players that were already past a milestone before this feature existed
    // have no claimed list: [claimed] pretends they have already received it.
    if (claimed) 'progression_claimed_milestones': <String>[for (final r in LevelRewardRegistry.all) '${r.level}'],
    ...prefs,
  });
  final container = ProviderContainer();
  addTearDown(container.dispose);
  // The inventories are loaded at app start, long before a level is gained.
  await container.read(cosmeticInventoryProvider.notifier).ready;
  await container.read(avatarInventoryProvider.notifier).ready;
  await container.read(playerLevelProvider.notifier).ready;
  await container.read(walletProvider.notifier).ready;
  return container;
}

/// XP that takes a player from [from] exactly to [to].
int xpBetween(int from, int to) {
  var total = 0;
  for (var l = from; l < to; l++) {
    total += ProgressionCurve.xpForLevel(l);
  }
  return total;
}

Future<void> pause() => pumpEventQueue(times: 50);

void main() {
  group('currency per level (spec 5.1)', () {
    test('level 2 pays 10 gems and 10 tokens', () async {
      final c = await start(claimed: true);
      final gained = await c.read(playerLevelProvider.notifier).addXp(xpBetween(1, 2));
      expect(gained, 1);
      final w = c.read(walletProvider);
      expect(w.gems, 10);
      expect(w.tokens, 10);
    });

    test('level 25 pays 15 gems and 10 tokens', () async {
      final c = await start(level: 24, claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(24, 25));
      final w = c.read(walletProvider);
      expect(w.gems, 15);
      expect(w.tokens, 10);
    });

    test('level 50 pays 20 gems and 15 tokens', () async {
      final c = await start(level: 49, claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(49, 50));
      final w = c.read(walletProvider);
      expect(w.gems, 20);
      expect(w.tokens, 15);
    });

    test('a jump of several levels pays every level', () async {
      final c = await start(level: 23, claimed: true);
      // Levels 24, 25, 26: 10 + 15 + 15 gems; 3 x 10 tokens.
      final gained = await c.read(playerLevelProvider.notifier).addXp(xpBetween(23, 26));
      expect(gained, 3);
      final w = c.read(walletProvider);
      expect(w.gems, 40);
      expect(w.tokens, 30);
      final grants = c.read(playerLevelProvider.notifier).lastGrants;
      expect(grants.map((g) => g.level), [24, 25, 26]);
      expect(grants.map((g) => g.gems), [10, 15, 15]);
    });

    test('a jump over a threshold uses the rate of each level reached', () async {
      final c = await start(level: 48, claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(48, 51));
      // Levels 49 (15), 50 (20), 51 (20) gems; 10 + 15 + 15 tokens.
      final w = c.read(walletProvider);
      expect(w.gems, 55);
      expect(w.tokens, 40);
    });

    test('XP that does not level up pays nothing', () async {
      final c = await start(claimed: true);
      expect(await c.read(playerLevelProvider.notifier).addXp(10), 0);
      expect(c.read(walletProvider).gems, 0);
      expect(c.read(playerLevelProvider.notifier).lastGrants, isEmpty);
    });

    test('the level and the XP are saved', () async {
      final c = await start(claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(1, 3) + 7);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('progression_level'), 3);
      expect(prefs.getInt('progression_xp'), 7);
    });

    test('addXp right after startup does not overwrite the saved level', () async {
      SharedPreferences.setMockInitialValues({
        'progression_level': 12,
        'progression_xp': 40,
        'progression_total_xp': 5000,
        'progression_claimed_milestones': ['5', '10'],
      });
      final c = ProviderContainer();
      addTearDown(c.dispose);
      // No waiting for the load: the call itself must wait for it.
      await c.read(playerLevelProvider.notifier).addXp(5);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('progression_level'), 12);
      expect(prefs.getInt('progression_xp'), 45);
      expect(prefs.getInt('progression_total_xp'), 5005);
    });
  });

  group('milestones are really granted', () {
    test('level 5: a common avatar and 5 hints', () async {
      final c = await start(level: 4);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(4, 5));
      await c.read(avatarInventoryProvider.notifier).ready;
      final w = c.read(walletProvider);
      expect(w.hintConsumables, 5);
      final owned = c.read(avatarInventoryProvider).ownedAvatarIds;
      final commonOwned = owned.where((id) => AvatarCatalog.byId(id)?.rarity == Rarity.common);
      expect(commonOwned.length, 2); // the default avatar plus the milestone one
      final grant = c.read(playerLevelProvider.notifier).lastGrants.single;
      expect(grant.cosmetics.single.rarity, Rarity.common);
      expect(grant.items.single.type, ConsumableType.hint);
      expect(grant.items.single.added, 5);
    });

    test('the cosmetic is saved in storage', () async {
      final c = await start(level: 9);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(9, 10));
      // Level 10 also unlocks a background, so pick the avatar.
      final granted = c
          .read(playerLevelProvider.notifier)
          .lastGrants
          .single
          .cosmetics
          .singleWhere((x) => x.kind == MilestoneCosmeticKind.avatar);
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('avatar_owned_ids')!), contains(granted.id));
      expect(AvatarCatalog.byId(granted.id)!.rarity, Rarity.rare);
      expect(c.read(walletProvider).streakShields, 1);
    });

    test('level 15 grants a rare frame and 5 advanced notes', () async {
      final c = await start(level: 14);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(14, 15));
      final granted = c.read(playerLevelProvider.notifier).lastGrants.single.cosmetics.single;
      expect(granted.kind, MilestoneCosmeticKind.frame);
      expect(granted.rarity, Rarity.rare);
      expect(c.read(avatarInventoryProvider).ownedFrameIds, contains(granted.id));
      expect(c.read(walletProvider).advancedNoteConsumables, 5);
    });

    test('level 30 adds 3 roulette spins to the wheel storage', () async {
      final c = await start(level: 29);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(29, 30));
      expect(await WheelStorage.getExtraSpins(), 3);
      expect(c.read(playerLevelProvider.notifier).lastGrants.single.rouletteSpins, 3);
    });

    test('level 25 unlocks an epic background in the inventory', () async {
      final c = await start(level: 24);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(24, 25));
      final granted = c.read(playerLevelProvider.notifier).lastGrants.single.cosmetics.single;
      expect(granted.kind, MilestoneCosmeticKind.background);
      expect(BackgroundCatalog.byId(granted.id)!.rarity, Rarity.epic);
      expect(c.read(cosmeticInventoryProvider).unlockedBackgrounds, contains(granted.id));
      expect(c.read(walletProvider).errorShieldConsumables, 2);
    });

    test('level 100 grants a mythic avatar and 5 revives', () async {
      final c = await start(level: 99, claimed: true, prefs: {'progression_claimed_milestones': <String>[
        for (final r in LevelRewardRegistry.all) if (r.level != 100) '${r.level}',
      ]});
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(99, 100));
      final grant = c.read(playerLevelProvider.notifier).lastGrants.single;
      final avatar = grant.cosmetics.firstWhere((x) => x.kind == MilestoneCosmeticKind.avatar);
      expect(avatar.rarity, Rarity.mythic);
      expect(c.read(avatarInventoryProvider).ownedAvatarIds, contains(avatar.id));
      expect(c.read(walletProvider).reviveConsumables, 3); // 5 granted, cap is 3
      expect(grant.items.single.added, 3);
      expect(grant.items.single.cutByCap, isTrue);
    });

    test('with every background owned, the mythic one is skipped, not invented', () async {
      final c = await start(level: 99, prefs: {
        'progression_claimed_milestones': <String>[
          for (final r in LevelRewardRegistry.all) if (r.level != 100) '${r.level}',
        ],
        // Every legendary background is already owned, so there is nothing close to grant.
        'cosmetic_unlocked_backgrounds': jsonEncode([
          for (final b in BackgroundCatalog.all) b.id,
        ]),
      });
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(99, 100));
      final grant = c.read(playerLevelProvider.notifier).lastGrants.single;
      expect(grant.cosmetics.where((x) => x.kind == MilestoneCosmeticKind.background), isEmpty);
      expect(grant.skippedCosmetics.single.rarity, Rarity.mythic);
    });

    test('items are cut by the inventory cap and the grant says so', () async {
      final c = await start(level: 4, wallet: const Wallet(hintConsumables: 28));
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(4, 5));
      expect(c.read(walletProvider).hintConsumables, 30);
      final item = c.read(playerLevelProvider.notifier).lastGrants.single.items.single;
      expect(item.requested, 5);
      expect(item.added, 2);
      expect(
        c.read(playerLevelProvider.notifier).lastGrants.single.summaryLines,
        contains('+2 Pistas (inventario lleno)'),
      );
    });

    test('a duplicate cosmetic is paid back as 35 % of its price in gems', () async {
      final c = await start(level: 9, prefs: {
        'avatar_owned_ids': jsonEncode([
          AvatarCatalog.defaultId,
          for (final a in AvatarCatalog.all) if (a.rarity == Rarity.rare) a.id,
        ]),
      });
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(9, 10));
      final grant = c.read(playerLevelProvider.notifier).lastGrants.single;
      // Milestones never hand out what a quest pays.
      final firstRare = AvatarCatalog.all
          .firstWhere((a) => a.rarity == Rarity.rare && LookUnlocks.of(LookKind.avatar, a.id).quest == null);
      final refund = (firstRare.gemCost * EconomyConfig.duplicateCosmeticRefund).round();
      expect(grant.cosmetics.where((x) => x.kind == MilestoneCosmeticKind.avatar), isEmpty);
      expect(grant.refundGems, refund);
      // Level 10 pays 10 gems; the refund comes on top.
      expect(c.read(walletProvider).gems, 10 + refund);
    });
  });

  group('backgrounds earned by level', () {
    test('reaching level 8 unlocks the rare background of that level and says so', () async {
      final c = await start(level: 7, claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(7, 8));
      expect(c.read(cosmeticInventoryProvider).unlockedBackgrounds, contains('crimson_rift'));
      final grant = c.read(playerLevelProvider.notifier).lastGrants.single;
      expect(grant.cosmetics.map((x) => x.id), ['crimson_rift']);
      expect(grant.cosmetics.single.kind, MilestoneCosmeticKind.background);
    });

    test('a jump over several background levels unlocks every one passed', () async {
      final c = await start(level: 3, claimed: true);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(3, 21));
      final unlocked = c.read(cosmeticInventoryProvider).unlockedBackgrounds;
      expect(unlocked, containsAll(['crimson_rift', 'coral_reef']));
      final granted = c.read(playerLevelProvider.notifier).lastGrants.expand((g) => g.cosmetics).map((x) => x.id);
      expect(granted, containsAll(['crimson_rift', 'coral_reef']));
    });

    test('a background is not announced twice when the milestone already gave it', () async {
      final c = await start(level: 24);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(24, 25));
      final granted = c.read(playerLevelProvider.notifier).lastGrants.expand((g) => g.cosmetics).toList();
      expect(granted.map((x) => x.id).toSet().length, granted.length);
    });
  });

  group('each milestone is granted exactly once', () {
    test('reaching later levels does not repeat an earlier milestone', () async {
      final c = await start(level: 4);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(4, 5));
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(5, 7));
      expect(c.read(walletProvider).hintConsumables, 5);
    });

    test('the claimed levels are saved and survive a restart', () async {
      final c = await start(level: 4);
      await c.read(playerLevelProvider.notifier).addXp(xpBetween(4, 5));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('progression_claimed_milestones'), ['5']);

      // A new session reads the same saved data and must not grant again.
      final again = ProviderContainer();
      addTearDown(again.dispose);
      await again.read(playerLevelProvider.notifier).ready;
      await again.read(walletProvider.notifier).ready;
      await pause();
      expect(again.read(walletProvider).hintConsumables, 5);
    });

    test('existing players above a milestone receive the missing ones once, at load', () async {
      // Level 30 saved by a version that never granted milestones.
      final c = await start(level: 30);
      await pause();
      final w = c.read(walletProvider);
      expect(w.hintConsumables, 15); // level 5 (5) + level 20 (10)
      expect(w.streakShields, 1); // level 10
      expect(w.advancedNoteConsumables, 5); // level 15
      expect(w.errorShieldConsumables, 2); // level 25
      expect(await WheelStorage.getExtraSpins(), 3); // level 30
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('progression_claimed_milestones'), ['5', '10', '15', '20', '25', '30']);

      // Loading again does not grant them again.
      final again = ProviderContainer();
      addTearDown(again.dispose);
      await again.read(playerLevelProvider.notifier).ready;
      await again.read(walletProvider.notifier).ready;
      await pause();
      expect(again.read(walletProvider).hintConsumables, 15);
      expect(await WheelStorage.getExtraSpins(), 3);
    });

    test('a player below the first milestone gets nothing at load', () async {
      final c = await start(level: 3);
      await pause();
      expect(c.read(walletProvider).hintConsumables, 0);
    });
  });
}
