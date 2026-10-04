import 'dart:convert';

import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_app/features/economy/application/daily_streak_bonus_provider.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime(2026, 6, 10, 12);

/// Starts with a saved streak of [streak] days whose last win was [lastWinDaysAgo]
/// days ago. The milestones are saved as already paid.
Future<ProviderContainer> start(int streak, {int lastWinDaysAgo = 0, int shields = 0}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(Wallet(streakShields: shields).toJson()),
    if (streak > 0)
      'daily_streak': jsonEncode(DailyStreak(
        currentStreak: streak,
        bestStreak: streak,
        lastDailyDate: DateTime(2026, 6, 10 - lastWinDaysAgo, 9),
        claimedMilestones: const {3, 7, 14, 30, 60, 100},
      ).toJson()),
  });
  final c = ProviderContainer(overrides: [streakClockProvider.overrideWithValue(() => _today)]);
  addTearDown(c.dispose);
  await c.read(walletProvider.notifier).ready;
  await c.read(streakProvider.notifier).ready;
  return c;
}

void main() {
  group('dailyStreakBonusProvider', () {
    test('is zero without a streak', () async {
      final c = await start(0);
      final bonus = c.read(dailyStreakBonusProvider);
      expect((bonus.gemFraction, bonus.xpFraction), (0.0, 0.0));
    });

    test('is zero below 7 days', () async {
      final c = await start(6);
      expect(c.read(dailyStreakBonusProvider).gemFraction, 0.0);
    });

    test('7 days: +5 % gems', () async {
      final c = await start(7);
      final bonus = c.read(dailyStreakBonusProvider);
      expect((bonus.gemFraction, bonus.xpFraction), (0.05, 0.0));
    });

    test('14 days: +5 % gems and +10 % XP', () async {
      final c = await start(14);
      final bonus = c.read(dailyStreakBonusProvider);
      expect((bonus.gemFraction, bonus.xpFraction), (0.05, 0.10));
    });

    test('30 days: +10 % gems (replacing the 5 %) and +10 % XP', () async {
      final c = await start(30);
      final bonus = c.read(dailyStreakBonusProvider);
      expect((bonus.gemFraction, bonus.xpFraction), (0.10, 0.10));
    });

    test('a streak that was lost by missing days gives no bonus, even before the next win', () async {
      final c = await start(30, lastWinDaysAgo: 3);
      expect(c.read(streakProvider).currentStreak, 30, reason: 'the stored number is stale');
      expect(c.read(effectiveDailyStreakProvider), 0);
      final bonus = c.read(dailyStreakBonusProvider);
      expect((bonus.gemFraction, bonus.xpFraction), (0.0, 0.0));
    });

    test('a streak the shields will cover keeps its bonus', () async {
      // 2 days missed (last win 3 days ago), 2 shields.
      final c = await start(30, lastWinDaysAgo: 3, shields: 2);
      expect(c.read(effectiveDailyStreakProvider), 30);
      expect(c.read(dailyStreakBonusProvider).gemFraction, 0.10);
    });

    test('yesterday is still alive', () async {
      final c = await start(14, lastWinDaysAgo: 1);
      expect(c.read(dailyStreakBonusProvider).xpFraction, 0.10);
    });

    test('follows the streak when it grows', () async {
      final c = await start(6, lastWinDaysAgo: 1);
      expect(c.read(dailyStreakBonusProvider).gemFraction, 0.0);
      await c.read(streakProvider.notifier).onDailyWin(); // reaches day 7
      expect(c.read(dailyStreakBonusProvider).gemFraction, 0.05);
    });
  });
}
