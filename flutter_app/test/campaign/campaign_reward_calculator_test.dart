import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward_calculator.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

CampaignLevelResult _clearedWith(int level, int stars) {
  final paid = CampaignRewardCalculator.forStars(level, stars);
  return CampaignLevelResult(
    completed: true,
    stars: stars,
    xpEarned: paid.xp,
    tokensEarned: paid.tokens,
    gemsEarned: paid.gems,
  );
}

void main() {
  group('CampaignRewardCalculator.baseFor', () {
    test('is the same every time for a level (preview == real reward)', () {
      for (final level in [1, 60, 130, 230, 275, 325]) {
        final a = CampaignRewardCalculator.baseFor(level);
        final b = CampaignRewardCalculator.baseFor(level);
        expect([a.xp, a.tokens, a.gems], [b.xp, b.tokens, b.gems], reason: 'level $level');
      }
    });

    test('stays inside the ranges of the stage table', () {
      for (var level = 1; level <= CampaignStage.lastPlayableLevel; level++) {
        final table = CampaignRewardCalculator.tableFor(CampaignStage.fromLevel(level));
        final base = CampaignRewardCalculator.baseFor(level);
        expect(base.xp, inInclusiveRange(table.xp.min, table.xp.max), reason: 'xp $level');
        expect(base.tokens, inInclusiveRange(table.tokens.min, table.tokens.max), reason: 'tokens $level');
        expect(base.gems, inInclusiveRange(table.gems.min, table.gems.max), reason: 'gems $level');
      }
    });
  });

  group('CampaignRewardCalculator.forStars', () {
    test('only the XP scales with the stars', () {
      final one = CampaignRewardCalculator.forStars(12, 1);
      final three = CampaignRewardCalculator.forStars(12, 3);
      final base = CampaignRewardCalculator.baseFor(12);
      expect(one.xp, (base.xp * EconomyConfig.campaignStarMultiplier(1)).round());
      expect(three.xp, (base.xp * EconomyConfig.campaignStarMultiplier(3)).round());
      expect(three.tokens, one.tokens);
      expect(three.gems, one.gems);
    });

    test('a boss multiplies xp, tokens and gems', () {
      // Level 275 is the x2 boss of world 4.
      final base = CampaignRewardCalculator.baseFor(275);
      final reward = CampaignRewardCalculator.forStars(275, 3);
      expect(reward.xp, (base.xp * 1.4 * 2.0).round());
      expect(reward.tokens, base.tokens * 2);
      expect(reward.gems, base.gems * 2);
    });

    test('maxFor is the three star reward', () {
      final max = CampaignRewardCalculator.maxFor(40);
      final three = CampaignRewardCalculator.forStars(40, 3);
      expect([max.xp, max.tokens, max.gems], [three.xp, three.tokens, three.gems]);
    });
  });

  group('CampaignRewardCalculator.payout', () {
    test('the first clear pays the whole reward', () {
      final paid = CampaignRewardCalculator.payout(level: 30, stars: 2, previous: null);
      final full = CampaignRewardCalculator.forStars(30, 2);
      expect([paid.xp, paid.tokens, paid.gems], [full.xp, full.tokens, full.gems]);
      expect(paid.xp, greaterThan(0));
    });

    test('a result that was never completed counts as a first clear', () {
      final paid = CampaignRewardCalculator.payout(
          level: 30, stars: 1, previous: const CampaignLevelResult(attempts: 2));
      expect(paid.xp, greaterThan(0));
    });

    test('replaying with the same stars pays nothing', () {
      final paid = CampaignRewardCalculator.payout(level: 30, stars: 2, previous: _clearedWith(30, 2));
      expect(paid.isEmpty, isTrue);
    });

    test('replaying with fewer stars pays nothing', () {
      final paid = CampaignRewardCalculator.payout(level: 30, stars: 1, previous: _clearedWith(30, 3));
      expect(paid.isEmpty, isTrue);
    });

    test('improving the stars pays only the difference', () {
      final paid = CampaignRewardCalculator.payout(level: 30, stars: 3, previous: _clearedWith(30, 1));
      final three = CampaignRewardCalculator.forStars(30, 3);
      final one = CampaignRewardCalculator.forStars(30, 1);
      expect(paid.xp, three.xp - one.xp);
      expect(paid.xp, greaterThan(0));
      // Tokens and gems do not depend on the stars: nothing new to pay.
      expect(paid.tokens, 0);
      expect(paid.gems, 0);
    });

    test('first clear plus the improvement adds up to the three star reward', () {
      final first = CampaignRewardCalculator.payout(level: 30, stars: 1, previous: null);
      final cleared = CampaignLevelResult(
        completed: true,
        stars: 1,
        xpEarned: first.xp,
        tokensEarned: first.tokens,
        gemsEarned: first.gems,
      );
      final extra = CampaignRewardCalculator.payout(level: 30, stars: 3, previous: cleared);
      final three = CampaignRewardCalculator.forStars(30, 3);
      expect(first.xp + extra.xp, three.xp);
      expect(first.tokens + extra.tokens, three.tokens);
      expect(first.gems + extra.gems, three.gems);
    });

    test('a saved result that earned more than the new table never goes negative', () {
      const saved = CampaignLevelResult(
        completed: true,
        stars: 1,
        xpEarned: 9999,
        tokensEarned: 9999,
        gemsEarned: 9999,
      );
      final paid = CampaignRewardCalculator.payout(level: 30, stars: 3, previous: saved);
      expect(paid.isEmpty, isTrue);
    });
  });
}
