import 'dart:convert';

import 'package:flutter_app/core/audio/audio_events.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const gameTestSolution = [
  5, 3, 4, 6, 7, 8, 9, 1, 2, //
  6, 7, 2, 1, 9, 5, 3, 4, 8,
  1, 9, 8, 3, 4, 2, 5, 6, 7,
  8, 5, 9, 7, 6, 1, 4, 2, 3,
  4, 2, 6, 8, 5, 3, 7, 9, 1,
  7, 1, 3, 9, 2, 4, 8, 5, 6,
  9, 6, 1, 5, 3, 7, 2, 8, 4,
  2, 8, 7, 4, 1, 9, 6, 3, 5,
  3, 4, 5, 2, 8, 6, 1, 7, 9,
];

/// Audio plays through a platform plugin that does not exist in unit tests.
class SilentAudio extends AudioService {
  SilentAudio(super.ref);

  @override
  Future<void> play(AudioEvent event) async {}
}

DailyMission _untouchableMission() => DailyMission(
      id: 'complete_expert',
      title: 'Expert Clear',
      description: 'Completa una partida en Expert',
      target: 1,
      difficulty: MissionDifficulty.elite,
    );

/// Starts a 'hard' game (2 free hints) with the first [blanks] cells empty.
Future<(ProviderContainer, GameNotifier)> startGame({
  int blanks = 6,
  int level = 3,
  List<DailyMission>? missions,
  Wallet wallet = const Wallet(),
}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(wallet.toJson()),
    // Level 3 (the default) needs 200 XP, so one game does not level up and the
    // wallet only shows the reward of the game.
    // Missions are seeded so a win does not complete random ones: by default
    // the only mission is one a 'hard' game can never finish.
    'progression_missions': jsonEncode([
      for (final m in missions ?? [_untouchableMission()]) m.toJson(),
    ]),
    'progression_missions_date': DailyMission.todayKey(),
    'progression_level': level,
    'progression_xp': 0,
    'progression_total_xp': 0,
  });
  final container = ProviderContainer(
    overrides: [audioServiceProvider.overrideWith(SilentAudio.new)],
  );
  addTearDown(container.dispose);
  await container.read(walletProvider.notifier).ready;
  final puzzle = [...gameTestSolution];
  for (var i = 0; i < blanks; i++) {
    puzzle[i] = 0;
  }
  final session = GameSession.create(
    boardId: 'test',
    difficulty: 'hard',
    puzzleFlat: puzzle,
    solutionFlat: gameTestSolution,
  );
  final notifier = container.read(gameProvider.notifier);
  await notifier.restoreGame(GameState(session: session));
  return (container, notifier);
}

/// Lets the fire-and-forget work of the notifier (stats, autosave) finish
/// before the container is disposed.
Future<void> finish(GameNotifier notifier) async {
  await pumpEventQueue(times: 50);
  notifier.abandonGame();
  await pumpEventQueue(times: 50);
}

Future<HintResult> hintAt(GameNotifier notifier, int cell) {
  notifier.selectCell(0, cell);
  return notifier.useHint();
}

