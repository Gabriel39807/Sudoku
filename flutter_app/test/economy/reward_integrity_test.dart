import 'dart:io';

import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/campaign/application/adventure_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/challenge/application/streak_milestone_granter.dart';
import 'package:flutter_app/features/challenge/data/daily_challenge_service.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_inventory.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/cosmetic_inventory.dart';
import 'package:flutter_app/features/cosmetics/domain/special_rewards.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/progression/domain/level_up_grant.dart';
import 'package:flutter_app/features/progression/domain/player_level.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every reward the game announces has to exist and has to be saved.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  /// Reads the inventories back from disk: what the player finds next launch.
  Future<void> expectSaved(GrantedCosmetic cosmetic, String from) async {
    final avatars = await AvatarInventory.load();
    final backgrounds = await CosmeticInventory.load();
    switch (cosmetic.kind) {
      case MilestoneCosmeticKind.avatar:
        expect(AvatarCatalog.byId(cosmetic.id), isNotNull, reason: '$from: ${cosmetic.id}');
        expect(avatars.ownsAvatar(cosmetic.id), isTrue, reason: '$from: ${cosmetic.id}');
      case MilestoneCosmeticKind.frame:
        expect(AvatarFrameCatalog.byId(cosmetic.id), isNotNull, reason: '$from: ${cosmetic.id}');
        expect(avatars.ownsFrame(cosmetic.id), isTrue, reason: '$from: ${cosmetic.id}');
      case MilestoneCosmeticKind.background:
        expect(BackgroundCatalog.byId(cosmetic.id), isNotNull, reason: '$from: ${cosmetic.id}');
        expect(backgrounds.isUnlocked(cosmetic.id), isTrue, reason: '$from: ${cosmetic.id}');
    }
  }

  test('every picture a reward can show is in the app', () {
    for (final bg in [...BackgroundCatalog.all, ...BackgroundCatalog.specials]) {
      expect(File(bg.assetPath).existsSync(), isTrue, reason: bg.assetPath);
    }
    for (final frame in AvatarFrameCatalog.all) {
      final path = frame.displayAssetPath;
      if (path != null) expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('every special goal and shop item points at a real piece', () {
    for (final goal in SpecialRewards.goals) {
      final id = goal.id;
      expect(AvatarCatalog.byId('sp_a_$id'), isNotNull, reason: 'sp_a_$id');
      expect(AvatarFrameCatalog.byId('sp_f_$id'), isNotNull, reason: 'sp_f_$id');
      expect(GemFrameStyle.of('sp_b_$id'), isNotNull, reason: 'sp_b_$id');
      expect(BackgroundCatalog.byId('sp_g_$id'), isNotNull, reason: 'sp_g_$id');
      expect(GameBackgroundTheme.values.any((s) => s.id == 'sp_s_$id'), isTrue, reason: 'sp_s_$id');
      expect(AppPalette.specials[id], isNotNull, reason: 'palette $id');
    }
    for (final trophy in SpecialRewards.trophies) {
      expect(AvatarFrameCatalog.byId('sp_f_${trophy.id}'), isNotNull, reason: 'sp_f_${trophy.id}');
      expect(GemFrameStyle.of('sp_b_${trophy.id}'), isNotNull, reason: 'sp_b_${trophy.id}');
    }
    for (final item in ShopCatalog.premiumAvatars) {
      expect(AvatarCatalog.byId(item.id), isNotNull, reason: item.id);
    }
    for (final item in ShopCatalog.premiumAvatarFrames) {
      expect(AvatarFrameCatalog.byId(item.id), isNotNull, reason: item.id);
    }
    for (final item in ShopCatalog.premiumBackgrounds) {
      expect(BackgroundCatalog.byId(item.id), isNotNull, reason: item.id);
    }
    for (final item in ShopCatalog.premiumFrames) {
      expect(GemFrameStyle.of(item.id), isNotNull, reason: item.id);
    }
  });

  test('player level 5 gives its avatar and its hints, and says so', () async {
    final level = container.read(playerLevelProvider.notifier);
    await level.ready;
    var xp = 0;
    for (var p = const PlayerLevel(); p.level < 5; p = PlayerLevel.addXp(p, 10)) {
      xp += 10;
    }
    await level.addXp(xp);

    final five = level.lastGrants.firstWhere((g) => g.level == 5);
    final avatar = five.cosmetics.firstWhere((c) => c.kind == MilestoneCosmeticKind.avatar);
    await expectSaved(avatar, 'level 5');
    expect(container.read(walletProvider).countOf(ConsumableType.hint), greaterThanOrEqualTo(5));

    // Announced however the XP was earned: a lesson counts as much as a game.
    final queued = container.read(rewardQueueProvider).map((i) => i.reward).toList();
    expect(queued.any((r) => r.type == RewardType.levelUp && r.metadata?['level'] == 5), isTrue);
    expect(queued.any((r) => r.type == RewardType.avatar && r.cosmeticId == avatar.id), isTrue);
  });

  test('every level milestone up to 100 delivers what it promises', () async {
    final level = container.read(playerLevelProvider.notifier);
    await level.ready;
    var player = const PlayerLevel();
    var xp = 0;
    while (player.level < 100) {
      player = PlayerLevel.addXp(player, 100);
      xp += 100;
    }
    await level.addXp(xp);

    for (final reward in LevelRewardRegistry.all) {
      final grant = level.lastGrants.firstWhere((g) => g.level == reward.level);
      expect(grant.skippedCosmetics, isEmpty, reason: 'level ${reward.level}');
      expect(grant.refundGems, 0, reason: 'level ${reward.level}');
      for (final wanted in reward.cosmetics) {
        expect(grant.cosmetics.any((c) => c.kind == wanted.kind), isTrue, reason: 'level ${reward.level}');
      }
    }
    for (final grant in level.lastGrants) {
      for (final cosmetic in grant.cosmetics) {
        await expectSaved(cosmetic, 'level ${grant.level}');
      }
    }
  });

  test('every campaign chest saves the piece it shows', () async {
    final adventure = container.read(adventureProvider.notifier);
    await adventure.ready;
    var pieces = 0;
    for (final stage in CampaignStage.values) {
      for (final chest in chestsForStage(stage)) {
        final result = (await adventure.claimChest(chest.id))!;
        final cosmetic = result.cosmetic ?? result.duplicateOf;
        if (cosmetic == null) continue;
        pieces++;
        await expectSaved(cosmetic, chest.id);
      }
    }
    expect(pieces, greaterThan(0));
  });

  test('every daily streak milestone saves the piece it shows', () async {
    final granter = container.read(streakMilestoneGranterProvider);
    for (final milestone in EconomyConfig.dailyStreakMilestones) {
      final grant = await granter.grant(milestone);
      if (milestone.cosmetic == StreakCosmeticReward.none) continue;
      expect(grant.cosmetic, isNotNull, reason: 'day ${milestone.days}');
      await expectSaved(grant.cosmetic!, 'day ${milestone.days}');
    }
  });

  test('every wheel prize adds what it says', () async {
    final wallet = container.read(walletProvider.notifier);
    await wallet.ready;
    final wheel = container.read(wheelProvider.notifier);
    for (final segment in wheelSegments) {
      final reward = segment.reward;
      SharedPreferences.setMockInitialValues({});
      await wallet.reload();
      final spinsBefore = await WheelStorage.getExtraSpins();
      await wheel.claimReward(reward);
      final now = container.read(walletProvider);
      final got = switch (reward.kind) {
        WheelPrizeKind.tokens => now.tokens,
        WheelPrizeKind.gems => now.gems,
        WheelPrizeKind.hints || WheelPrizeKind.advancedNotes => now.countOf(reward.consumable!),
        WheelPrizeKind.freeSpin => await WheelStorage.getExtraSpins() - spinsBefore,
        WheelPrizeKind.doubleNext => await WheelStorage.isDoubleNextArmed() ? reward.amount : 0,
        WheelPrizeKind.tryAgain => 0,
      };
      expect(got, reward.kind == WheelPrizeKind.tryAgain ? 0 : reward.amount, reason: reward.id);
    }
  });

  test('the daily challenge promises what it pays, whatever the board', () {
    final paid = EconomyConfig.gameGemRanges['daily']!;
    expect(DailyChallengeService.reward, '${paid.min}-${paid.max}');
  });
}
