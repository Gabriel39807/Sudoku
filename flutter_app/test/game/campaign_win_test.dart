import 'dart:convert';

import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward_calculator.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/data/progression_storage.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';

/// Starts a campaign level on its real board and returns the notifier.
Future<(ProviderContainer, GameNotifier)> startCampaignLevel(
  int level, {
  Map<String, Object> extraPrefs = const {},
}) async {
  final container = await campaignContainer(extraPrefs: extraPrefs);
  addTearDown(container.dispose);
  final notifier = container.read(gameProvider.notifier);
  await notifier.initCampaign(level, CampaignStage.fromLevel(level).variant);
  return (container, notifier);
}

List<int> _emptyCells(ProviderContainer container) {
  final session = container.read(gameProvider).session!;
  return [
    for (var i = 0; i < session.currentBoard.length; i++)
      if (session.currentBoard[i] == 0) i,
  ];
}

/// Fills every empty cell with the solution; resolves when the game ends.
Future<bool> solve(ProviderContainer container, GameNotifier notifier) async {
  final session = container.read(gameProvider).session!;
  final size = session.config.boardSize;
  final done = notifier.gameOverEvent.first;
  for (final idx in _emptyCells(container)) {
    notifier.selectCell(idx ~/ size, idx % size);
    notifier.inputNumber(session.solution[idx]);
  }
  return done;
}

Future<void> finishCampaign(GameNotifier notifier) async {
  await pumpEventQueue(times: 80);
  notifier.abandonGame();
  await pumpEventQueue(times: 80);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a campaign win', () {
    test('records the XP the campaign really credited', () async {
      final (container, notifier) = await startCampaignLevel(1);
      expect(await solve(container, notifier), isTrue);

      final expected = CampaignRewardCalculator.forStars(1, 3);
      final result = notifier.lastCampaignResult!;
      expect(result.paid.xp, expected.xp);
      expect(notifier.lastEarnedXp, expected.xp);
      expect(container.read(playerLevelProvider).totalXp, expected.xp);
      expect(container.read(walletProvider).tokens, expected.tokens);
      await finishCampaign(notifier);
    });

    test('does not use the normal reward calculator', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solve(container, notifier);
      expect(notifier.lastReward, isNull);
      await finishCampaign(notifier);
    });

    test('does not burn the first win of the day claim', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solve(container, notifier);
      expect(await ProgressionStorage.hasClaimedFirstWinToday(), isFalse);
      await finishCampaign(notifier);
    });

    test('a replay records no XP', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solve(container, notifier);
      await finishCampaign(notifier);

      final xpAfterFirst = container.read(playerLevelProvider).totalXp;
      await notifier.initCampaign(1, SudokuVariant.mini4);
      await solve(container, notifier);
      expect(notifier.lastEarnedXp, 0);
      expect(notifier.lastCampaignResult!.paid.isEmpty, isTrue);
      expect(container.read(playerLevelProvider).totalXp, xpAfterFirst);
      expect(container.read(campaignProvider).currentLevel, 2);
      await finishCampaign(notifier);
    });
  });

  group('a campaign win counts for the daily missions', () {
    test('generic missions advance and pay once', () async {
      final noHints = DailyMission(
        id: 'no_hints',
        title: 'Sin Ayuda',
        description: 'Completa una partida sin usar pistas',
        target: 1,
        difficulty: MissionDifficulty.medium,
      );
      final (container, notifier) = await startCampaignLevel(1, extraPrefs: {
        'progression_missions': jsonEncode([noHints.toJson()]),
      });
      final tokensBefore = container.read(walletProvider).tokens;
      await solve(container, notifier);

      expect(notifier.lastCompletedMissions.map((m) => m.id), ['no_hints']);
      final campaignTokens = CampaignRewardCalculator.forStars(1, 3).tokens;
      expect(container.read(walletProvider).tokens,
          tokensBefore + campaignTokens + noHints.tokensReward);
      expect(container.read(missionsProvider).single.rewardClaimed, isTrue);
      await finishCampaign(notifier);
    });
  });
}
