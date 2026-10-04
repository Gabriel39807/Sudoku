import 'dart:convert';

import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 6, 10, 15, 30);
DateTime _daysAgo(int n) => DateTime(2026, 6, 10 - n, 8);

DailyStreak _streak(int current, {int? lastWinDaysAgo, Set<int> claimed = const {}}) => DailyStreak(
      currentStreak: current,
      bestStreak: current,
      lastDailyDate: lastWinDaysAgo == null ? null : _daysAgo(lastWinDaysAgo),
      claimedMilestones: claimed,
    );

void main() {
  group('saved data', () {
    test('a streak saved before milestones existed still loads, flagged as untracked', () {
      final json = jsonDecode(jsonEncode({
        'currentStreak': 9,
        'bestStreak': 12,
        'lastDailyDate': '2026-06-09T08:00:00.000',
      })) as Map<String, dynamic>;
      final s = DailyStreak.fromJson(json);
      expect(s.currentStreak, 9);
      expect(s.bestStreak, 12);
      expect(s.lastDailyDate, DateTime(2026, 6, 9, 8));
      expect(s.claimedMilestones, isEmpty);
      expect(s.milestonesTracked, isFalse);
    });

    test('the claimed milestones survive a save and load', () {
      final s = _streak(8, lastWinDaysAgo: 0, claimed: {3, 7});
      final back = DailyStreak.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
      expect(back.claimedMilestones, {3, 7});
      expect(back.milestonesTracked, isTrue);
    });

    test('a brand new streak is tracked and empty', () {
      const s = DailyStreak();
      expect(s.currentStreak, 0);
      expect(s.milestonesTracked, isTrue);
      expect(s.claimedMilestones, isEmpty);
    });
  });

  group('completedOn', () {
    test('is true only when the last win is the given day', () {
      expect(_streak(3, lastWinDaysAgo: 0).completedOn(_today), isTrue);
      expect(_streak(3, lastWinDaysAgo: 1).completedOn(_today), isFalse);
      expect(const DailyStreak().completedOn(_today), isFalse);
    });
  });

  group('effectiveStreak (what the player really has today)', () {
    test('is the stored streak when the player won today or yesterday', () {
      expect(_streak(5, lastWinDaysAgo: 0).effectiveStreak(_today), 5);
      expect(_streak(5, lastWinDaysAgo: 1).effectiveStreak(_today), 5);
    });

    test('is 0 with no win ever', () {
      expect(const DailyStreak().effectiveStreak(_today), 0);
    });

    test('is 0 when days were missed and there are no shields', () {
      expect(_streak(5, lastWinDaysAgo: 2).effectiveStreak(_today), 0);
      expect(_streak(5, lastWinDaysAgo: 9).effectiveStreak(_today, shields: 0), 0);
    });

    test('keeps the streak when the shields cover every missed day', () {
      // Last win 2 days ago = 1 day missed.
      expect(_streak(5, lastWinDaysAgo: 2).effectiveStreak(_today, shields: 1), 5);
      // Last win 4 days ago = 3 days missed.
      expect(_streak(5, lastWinDaysAgo: 4).effectiveStreak(_today, shields: 3), 5);
    });

    test('is 0 when there are fewer shields than missed days', () {
      expect(_streak(5, lastWinDaysAgo: 4).effectiveStreak(_today, shields: 2), 0);
    });

    test('a clock set before the last win does not lose the streak', () {
      final s = DailyStreak(currentStreak: 4, bestStreak: 4, lastDailyDate: DateTime(2026, 6, 12));
      expect(s.effectiveStreak(_today), 4);
    });

    test('counts calendar days across a daylight-saving change', () {
      // 23 hours between local midnights must still be one day.
      final s = DailyStreak(currentStreak: 6, bestStreak: 6, lastDailyDate: DateTime(2026, 3, 28, 23, 59));
      expect(s.effectiveStreak(DateTime(2026, 3, 29, 0, 1)), 6);
      expect(s.effectiveStreak(DateTime(2026, 3, 30, 12)), 0);
    });
  });

  group('resolveWin', () {
    test('the first win ever starts a run at 1', () {
      final r = const DailyStreak().resolveWin(_today, shields: 0);
      expect(r.alreadyCounted, isFalse);
      expect(r.newStreak, 1);
      expect(r.startsNewRun, isTrue);
      expect(r.streakLost, isFalse);
      expect(r.shieldsToConsume, 0);
    });

    test('a second win on the same day changes nothing', () {
      final r = _streak(4, lastWinDaysAgo: 0).resolveWin(_today, shields: 3);
      expect(r.alreadyCounted, isTrue);
    });

    test('a win the day after extends the run without shields', () {
      final r = _streak(4, lastWinDaysAgo: 1).resolveWin(_today, shields: 2);
      expect(r.newStreak, 5);
      expect(r.startsNewRun, isFalse);
      expect(r.shieldsToConsume, 0);
    });

    test('shields cover the missed days and the run continues', () {
      final r = _streak(20, lastWinDaysAgo: 3).resolveWin(_today, shields: 3);
      expect(r.newStreak, 21);
      expect(r.shieldsToConsume, 2);
      expect(r.streakLost, isFalse);
      expect(r.startsNewRun, isFalse);
    });

    test('with fewer shields than missed days the streak is lost and NO shield is spent', () {
      final r = _streak(20, lastWinDaysAgo: 4).resolveWin(_today, shields: 2);
      expect(r.newStreak, 1);
      expect(r.streakLost, isTrue);
      expect(r.startsNewRun, isTrue);
      expect(r.shieldsToConsume, 0);
    });

    test('a clock set before the last win is ignored', () {
      final s = DailyStreak(currentStreak: 4, bestStreak: 4, lastDailyDate: DateTime(2026, 6, 12));
      expect(s.resolveWin(_today, shields: 0).alreadyCounted, isTrue);
    });
  });
}
