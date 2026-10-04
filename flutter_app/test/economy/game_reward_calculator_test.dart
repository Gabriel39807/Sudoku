import 'dart:math';

import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/game_reward_calculator.dart';
import 'package:flutter_app/features/progression/domain/xp_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

GameRewardInput input(
  String difficulty, {
  int errors = 0,
  int hints = 0,
  bool auto = false,
  int perfectStreak = 0,
  bool firstWin = false,
  double gemBonus = 0,
  double xpBonus = 0,
  int elapsed = 100000,
}) {
  return GameRewardInput(
    difficulty: difficulty,
    errors: errors,
    hints: hints,
    autoCompleted: auto,
    elapsedSeconds: elapsed,
    maxCombo: 0,
    perfectStreak: perfectStreak,
    firstWinOfDay: firstWin,
    dailyStreakGemBonus: gemBonus,
    dailyStreakXpBonus: xpBonus,
  );
}

GameReward reward(GameRewardInput i, [int seed = 1]) =>
    GameRewardCalculator.compute(i, Random(seed));

void main() {
  group('tokens per game (spec 5.1)', () {
    const expected = {
      'easy': 2,
      'intermediate': 3,
      'hard': 4,
      'expert': 6,
      'evil': 8,
      'mythic': 12,
    };

    test('depend on the difficulty and are never random', () {
      for (final e in expected.entries) {
        // A game with an error is not perfect, so no bonus token.
        final tokens = {
          for (var seed = 0; seed < 100; seed++)
            reward(input(e.key, errors: 1), seed).tokens,
        };
        expect(tokens, {e.value}, reason: e.key);
      }
    });

    test('a perfect game adds exactly 1 guaranteed token', () {
      for (final e in expected.entries) {
        final tokens = {
          for (var seed = 0; seed < 100; seed++) reward(input(e.key), seed).tokens,
        };
        expect(tokens, {e.value + 1}, reason: e.key);
      }
    });

    test('hints or autocomplete cancel the perfect token', () {
      expect(reward(input('easy', hints: 1)).tokens, 2);
      expect(reward(input('easy', auto: true)).tokens, 2);
    });

    test('the daily challenge pays 10 tokens (+1 if perfect)', () {
      expect(reward(input('daily', errors: 1)).tokens, 10);
      expect(reward(input('daily')).tokens, 11);
    });

    test('an unknown difficulty pays no tokens and no gems', () {
      final r = reward(input('campaign_3', errors: 1));
      expect(r.tokens, 0);
      expect(r.gems, 0);
    });
  });

  group('gems per game', () {
    test('stay inside the range of the difficulty when there are errors', () {
      for (final e in EconomyConfig.gameGemRanges.entries) {
        for (var seed = 0; seed < 50; seed++) {
          final gems = reward(input(e.key, errors: 1), seed).gems;
          expect(gems, inInclusiveRange(e.value.min, e.value.max), reason: e.key);
        }
      }
    });

    test('perfect game: base + 20 %', () {
      for (var seed = 0; seed < 50; seed++) {
        final base = EconomyConfig.gameGemRanges['hard']!.roll(Random(seed));
        final expected = base + (base * 0.20).round();
        expect(reward(input('hard'), seed).gems, expected);
      }
    });

    test('no errors but with hints: base + 15 %', () {
      for (var seed = 0; seed < 50; seed++) {
        final base = EconomyConfig.gameGemRanges['hard']!.roll(Random(seed));
        final expected = base + (base * 0.15).round();
        expect(reward(input('hard', hints: 2), seed).gems, expected);
      }
    });

    test('perfect-win streak multiplier applies to the gems', () {
      final base = EconomyConfig.gameGemRanges['mythic']!.roll(Random(7));
      final perfect = base + (base * 0.20).round();
      expect(
        reward(input('mythic', perfectStreak: 30), 7).gems,
        (perfect * 1.20).round(),
      );
    });

    test('the daily-streak gem hook defaults to no change and adds a percentage', () {
      final plain = reward(input('expert'), 3).gems;
      final withHook = reward(input('expert', gemBonus: 0.10), 3).gems;
      expect(withHook, (plain * 1.10).round());
      expect(reward(input('expert', gemBonus: 0), 3).gems, plain);
    });
  });

  group('XP of the game', () {
    test('uses the 5.2 formula', () {
      final i = input('hard', errors: 1, elapsed: 1079);
      expect(reward(i).xp, XpCalculator.fromStats(i.xpInput).total);
      expect(reward(i).xp, 95);
    });

    test('daily challenge multiplies by 1.20', () {
      final r = reward(input('daily', errors: 1, elapsed: 479));
      // easy base 40 * (1 + .10 - .15) = 38 -> * 1.20
      expect(r.xp, (38 * 1.20).round());
    });

    test('the first win of the day multiplies by 1.30', () {
      final r = reward(input('hard', errors: 1, elapsed: 1079, firstWin: true));
      expect(r.xp, (95 * 1.30).round());
    });

    test('the daily-streak XP hook defaults to no change and adds a percentage', () {
      final plain = reward(input('hard', errors: 1, elapsed: 1079)).xp;
      final withHook = reward(input('hard', errors: 1, elapsed: 1079, xpBonus: 0.10)).xp;
      expect(withHook, (plain * 1.10).round());
    });

    test('exposes the XP breakdown for the victory screen', () {
      final r = reward(input('hard', errors: 1, elapsed: 1079, firstWin: true));
      expect(r.xpResult.total, 95);
      expect(r.firstWinBonusApplied, isTrue);
      expect(r.perfect, isFalse);
      expect(reward(input('hard')).perfect, isTrue);
      expect(r.xpResult.modifiers.map((m) => m.kind), contains(XpModifierKind.errors));
    });
  });
}
