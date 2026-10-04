import 'package:flutter_app/features/campaign/application/adventure_provider.dart';
import 'package:flutter_app/features/settings/application/settings_provider.dart';
import 'package:flutter_app/features/settings/domain/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart' as campaign;
import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  int streakOf(dynamic container) => (container.read(adventureProvider) as AdventureState).perfectStreak.currentStreak;

  group('the perfect-win streak in normal games', () {
    test('a perfect win extends it', () async {
      final (container, notifier) = await startGame(blanks: 1);
      await container.read(adventureProvider.notifier).ready;
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      await done;
      await pumpEventQueue(times: 20);

      expect(streakOf(container), 1);
      final result = notifier.lastPerfectStreak!;
      expect(result.streakBefore, 0);
      expect(result.streakAfter, 1);
      await finish(notifier);
    });

    test('the game is paid with the streak it had before it and then extends it', () async {
      final (container, notifier) = await startGame(blanks: 1);
      final adventure = container.read(adventureProvider.notifier);
      await adventure.ready;
      for (var i = 0; i < 9; i++) {
        await adventure.recordPerfectStreakResult(won: true, perfect: true);
      }
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      await done;
      await pumpEventQueue(times: 20);

      final result = notifier.lastPerfectStreak!;
      expect(result.streakBefore, 9);
      expect(result.gemMultiplierApplied, 1.05);
      expect(result.streakAfter, 10);
      await finish(notifier);
    });

    test('a win with a hint breaks it', () async {
      final (container, notifier) = await startGame(blanks: 2);
      final adventure = container.read(adventureProvider.notifier);
      await adventure.ready;
      await adventure.recordPerfectStreakResult(won: true, perfect: true);
      final done = notifier.gameOverEvent.first;
      await hintAt(notifier, 0);
      notifier.selectCell(0, 1);
      notifier.inputNumber(gameTestSolution[1]);
      await done;
      await pumpEventQueue(times: 20);

      expect(streakOf(container), 0);
      expect(notifier.lastPerfectStreak!.broken, isTrue);
      await finish(notifier);
    });

    test('a loss breaks it and keeps the best', () async {
      final (container, notifier) = await startGame(blanks: 2);
      final adventure = container.read(adventureProvider.notifier);
      await adventure.ready;
      await adventure.recordPerfectStreakResult(won: true, perfect: true);
      await adventure.recordPerfectStreakResult(won: true, perfect: true);
      await pumpEventQueue();
      await container.read(settingsProvider.notifier).setAssistMode(AssistMode.extreme);

      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0] % 9 + 1); // a wrong digit
      expect(await done, isFalse);
      await pumpEventQueue(times: 20);

      final streak = container.read(adventureProvider).perfectStreak;
      expect(streak.currentStreak, 0);
      expect(streak.bestStreak, 2);
      await finish(notifier);
    });
  });

  group('the perfect-win streak in the campaign', () {
    test('a campaign win does not touch it', () async {
      final (container, notifier) = await campaign.startCampaignLevel(1);
      final adventure = container.read(adventureProvider.notifier);
      await adventure.ready;
      await adventure.recordPerfectStreakResult(won: true, perfect: true);
      expect(await campaign.solveBoard(container, notifier), isTrue);
      await pumpEventQueue(times: 20);

      expect(streakOf(container), 1);
      expect(notifier.lastPerfectStreak, isNull);
      await campaign.finishCampaignGame(notifier);
    });
  });
}
