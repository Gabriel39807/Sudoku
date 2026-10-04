import 'dart:convert';

import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward_calculator.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/data/progression_storage.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a campaign win', () {
    test('records the XP the campaign really credited', () async {
      final (container, notifier) = await startCampaignLevel(1);
      expect(await solveBoard(container, notifier), isTrue);

      final expected = CampaignRewardCalculator.forStars(1, 3);
      final result = notifier.lastCampaignResult!;
      expect(result.paid.xp, expected.xp);
      expect(notifier.lastEarnedXp, expected.xp);
      expect(container.read(playerLevelProvider).totalXp, expected.xp);
      expect(container.read(walletProvider).tokens, expected.tokens);
      await finishCampaignGame(notifier);
    });

    test('does not use the normal reward calculator', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solveBoard(container, notifier);
      expect(notifier.lastReward, isNull);
      await finishCampaignGame(notifier);
    });

    test('does not burn the first win of the day claim', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solveBoard(container, notifier);
      expect(await ProgressionStorage.hasClaimedFirstWinToday(), isFalse);
      await finishCampaignGame(notifier);
    });

    test('a replay records no XP', () async {
      final (container, notifier) = await startCampaignLevel(1);
      await solveBoard(container, notifier);
      await finishCampaignGame(notifier);

      final xpAfterFirst = container.read(playerLevelProvider).totalXp;
      await notifier.initCampaign(1, SudokuVariant.mini4);
      await solveBoard(container, notifier);
      expect(notifier.lastEarnedXp, 0);
      expect(notifier.lastCampaignResult!.paid.isEmpty, isTrue);
      expect(container.read(playerLevelProvider).totalXp, xpAfterFirst);
      expect(container.read(campaignProvider).currentLevel, 2);
      await finishCampaignGame(notifier);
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
      await solveBoard(container, notifier);

      expect(notifier.lastCompletedMissions.map((m) => m.id), ['no_hints']);
      final campaignTokens = CampaignRewardCalculator.forStars(1, 3).tokens;
      expect(container.read(walletProvider).tokens,
          tokensBefore + campaignTokens + noHints.tokensReward);
      expect(container.read(missionsProvider).single.rewardClaimed, isTrue);
      await finishCampaignGame(notifier);
    });
  });
}
