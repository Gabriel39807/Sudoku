import 'package:flutter_app/features/notifications/domain/notification_plan.dart';
import 'package:flutter_test/flutter_test.dart';

PlannedNotification? _of(List<PlannedNotification> plan, NoticeKind kind) {
  for (final item in plan) {
    if (item.kind == kind) return item;
  }
  return null;
}

List<PlannedNotification> _plan(
  DateTime now, {
  bool freeSpinUsed = false,
  int streak = 0,
  bool wonToday = false,
  NoticeChoices choices = const NoticeChoices(),
}) =>
    planNotifications(
      now: now,
      freeSpinUsedToday: freeSpinUsed,
      streakDays: streak,
      wonToday: wonToday,
      choices: choices,
    );

void main() {
  final morning = DateTime(2026, 12, 5, 9, 30);
  final afternoon = DateTime(2026, 12, 5, 15);
  final evening = DateTime(2026, 12, 5, 21);

  group('free spin', () {
    test('after using it, tomorrow at 10:00', () {
      final item = _of(_plan(afternoon, freeSpinUsed: true), NoticeKind.freeSpin);
      expect(item?.at, DateTime(2026, 12, 6, 10));
    });

    test('while it is still waiting, no reminder', () {
      expect(_of(_plan(afternoon), NoticeKind.freeSpin), isNull);
    });
  });

  group('daily challenge', () {
    test('before noon and no win yet: today at 12:00', () {
      expect(_of(_plan(morning), NoticeKind.dailyChallenge)?.at, DateTime(2026, 12, 5, 12));
    });

    test('after noon: tomorrow at 12:00', () {
      expect(_of(_plan(afternoon), NoticeKind.dailyChallenge)?.at, DateTime(2026, 12, 6, 12));
    });

    test('already won today: not today, tomorrow', () {
      expect(_of(_plan(morning, wonToday: true), NoticeKind.dailyChallenge)?.at, DateTime(2026, 12, 6, 12));
    });
  });

  group('streak at risk', () {
    test('a streak of 3 and no win by 18:00: today at 20:00', () {
      final now = DateTime(2026, 12, 5, 18);
      expect(_of(_plan(now, streak: 3), NoticeKind.streakRisk)?.at, DateTime(2026, 12, 5, 20));
    });

    test('too late today: nothing to warn about', () {
      expect(_of(_plan(evening, streak: 3), NoticeKind.streakRisk), isNull);
    });

    test('after winning, the warning waits for tomorrow evening', () {
      expect(_of(_plan(afternoon, streak: 3, wonToday: true), NoticeKind.streakRisk)?.at, DateTime(2026, 12, 6, 20));
    });

    test('a short streak is not worth a warning', () {
      expect(_of(_plan(afternoon, streak: 1), NoticeKind.streakRisk), isNull);
      expect(_of(_plan(afternoon, streak: 0), NoticeKind.streakRisk), isNull);
    });
  });

  group('choices', () {
    test('everything off gives nothing', () {
      final plan = _plan(morning,
          freeSpinUsed: true, streak: 5, choices: const NoticeChoices(enabled: false));
      expect(plan, isEmpty);
    });

    test('each notice can be turned off alone', () {
      final all = _plan(DateTime(2026, 12, 5, 8), freeSpinUsed: true, streak: 5);
      expect(all.map((n) => n.kind).toSet(), {NoticeKind.freeSpin, NoticeKind.dailyChallenge, NoticeKind.streakRisk});

      final noSpin = _plan(DateTime(2026, 12, 5, 8),
          freeSpinUsed: true, streak: 5, choices: const NoticeChoices(freeSpin: false));
      expect(_of(noSpin, NoticeKind.freeSpin), isNull);
      expect(_of(noSpin, NoticeKind.dailyChallenge), isNotNull);
    });
  });

  test('never more than two a day, and the streak wins a tie', () {
    // Won at 15:00: spin, daily and streak all land on tomorrow.
    final plan = _plan(afternoon, freeSpinUsed: true, streak: 4, wonToday: true);
    final tomorrow = plan.where((n) => n.at.day == 6).toList();
    expect(tomorrow, hasLength(2));
    expect(tomorrow.map((n) => n.kind), containsAll([NoticeKind.streakRisk, NoticeKind.freeSpin]));
    expect(_of(plan, NoticeKind.dailyChallenge), isNull);
  });

  test('everything planned is in the future and sorted', () {
    final plan = _plan(afternoon, freeSpinUsed: true, streak: 4, wonToday: true);
    expect(plan.every((n) => n.at.isAfter(afternoon)), isTrue);
    final times = plan.map((n) => n.at).toList();
    expect(times, [...times]..sort());
  });
}
