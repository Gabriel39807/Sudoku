import 'dart:convert';

import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/data/progression_storage.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_app/features/progression/domain/player_level.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DailyMission mission(
  String id,
  MissionDifficulty difficulty, {
  int target = 1,
  int progress = 0,
  bool completed = false,
  bool claimed = false,
}) =>
    DailyMission(
      id: id,
      title: id,
      description: id,
      target: target,
      difficulty: difficulty,
      progress: progress,
      completed: completed,
      rewardClaimed: claimed,
    );

/// Saves [missions] as today's missions, with the player at level 3 (200 XP to
/// the next level, so mission XP does not level up) and an empty wallet.
Future<ProviderContainer> start(List<DailyMission> missions, {bool wait = true}) async {
  SharedPreferences.setMockInitialValues({
    'progression_missions': jsonEncode([for (final m in missions) m.toJson()]),
    'progression_missions_date': DailyMission.todayKey(),
    'progression_level': 3,
    'progression_xp': 0,
    'progression_total_xp': 0,
  });
  final c = ProviderContainer();
  addTearDown(c.dispose);
  if (wait) {
    await c.read(missionsProvider.notifier).ready;
    await c.read(walletProvider.notifier).ready;
  }
  return c;
}

Future<void> pause() => pumpEventQueue(times: 50);

void main() {
  test('completing a mission pays its gems, tokens and XP', () async {
    final m = mission('no_hints', MissionDifficulty.medium);
    final c = await start([m]);
    final result = await c.read(missionsProvider.notifier).updateProgress('no_hints', 1);

    final wallet = c.read(walletProvider);
    expect(wallet.gems, m.gemsReward);
    expect(wallet.tokens, 8);
    expect(c.read(playerLevelProvider).totalXp, m.xpReward);
    expect(result.completed.map((x) => x.id), ['no_hints']);
    expect((result.gems, result.tokens, result.xp), (m.gemsReward, 8, m.xpReward));
  });

  test('the rewards are paid once: more progress, a reload or a restart do not pay again', () async {
    final m = mission('no_hints', MissionDifficulty.medium);
    final c = await start([m]);
    final notifier = c.read(missionsProvider.notifier);
    await notifier.updateProgress('no_hints', 1);
    await notifier.updateProgress('no_hints', 1);
    await notifier.reload();
    await notifier.updateProgress('no_hints', 1);
    expect(c.read(walletProvider).tokens, 8);

    // A new session reads the saved missions: still paid, not paid again.
    final again = ProviderContainer();
    addTearDown(again.dispose);
    await again.read(missionsProvider.notifier).ready;
    await again.read(walletProvider.notifier).ready;
    await pause();
    expect(again.read(walletProvider).tokens, 8);
    expect(again.read(missionsProvider).single.rewardClaimed, isTrue);
  });

  test('progress that does not complete the mission pays nothing', () async {
    final c = await start([mission('play_three', MissionDifficulty.easy, target: 3)]);
    final result = await c.read(missionsProvider.notifier).updateProgress('play_three', 1);
    expect(result.completed, isEmpty);
    expect(c.read(walletProvider).gems, 0);
    expect(c.read(walletProvider).tokens, 0);
    expect(c.read(missionsProvider).single.progress, 1);
  });

  test('the rewards of a mission do not change between updates', () async {
    final m = mission('play_three', MissionDifficulty.easy, target: 3);
    final c = await start([m]);
    final notifier = c.read(missionsProvider.notifier);
    await notifier.updateProgress('play_three', 1);
    await notifier.updateProgress('play_three', 1);
    final now = c.read(missionsProvider).single;
    expect((now.xpReward, now.gemsReward, now.tokensReward), (m.xpReward, m.gemsReward, m.tokensReward));
  });

  test('an update right after startup waits for the missions to load', () async {
    final m = mission('no_hints', MissionDifficulty.medium);
    final c = await start([m], wait: false);
    // No waiting for the load: the first win of a session must not be lost.
    final result = await c.read(missionsProvider.notifier).updateProgress('no_hints', 1);
    expect(result.completed.map((x) => x.id), ['no_hints']);
    expect(c.read(missionsProvider).single.completed, isTrue);
    expect(c.read(walletProvider).tokens, 8);
  });

  test('several missions finished by one game are paid together', () async {
    final a = mission('no_hints', MissionDifficulty.medium);
    final b = mission('zero_errors', MissionDifficulty.hard);
    final c = await start([a, b]);
    final result = await c.read(missionsProvider.notifier).updateProgressBatch({
      'no_hints': 1,
      'zero_errors': 1,
      'complete_expert': 1, // not one of today's missions: ignored
    });
    expect(result.completed.map((x) => x.id), ['no_hints', 'zero_errors']);
    final wallet = c.read(walletProvider);
    expect(wallet.tokens, 8 + 12);
    expect(wallet.gems, a.gemsReward + b.gemsReward);
    expect(c.read(playerLevelProvider).totalXp, a.xpReward + b.xpReward);
    expect(result.levelsGained, 0);
  });

  test('a mission completed before rewards were paid is paid once at load', () async {
    final done = mission('no_hints', MissionDifficulty.medium, progress: 1, completed: true);
    final c = await start([done]);
    await pause();
    expect(c.read(walletProvider).tokens, 8);
    expect(c.read(walletProvider).gems, done.gemsReward);

    final again = ProviderContainer();
    addTearDown(again.dispose);
    await again.read(missionsProvider.notifier).ready;
    await again.read(walletProvider.notifier).ready;
    await pause();
    expect(again.read(walletProvider).tokens, 8);
  });

  test('mission XP can level the player up and the result says so', () async {
    final m = mission('complete_expert', MissionDifficulty.elite);
    final c = await start([m]);
    // Put the player right under the next level.
    await ProgressionStorage.savePlayerLevel(const PlayerLevel(level: 3, currentXp: 199, totalXp: 199));
    await c.read(playerLevelProvider.notifier).reload();
    final result = await c.read(missionsProvider.notifier).updateProgress('complete_expert', 1);
    expect(result.levelsGained, 1);
    expect(c.read(playerLevelProvider).level, 4);
    // Level 4 pays 10 gems and 10 tokens on top of the mission (20 tokens).
    expect(c.read(walletProvider).tokens, 20 + 10);
  });
}
