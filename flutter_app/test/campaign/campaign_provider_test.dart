import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward_calculator.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/campaign_harness.dart';

void main() {
  late ProviderContainer container;

  Future<CampaignResult> complete(int level, {int time = 20, int mistakes = 0}) =>
      container.read(campaignProvider.notifier).completeLevel(level, time, mistakes);

  int tokens() => container.read(walletProvider).tokens;
  int gems() => container.read(walletProvider).gems;
  int totalXp() => container.read(playerLevelProvider).totalXp;

  group('first clear', () {
    setUp(() async {
      container = await campaignContainer();
      addTearDown(container.dispose);
    });

    test('pays the reward of the level in the wallet and in XP, once', () async {
      final expected = CampaignRewardCalculator.forStars(1, 3);
      final result = await complete(1);
      expect(result.stars, 3);
      expect(result.isFirstClear, isTrue);
      expect([result.paid.xp, result.paid.tokens, result.paid.gems],
          [expected.xp, expected.tokens, expected.gems]);
      expect(tokens(), expected.tokens);
      expect(gems(), expected.gems);
      expect(totalXp(), expected.xp);
    });

    test('opens the next level and saves the earned amounts', () async {
      await complete(1);
      final progress = container.read(campaignProvider);
      expect(progress.currentLevel, 2);
      final saved = progress.resultFor(1)!;
      final expected = CampaignRewardCalculator.forStars(1, 3);
      expect([saved.xpEarned, saved.tokensEarned, saved.gemsEarned],
          [expected.xp, expected.tokens, expected.gems]);
      expect(progress.campaignXp, expected.xp);
    });
  });

  group('replays', () {
    setUp(() async {
      container = await campaignContainer();
      addTearDown(container.dispose);
      // Level 1 with one mistake and over the par time: 1 star.
      await complete(1, time: 600, mistakes: 1);
    });

    test('with the same stars pay nothing and do not advance', () async {
      final tokensBefore = tokens();
      final gemsBefore = gems();
      final xpBefore = totalXp();
      final result = await complete(1, time: 600, mistakes: 1);
      expect(result.paid.isEmpty, isTrue);
      expect(result.isFirstClear, isFalse);
      expect(tokens(), tokensBefore);
      expect(gems(), gemsBefore);
      expect(totalXp(), xpBefore);
      expect(container.read(campaignProvider).campaignXp, xpBefore);
      expect(container.read(campaignProvider).resultFor(1)!.attempts, 2);
    });

    test('with more stars pay only the improvement', () async {
      final xpBefore = totalXp();
      final tokensBefore = tokens();
      final gemsBefore = gems();
      final one = CampaignRewardCalculator.forStars(1, 1);
      final three = CampaignRewardCalculator.forStars(1, 3);
      final result = await complete(1, time: 20, mistakes: 0);
      expect(result.stars, 3);
      expect(result.previousBestStars, 1);
      expect(result.paid.xp, three.xp - one.xp);
      expect(totalXp(), xpBefore + three.xp - one.xp);
      expect(tokens(), tokensBefore);
      expect(gems(), gemsBefore);
      final saved = container.read(campaignProvider).resultFor(1)!;
      expect(saved.stars, 3);
      expect(saved.xpEarned, three.xp);
    });

    test('farming the same level again never pays after the best stars', () async {
      await complete(1);
      final tokensBefore = tokens();
      final xpBefore = totalXp();
      for (var i = 0; i < 5; i++) {
        await complete(1);
      }
      expect(tokens(), tokensBefore);
      expect(totalXp(), xpBefore);
    });

    test('an old level does not move the frontier', () async {
      await complete(2);
      expect(container.read(campaignProvider).currentLevel, 3);
      await complete(1);
      expect(container.read(campaignProvider).currentLevel, 3);
    });
  });
}
