import 'dart:convert';

import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/support/game_harness.dart';

/// The passive bonus of the daily streak reaches the reward of a finished game.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> saveStreak(int days, {required int lastWinDaysAgo}) async {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month, now.day - lastWinDaysAgo, 9);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'daily_streak',
      jsonEncode(DailyStreak(
        currentStreak: days,
        bestStreak: days,
        lastDailyDate: last,
        claimedMilestones: const {3, 7, 14, 30, 60, 100},
      ).toJson()),
    );
  }

  test('a 14-day daily streak adds +10 % XP to a perfect hard game', () async {
    final (container, notifier) = await startGame(blanks: 1);
    await saveStreak(14, lastWinDaysAgo: 0);
    await container.read(streakProvider.notifier).ready;

    final done = notifier.gameOverEvent.first;
    notifier.selectCell(0, 0);
    notifier.inputNumber(gameTestSolution[0]);
    expect(await done, isTrue);

    // 195 without the streak (see game_provider_rewards_test).
    expect(notifier.lastReward!.xp, inInclusiveRange(214, 215));
    await finish(notifier);
  });

  test('a streak lost by missing days adds nothing', () async {
    final (container, notifier) = await startGame(blanks: 1);
    await saveStreak(14, lastWinDaysAgo: 5);
    await container.read(streakProvider.notifier).ready;

    final done = notifier.gameOverEvent.first;
    notifier.selectCell(0, 0);
    notifier.inputNumber(gameTestSolution[0]);
    expect(await done, isTrue);

    expect(notifier.lastReward!.xp, 195);
    await finish(notifier);
  });
}
