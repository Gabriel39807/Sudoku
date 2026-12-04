import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_star_rules.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/game_reward_calculator.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_app/features/progression/domain/progression_curve.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

import '../campaign/support/campaign_harness.dart';
import 'boss_game_test.dart' show enterWrongDigit;
import 'support/game_harness.dart' as game9;

GameReward reward({bool assisted = false, bool frozen = false, String? xpDifficulty, String difficulty = 'easy'}) =>
    GameRewardCalculator.compute(
      GameRewardInput(
        difficulty: difficulty,
        xpDifficulty: xpDifficulty,
        errors: 0,
        hints: 0,
        autoCompleted: false,
        elapsedSeconds: 10,
        maxCombo: 0,
        assisted: assisted,
        timeFrozen: frozen,
      ),
      Random(1),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the level curve grows steadily and stops at 4000', () {
    expect(
      [10, 11, 25, 30, 31, 50, 100, 200].map(ProgressionCurve.xpForLevel),
      [830, 910, 2030, 2430, 2460, 3030, 4000, 4000],
    );
  });

  test('campaign worlds pay the agreed average XP', () {
    int average(int level) {
      final range = CampaignStage.fromLevel(level);
      return switch (range) {
        CampaignStage.miniSudoku => (EconomyConfig.campaignMiniSudoku.xp.min + EconomyConfig.campaignMiniSudoku.xp.max) ~/ 2,
        CampaignStage.intermediate => (EconomyConfig.campaignIntermediate.xp.min + EconomyConfig.campaignIntermediate.xp.max) ~/ 2,
        CampaignStage.advanced => (EconomyConfig.campaignAdvanced.xp.min + EconomyConfig.campaignAdvanced.xp.max) ~/ 2,
        _ => (EconomyConfig.campaignAssisted.xp.min + EconomyConfig.campaignAssisted.xp.max) ~/ 2,
      };
    }

    expect([1, 60, 130, 230].map(average), [40, 60, 85, 120]);
  });

  test('shield or revive cost the clean bonus, freeze costs the speed bonus', () {
    expect(reward().xp, 60); // 40 x (1 + 0.30 + 0.20)
    expect(reward(assisted: true).xp, 48);
    expect(reward(assisted: true).perfect, isFalse);
    expect(reward(frozen: true).xp, 52);
  });

  test('the daily challenge pays XP by the difficulty of its board', () {
    expect(
      reward(difficulty: 'daily', xpDifficulty: 'hard').xpResult.base,
      EconomyConfig.xpBaseByDifficulty['hard'],
    );
  });

  test('help caps the stars', () {
    int stars({bool revived = false, bool shield = false, bool hint = false, bool frozen = false}) =>
        CampaignStarRules.compute(
          level: 10,
          timeSeconds: 5,
          mistakes: 0,
          aids: RunAids(revived: revived, shield: shield, hint: hint, frozen: frozen),
        );
    expect(stars(), 3);
    expect(stars(shield: true), 2);
    expect(stars(hint: true), 2);
    expect(stars(frozen: true), 2);
    expect(stars(revived: true), 1);
  });

  test('one shield, two freezes and one revive per game', () async {
    final (c, game) = await startCampaignLevel(275);
    final wallet = c.read(walletProvider.notifier);
    await wallet.addConsumable(ConsumableType.errorShield, 3);
    await wallet.addConsumable(ConsumableType.timeFreeze, 3);
    await wallet.addConsumable(ConsumableType.revive, 3);

    expect(await game.useErrorShield(), isTrue);
    enterWrongDigit(c, game); // spends the shield
    expect(await game.useErrorShield(), isFalse);

    for (final expected in [true, true, false]) {
      expect(await game.useTimeFreeze(), expected);
      game.advanceClock(const Duration(seconds: 61));
    }

    game.advanceClock(const Duration(hours: 1));
    expect(await game.useRevive(), isTrue);
    game.advanceClock(const Duration(hours: 1));
    expect(c.read(gameProvider).status, GameStatus.lost);
    expect(await game.useRevive(), isFalse);
    await finishCampaignGame(game);
  });

  group('hints', () {
    // A 'hard' game gives 2 free hints.
    test('after the free hints only 3 bought ones are allowed', () async {
      final (c, game) = await game9.startGame(blanks: 8, wallet: const Wallet(hintConsumables: 5));
      final results = [for (var i = 0; i < 6; i++) await game9.hintAt(game, i)];
      expect(results.take(5), everyElement(HintResult.applied));
      expect(results.last, HintResult.limitReached);
      expect(c.read(walletProvider).hintConsumables, 2);
      await game9.finish(game);
    });

    test('a bought hint is not spent on a filled cell', () async {
      final (c, game) = await game9.startGame(blanks: 6, wallet: const Wallet(hintConsumables: 1));
      await game9.hintAt(game, 0);
      await game9.hintAt(game, 1);
      expect(await game9.hintAt(game, 8), HintResult.ignored);
      expect(c.read(walletProvider).hintConsumables, 1);
      await game9.finish(game);
    });
  });

  test('campaign levels start with 3 hints unless the boss forbids them', () async {
    for (final (level, free) in [(5, EconomyConfig.campaignFreeHints), (30, EconomyConfig.campaignFreeHints), (300, 0)]) {
      final (c, game) = await startCampaignLevel(level);
      expect(c.read(gameProvider).remainingHints, free, reason: 'level $level');
      await finishCampaignGame(game);
    }
  });
}
