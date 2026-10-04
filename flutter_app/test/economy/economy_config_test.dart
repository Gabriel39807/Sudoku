import 'dart:math';

import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// These tests pin the values that were scattered across the code base before
/// they were centralised in [EconomyConfig]. They guard the "no behaviour
/// change" refactor; the economy phase changes them on purpose, one by one.
void main() {
  group('RewardRange', () {
    test('roll is inclusive on both ends', () {
      const range = RewardRange(6, 8);
      final rolled = {for (var s = 0; s < 200; s++) range.roll(Random(s))};
      expect(rolled, {6, 7, 8});
    });

    test('roll consumes the generator exactly like min + nextInt(spread)', () {
      const range = RewardRange(15, 25);
      for (var seed = 0; seed < 20; seed++) {
        expect(range.roll(Random(seed)), 15 + Random(seed).nextInt(11));
      }
    });

    test('a fixed range always returns its value', () {
      const range = RewardRange(5, 5);
      expect(range.roll(Random(1)), 5);
    });

    test('rejects an inverted range', () {
      expect(() => RewardRange(3, 2), throwsAssertionError);
    });
  });

  group('Game rewards', () {
    test('gem range per difficulty', () {
      const expected = {
        'easy': RewardRange(6, 8),
        'intermediate': RewardRange(8, 10),
        'hard': RewardRange(10, 12),
        'expert': RewardRange(12, 15),
        'evil': RewardRange(15, 18),
        'mythic': RewardRange(20, 25),
        'daily': RewardRange(8, 10),
      };
      expect(EconomyConfig.gameGemRanges.keys.toSet(), expected.keys.toSet());
      for (final e in expected.entries) {
        final actual = EconomyConfig.gameGemRanges[e.key]!;
        expect(actual.min, e.value.min, reason: e.key);
        expect(actual.max, e.value.max, reason: e.key);
      }
    });

    test('tokens per game depend on the difficulty (spec 5.1)', () {
      expect(EconomyConfig.gameTokensByDifficulty, {
        'easy': 2,
        'intermediate': 3,
        'hard': 4,
        'expert': 6,
        'evil': 8,
        'mythic': 12,
      });
      expect(EconomyConfig.dailyChallengeTokens, 10);
    });

    test('bonuses for a clean game', () {
      expect(EconomyConfig.gamePerfectGemBonus, 0.20);
      expect(EconomyConfig.gameNoErrorsGemBonus, 0.15);
      expect(EconomyConfig.gamePerfectBonusTokens, 1);
    });

    test('perfect streak gem multiplier tiers', () {
      expect(EconomyConfig.perfectStreakGemMultiplier(0), 1.0);
      expect(EconomyConfig.perfectStreakGemMultiplier(1), 1.05);
      expect(EconomyConfig.perfectStreakGemMultiplier(9), 1.05);
      expect(EconomyConfig.perfectStreakGemMultiplier(10), 1.10);
      expect(EconomyConfig.perfectStreakGemMultiplier(19), 1.10);
      expect(EconomyConfig.perfectStreakGemMultiplier(20), 1.15);
      expect(EconomyConfig.perfectStreakGemMultiplier(29), 1.15);
      expect(EconomyConfig.perfectStreakGemMultiplier(30), 1.20);
      expect(EconomyConfig.perfectStreakGemMultiplier(500), 1.20);
    });
  });

  group('Level up and missions', () {
    test('level up pays gems and tokens by level (spec 5.1)', () {
      for (final level in [2, 10, 24]) {
        expect(EconomyConfig.levelUpGemsFor(level), 10, reason: 'level $level');
      }
      for (final level in [25, 40, 49]) {
        expect(EconomyConfig.levelUpGemsFor(level), 15, reason: 'level $level');
      }
      for (final level in [50, 75, 100]) {
        expect(EconomyConfig.levelUpGemsFor(level), 20, reason: 'level $level');
      }
      for (final level in [2, 25, 49]) {
        expect(EconomyConfig.levelUpTokensFor(level), 10, reason: 'level $level');
      }
      for (final level in [50, 75, 100]) {
        expect(EconomyConfig.levelUpTokensFor(level), 15, reason: 'level $level');
      }
    });

    test('a duplicate cosmetic is refunded at 35 % of its price', () {
      expect(EconomyConfig.duplicateCosmeticRefund, 0.35);
    });

    test('mission XP ranges', () {
      expect(EconomyConfig.missionXpEasy.min, 15);
      expect(EconomyConfig.missionXpEasy.max, 25);
      expect(EconomyConfig.missionXpMedium.min, 30);
      expect(EconomyConfig.missionXpMedium.max, 45);
      expect(EconomyConfig.missionXpHard.min, 50);
      expect(EconomyConfig.missionXpHard.max, 70);
      expect(EconomyConfig.missionXpElite.min, 80);
      expect(EconomyConfig.missionXpElite.max, 120);
    });

    test('mission tokens by difficulty (spec 5.7)', () {
      expect(EconomyConfig.missionTokensEasy, 5);
      expect(EconomyConfig.missionTokensMedium, 8);
      expect(EconomyConfig.missionTokensHard, 12);
      expect(EconomyConfig.missionTokensElite, 20);
    });

    test('mission gem ranges', () {
      expect(EconomyConfig.missionGemsEasy.min, 2);
      expect(EconomyConfig.missionGemsEasy.max, 4);
      expect(EconomyConfig.missionGemsMedium.min, 4);
      expect(EconomyConfig.missionGemsMedium.max, 7);
      expect(EconomyConfig.missionGemsHard.min, 8);
      expect(EconomyConfig.missionGemsHard.max, 12);
      expect(EconomyConfig.missionGemsElite.min, 15);
      expect(EconomyConfig.missionGemsElite.max, 25);
    });
  });

  group('Campaign rewards', () {
    test('star multipliers', () {
      expect(EconomyConfig.campaignStarMultiplier(0), 1.0);
      expect(EconomyConfig.campaignStarMultiplier(1), 1.10);
      expect(EconomyConfig.campaignStarMultiplier(2), 1.20);
      expect(EconomyConfig.campaignStarMultiplier(3), 1.40);
    });

    test('4x4 stage reward table', () {
      const r = EconomyConfig.campaignMiniSudoku;
      expect([r.xp.min, r.xp.max], [8, 15]);
      expect([r.tokens.min, r.tokens.max], [3, 6]);
      expect([r.gems.min, r.gems.max], [3, 5]);
      expect([r.previewXp, r.previewTokens, r.previewGems], [11, 3, 4]);
    });

    test('mythic 9x9 stage reward table', () {
      const r = EconomyConfig.campaignMythic9;
      expect([r.xp.min, r.xp.max], [100, 140]);
      expect([r.tokens.min, r.tokens.max], [24, 39]);
      expect([r.gems.min, r.gems.max], [18, 22]);
      expect([r.previewXp, r.previewTokens, r.previewGems], [120, 33, 20]);
    });

    test('campaign tokens are three times the previous values (spec 5.1)', () {
      // Token ranges before the x3 change, by stage; gems and XP did not move.
      const before = <StageReward, (int, int)>{
        EconomyConfig.campaignMiniSudoku: (1, 2),
        EconomyConfig.campaignIntermediate: (2, 3),
        EconomyConfig.campaignAdvanced: (3, 5),
        EconomyConfig.campaignAssisted: (3, 4),
        EconomyConfig.campaignBeginner: (3, 5),
        EconomyConfig.campaignIntermediate9: (4, 6),
        EconomyConfig.campaignAdvanced9: (4, 7),
        EconomyConfig.campaignExpert9: (5, 8),
        EconomyConfig.campaignEvil9: (6, 10),
        EconomyConfig.campaignMythic9: (8, 13),
      };
      for (final entry in before.entries) {
        expect(entry.key.tokens.min, entry.value.$1 * 3);
        expect(entry.key.tokens.max, entry.value.$2 * 3);
      }
    });
  });

  group('Wheel spin packs', () {
    test('token packs', () {
      expect(
        EconomyConfig.wheelTokenSpinPacks.map((p) => [p.tokenCost, p.spins]),
        [
          [15, 1],
          [50, 4],
          [110, 10],
        ],
      );
    });
  });

  group('Consumable prices and caps (spec 5.3)', () {
    test('token prices', () {
      expect(EconomyConfig.hintTokenCost, 8);
      expect(EconomyConfig.hintPack5TokenCost, 32);
      expect(EconomyConfig.hintPack15TokenCost, 90);
      expect(EconomyConfig.advancedNoteTokenCost, 3);
      expect(EconomyConfig.advancedNotePack10TokenCost, 24);
      expect(EconomyConfig.streakShieldTokenCost, 60);
      expect(EconomyConfig.streakShieldPack3TokenCost, 150);
      expect(EconomyConfig.errorCheckTokenCost, 6);
      expect(EconomyConfig.eagleEyeTokenCost, 4);
    });

    test('gem prices', () {
      expect(EconomyConfig.errorShieldGemCost, 12);
      expect(EconomyConfig.timeFreezeGemCost, 10);
      expect(EconomyConfig.reviveGemCost, 25);
    });

    test('inventory caps', () {
      expect(EconomyConfig.maxHints, 30);
      expect(EconomyConfig.maxAdvancedNotes, 15);
      expect(EconomyConfig.maxStreakShields, 3);
      expect(EconomyConfig.maxErrorChecks, 10);
      expect(EconomyConfig.maxEagleEyes, 10);
      expect(EconomyConfig.maxErrorShields, 5);
      expect(EconomyConfig.maxTimeFreezes, 5);
      expect(EconomyConfig.maxRevives, 3);
    });
  });

  group('XP tables (spec 5.2)', () {
    test('base and target time per difficulty', () {
      expect(EconomyConfig.xpBaseByDifficulty, {
        'easy': 40,
        'intermediate': 65,
        'hard': 100,
        'expert': 150,
        'evil': 220,
        'mythic': 330,
      });
      expect(EconomyConfig.xpTargetSeconds, {
        'easy': 480,
        'intermediate': 720,
        'hard': 1080,
        'expert': 1500,
        'evil': 2100,
        'mythic': 3000,
      });
    });

    test('bonuses, penalties and floor', () {
      expect(EconomyConfig.xpCleanBonus, 0.30);
      expect(EconomyConfig.xpUnderTargetBonus, 0.10);
      expect(EconomyConfig.xpFastBonus, 0.20);
      expect(EconomyConfig.xpFastTargetFraction, 0.8);
      expect(EconomyConfig.xpComboTier1Min, 10);
      expect(EconomyConfig.xpComboTier1Bonus, 0.05);
      expect(EconomyConfig.xpComboTier2Min, 20);
      expect(EconomyConfig.xpComboTier2Bonus, 0.10);
      expect(EconomyConfig.xpHintPenalty, 0.10);
      expect(EconomyConfig.xpHintPenaltyMax, 0.30);
      expect(EconomyConfig.xpErrorPenalty, 0.15);
      expect(EconomyConfig.xpAutocompletePenalty, 0.35);
      expect(EconomyConfig.xpMinMultiplier, 0.25);
    });

    test('game-level multipliers kept from the previous behaviour', () {
      expect(EconomyConfig.xpDailyChallengeMultiplier, 1.20);
      expect(EconomyConfig.xpFirstWinOfDayMultiplier, 1.30);
    });
  });
}
