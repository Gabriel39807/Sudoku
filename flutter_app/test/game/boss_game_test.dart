import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level_rules.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';

/// Enters a digit that is not the solution in the first empty cell. Returns the
/// cell index.
int enterWrongDigit(ProviderContainer container, GameNotifier notifier) {
  final session = container.read(gameProvider).session!;
  final idx = emptyCells(container).first;
  final size = session.config.boardSize;
  notifier.selectCell(idx ~/ size, idx % size);
  notifier.inputNumber(session.solution[idx] % session.config.digits + 1);
  return idx;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GameState stateOf(ProviderContainer c) => c.read(gameProvider);

  group('rules reach the game', () {
    test('a boss level exposes its rules in the state', () async {
      final (container, notifier) = await startCampaignLevel(275);
      final rules = stateOf(container).rules!;
      expect(rules.isBoss, isTrue);
      expect(rules.timeLimitSeconds, CampaignLevelRules.forLevel(275).timeLimitSeconds);
      await finishCampaignGame(notifier);
    });

    test('restoring a saved boss game derives the rules again', () async {
      final (container, notifier) = await startCampaignLevel(275);
      // A correct move writes the autosave.
      final session = stateOf(container).session!;
      final idx = emptyCells(container).first;
      notifier.selectCell(idx ~/ 9, idx % 9);
      notifier.inputNumber(session.solution[idx]);
      await pumpEventQueue(times: 40);

      await notifier.restoreCampaign();
      expect(stateOf(container).rules!.timeLimitSeconds, CampaignLevelRules.forLevel(275).timeLimitSeconds);
      expect(stateOf(container).rules!.isBoss, isTrue);
      await finishCampaignGame(notifier);
    });
  });

  group('perfect boss (level 250)', () {
    test('the first mistake is the defeat, with no rewards', () async {
      final (container, notifier) = await startCampaignLevel(250);
      final done = notifier.gameOverEvent.first;
      enterWrongDigit(container, notifier);
      expect(await done, isFalse);

      expect(stateOf(container).status, GameStatus.lost);
      expect(stateOf(container).defeatReason, DefeatReason.mistakes);
      expect(container.read(walletProvider).tokens, 0);
      expect(container.read(playerLevelProvider).totalXp, 0);
      expect(container.read(campaignProvider).isCompleted(250), isFalse);
      await finishCampaignGame(notifier);
    });

    test('a clean game wins with three stars', () async {
      final (container, notifier) = await startCampaignLevel(250);
      expect(await solveBoard(container, notifier), isTrue);
      expect(notifier.lastCampaignResult!.stars, 3);
      await finishCampaignGame(notifier);
    });
  });

  group('normal levels keep their mistake limits', () {
    test('level 30 survives two mistakes and loses on the third', () async {
      final (container, notifier) = await startCampaignLevel(30);
      enterWrongDigit(container, notifier);
      enterWrongDigit(container, notifier);
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).errors, 2);
      final done = notifier.gameOverEvent.first;
      enterWrongDigit(container, notifier);
      expect(await done, isFalse);
      await finishCampaignGame(notifier);
    });
  });

  group('time attack boss (level 275)', () {
    test('running out of time is a defeat with its own reason', () async {
      final (container, notifier) = await startCampaignLevel(275);
      final limit = stateOf(container).rules!.timeLimitSeconds!;
      final done = notifier.gameOverEvent.first;
      notifier.advanceClock(Duration(seconds: limit - 1));
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).countdownRemaining, 1);
      notifier.advanceClock(const Duration(seconds: 1));
      expect(await done, isFalse);
      expect(stateOf(container).status, GameStatus.lost);
      expect(stateOf(container).defeatReason, DefeatReason.timeUp);
      expect(container.read(campaignProvider).isCompleted(275), isFalse);
      await finishCampaignGame(notifier);
    });

    test('a level without a countdown never times out', () async {
      final (container, notifier) = await startCampaignLevel(30);
      notifier.advanceClock(const Duration(hours: 2));
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).countdownRemaining, isNull);
      await finishCampaignGame(notifier);
    });

    test('freezing the clock stops the countdown for the frozen time only', () async {
      final (container, notifier) = await startCampaignLevel(275);
      notifier.freezeClock(const Duration(seconds: 60));
      notifier.advanceClock(const Duration(seconds: 90));
      // 60 s frozen, 30 s counted.
      expect(stateOf(container).elapsedSeconds, 30);
      expect(stateOf(container).freezeMs, 0);
      await finishCampaignGame(notifier);
    });
  });

  group('no help boss (level 300)', () {
    test('pencil notes cannot be switched on', () async {
      final (container, notifier) = await startCampaignLevel(300);
      notifier.togglePencil();
      expect(stateOf(container).pencilMode, isFalse);
      await finishCampaignGame(notifier);
    });

    test('advanced notes are refused and no consumable is spent', () async {
      final (container, notifier) = await startCampaignLevel(300);
      await container.read(walletProvider.notifier).addAdvancedNotes(3);
      final before = container.read(walletProvider).advancedNoteConsumables;
      expect(await notifier.toggleAdvancedNotes(), isFalse);
      expect(stateOf(container).advancedNotesEnabled, isFalse);
      expect(container.read(walletProvider).advancedNoteConsumables, before);
      await finishCampaignGame(notifier);
    });

    test('hints are refused', () async {
      final (container, notifier) = await startCampaignLevel(300);
      await container.read(walletProvider.notifier).addHints(3);
      final before = container.read(walletProvider).hintConsumables;
      final idx = emptyCells(container).first;
      notifier.selectCell(idx ~/ 9, idx % 9);
      expect(await notifier.useHint(), HintResult.ignored);
      expect(container.read(walletProvider).hintConsumables, before);
      await finishCampaignGame(notifier);
    });

    test('a normal level keeps pencil notes', () async {
      final (container, notifier) = await startCampaignLevel(30);
      notifier.togglePencil();
      expect(stateOf(container).pencilMode, isTrue);
      await finishCampaignGame(notifier);
    });
  });

  group('hooks for the consumables', () {
    test('an error shield absorbs a mistake that would end a perfect boss', () async {
      final (container, notifier) = await startCampaignLevel(250);
      notifier.addMistakeShield();
      enterWrongDigit(container, notifier);
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).errors, 0);
      expect(stateOf(container).mistakeShields, 0);

      final done = notifier.gameOverEvent.first;
      enterWrongDigit(container, notifier);
      expect(await done, isFalse);
      await finishCampaignGame(notifier);
    });

    test('revive after a mistake defeat plays on with one mistake less', () async {
      final (container, notifier) = await startCampaignLevel(250);
      enterWrongDigit(container, notifier);
      expect(stateOf(container).status, GameStatus.lost);

      expect(notifier.revive(), isTrue);
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).errors, 0);
      expect(stateOf(container).defeatReason, isNull);
      await finishCampaignGame(notifier);
    });

    test('revive after a time out gives extra time', () async {
      final (container, notifier) = await startCampaignLevel(275);
      final limit = stateOf(container).rules!.timeLimitSeconds!;
      notifier.advanceClock(Duration(seconds: limit));
      expect(stateOf(container).status, GameStatus.lost);

      expect(notifier.revive(), isTrue);
      expect(stateOf(container).status, GameStatus.playing);
      expect(stateOf(container).countdownRemaining, EconomyConfig.reviveExtraSeconds);
      await finishCampaignGame(notifier);
    });

    test('revive does nothing while the game is being played', () async {
      final (container, notifier) = await startCampaignLevel(250);
      expect(notifier.revive(), isFalse);
      await finishCampaignGame(notifier);
    });
  });

  test('a wallet is untouched by a boss defeat', () async {
    final (container, notifier) = await startCampaignLevel(250);
    await container.read(walletProvider.notifier).addGems(5);
    final done = notifier.gameOverEvent.first;
    enterWrongDigit(container, notifier);
    await done;
    expect(container.read(walletProvider).gems, 5);
    expect(container.read(walletProvider).tokens, 0);
    await finishCampaignGame(notifier);
  });
}
