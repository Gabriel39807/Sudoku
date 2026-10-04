import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// The daily-streak milestones of spec 5.1. They are the only numbers the
/// daily streak may pay.
void main() {
  group('daily streak milestones (spec 5.1)', () {
    DailyStreakMilestone at(int days) =>
        EconomyConfig.dailyStreakMilestones.firstWhere((m) => m.days == days);

    test('are the six days of the spec, in ascending order', () {
      expect(EconomyConfig.dailyStreakMilestones.map((m) => m.days), [3, 7, 14, 30, 60, 100]);
    });

    test('3 days: 15 tokens', () {
      final m = at(3);
      expect((m.tokens, m.gems, m.shields, m.wheelSpins), (15, 0, 0, 0));
      expect(m.cosmetic, StreakCosmeticReward.none);
      expect((m.gemBonus, m.xpBonus), (0.0, 0.0));
    });

    test('7 days: 30 tokens + 1 shield + 5 % gems', () {
      final m = at(7);
      expect((m.tokens, m.gems, m.shields, m.wheelSpins), (30, 0, 1, 0));
      expect((m.gemBonus, m.xpBonus), (0.05, 0.0));
    });

    test('14 days: 50 tokens + 25 gems + 10 % XP', () {
      final m = at(14);
      expect((m.tokens, m.gems, m.shields, m.wheelSpins), (50, 25, 0, 0));
      expect((m.gemBonus, m.xpBonus), (0.0, 0.10));
    });

    test('30 days: 100 tokens + 60 gems + 1 spin + 10 % gems', () {
      final m = at(30);
      expect((m.tokens, m.gems, m.shields, m.wheelSpins), (100, 60, 0, 1));
      expect((m.gemBonus, m.xpBonus), (0.10, 0.0));
    });

    test('60 days: 200 tokens + 120 gems + a Rare-or-better chest', () {
      final m = at(60);
      expect((m.tokens, m.gems), (200, 120));
      expect(m.cosmetic, StreakCosmeticReward.rareChest);
    });

    test('100 days: 300 tokens + 200 gems + a Legendary frame', () {
      final m = at(100);
      expect((m.tokens, m.gems), (300, 200));
      expect(m.cosmetic, StreakCosmeticReward.legendaryFrame);
    });

    test('the chest rarity odds are the boss-chest table without Common (spec 5.4)', () {
      expect(EconomyConfig.dailyStreakChestRarityWeights, {'rare': 55, 'epic': 35, 'legendary': 10});
    });
  });

  group('passive bonus by streak', () {
    test('there is none below 7 days', () {
      for (final d in [0, 1, 3, 6]) {
        expect(EconomyConfig.dailyStreakGemBonusFor(d), 0.0, reason: '$d gems');
        expect(EconomyConfig.dailyStreakXpBonusFor(d), 0.0, reason: '$d xp');
      }
    });

    test('7 days: +5 % gems, no XP', () {
      expect(EconomyConfig.dailyStreakGemBonusFor(7), 0.05);
      expect(EconomyConfig.dailyStreakXpBonusFor(7), 0.0);
      expect(EconomyConfig.dailyStreakGemBonusFor(13), 0.05);
    });

    test('14 days: +5 % gems and +10 % XP', () {
      expect(EconomyConfig.dailyStreakGemBonusFor(14), 0.05);
      expect(EconomyConfig.dailyStreakXpBonusFor(14), 0.10);
    });

    test('30 days: the 10 % of gems REPLACES the 5 % (it does not stack)', () {
      expect(EconomyConfig.dailyStreakGemBonusFor(30), 0.10);
      expect(EconomyConfig.dailyStreakXpBonusFor(30), 0.10);
      expect(EconomyConfig.dailyStreakGemBonusFor(100), 0.10);
      expect(EconomyConfig.dailyStreakXpBonusFor(100), 0.10);
    });
  });
}
