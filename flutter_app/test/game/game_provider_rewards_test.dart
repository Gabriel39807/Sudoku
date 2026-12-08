import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/settings/application/settings_provider.dart';
import 'package:flutter_app/features/settings/domain/settings_model.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('winning pays the reward of the calculator', () {
    test('a perfect hard game credits gems, tokens and XP once', () async {
      final (container, notifier) = await startGame(blanks: 1);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      expect(reward.perfect, isTrue);
      expect(reward.tokens, 5); // hard 4 + 1 perfect
      expect(reward.gems, inInclusiveRange(52, 54)); // 10-12 + 20 % + first win of the day
      expect(reward.xp, 195); // 100 * (1 + .30 + .20) * 1.30 (first win of the day)
      expect(notifier.lastEarnedXp, reward.xp);

      final wallet = container.read(walletProvider);
      expect(wallet.gems, reward.gems);
      expect(wallet.tokens, reward.tokens);
      await finish(notifier);
    });

    test('a game with a hint is not perfect and pays no bonus token', () async {
      final (container, notifier) = await startGame(blanks: 2);
      final done = notifier.gameOverEvent.first;
      await hintAt(notifier, 0);
      notifier.selectCell(0, 1);
      notifier.inputNumber(gameTestSolution[1]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      expect(reward.perfect, isFalse);
      expect(reward.tokens, 4);
      expect(container.read(walletProvider).tokens, 4);
      await finish(notifier);
    });

    test('a win that levels up pays the level and queues an overlay with the real rewards', () async {
      final (container, notifier) = await startGame(blanks: 1, level: 1);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      final wallet = container.read(walletProvider);
      // Level 2 pays 10 gems and 10 tokens on top of the game.
      expect(wallet.gems, reward.gems + 10);
      expect(wallet.tokens, reward.tokens + 10);

      final queued = container.read(rewardQueueProvider).map((i) => i.reward).toList();
      final levelUp = queued.singleWhere((r) => r.type == RewardType.levelUp);
      expect(levelUp.metadata!['level'], 2);
      expect(levelUp.metadata!['lines'], ['+10 gemas', '+10 fichas', ...LookUnlocks.announcementsAt(2)]);
      await finish(notifier);
    });
  });

  group('winning pays the daily missions it completes', () {
    test('a perfect game completes the missions once and lists them for the victory screen', () async {
      final noHints = DailyMission(
        id: 'no_hints',
        title: 'Sin Ayuda',
        description: 'Completa una partida sin usar pistas',
        target: 1,
        difficulty: MissionDifficulty.medium,
      );
      final (container, notifier) = await startGame(blanks: 1, level: 6, missions: [noHints]);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      final wallet = container.read(walletProvider);
      // The game plus the mission: 8 tokens and its gems.
      expect(wallet.tokens, reward.tokens + 8);
      expect(wallet.gems, reward.gems + noHints.gemsReward);
      expect(notifier.lastCompletedMissions.map((m) => m.id), ['no_hints']);
      expect(container.read(missionsProvider).single.rewardClaimed, isTrue);
      await finish(notifier);
    });
  });

  group('what the game counts', () {
    test('the first win unlocks its achievement in that same game', () async {
      final (container, notifier) = await startGame(blanks: 1);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      expect(await done, isTrue);

      expect(container.read(achievementsProvider)['wins_1']!.unlocked, isTrue);
      await finish(notifier);
    });

    test('the mistake that loses the game counts against the accuracy', () async {
      final (container, notifier) = await startGame(blanks: 1);
      // Extreme: one life, so the first mistake is the fatal one.
      await container.read(settingsProvider.notifier).setAssistMode(AssistMode.extreme);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[1]);
      expect(await done, isFalse);

      final state = container.read(gameProvider);
      expect(state.totalMoves, 1);
      expect(state.correctMoves, 0);
      await finish(notifier);
    });
  });
}
