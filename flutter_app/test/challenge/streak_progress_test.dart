import 'package:flutter_app/features/challenge/domain/streak_progress.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StreakProgress', () {
    test('with no streak the next milestone is day 3, from zero', () {
      final p = StreakProgress.of(0);
      expect(p.next!.days, 3);
      expect(p.previousDays, 0);
      expect(p.daysToNext, 3);
      expect(p.fraction, 0.0);
    });

    test('between milestones it measures the way from the last to the next', () {
      final p = StreakProgress.of(5);
      expect(p.previousDays, 3);
      expect(p.next!.days, 7);
      expect(p.daysToNext, 2);
      expect(p.fraction, 0.5);
    });

    test('on a milestone day the next one is the following', () {
      final p = StreakProgress.of(7);
      expect(p.previousDays, 7);
      expect(p.next!.days, 14);
      expect(p.daysToNext, 7);
      expect(p.fraction, 0.0);
    });

    test('after the last milestone there is no next one and the bar is full', () {
      final p = StreakProgress.of(100);
      expect(p.next, isNull);
      expect(p.daysToNext, 0);
      expect(p.fraction, 1.0);
      expect(StreakProgress.of(250).next, isNull);
    });

    test('each milestone is claimed, the next one, or still locked', () {
      final p = StreakProgress.of(8);
      final status = {for (final m in EconomyConfig.dailyStreakMilestones) m.days: p.statusOf(m)};
      expect(status, {
        3: MilestoneStatus.claimed,
        7: MilestoneStatus.claimed,
        14: MilestoneStatus.next,
        30: MilestoneStatus.locked,
        60: MilestoneStatus.locked,
        100: MilestoneStatus.locked,
      });
    });

    test('with no streak the first milestone is the next and the rest are locked', () {
      final p = StreakProgress.of(0);
      expect(p.statusOf(EconomyConfig.dailyStreakMilestones.first), MilestoneStatus.next);
      expect(p.statusOf(EconomyConfig.dailyStreakMilestones.last), MilestoneStatus.locked);
    });

    test('the passive bonuses follow the streak', () {
      expect(StreakProgress.of(6).gemBonus, 0.0);
      expect(StreakProgress.of(7).gemBonus, 0.05);
      expect(StreakProgress.of(14).xpBonus, 0.10);
      expect(StreakProgress.of(30).gemBonus, 0.10);
    });

    test('the bonus the player gets next is the first milestone that raises one', () {
      expect(StreakProgress.of(0).nextBonusMilestone!.days, 7);
      expect(StreakProgress.of(7).nextBonusMilestone!.days, 14);
      expect(StreakProgress.of(14).nextBonusMilestone!.days, 30);
      expect(StreakProgress.of(30).nextBonusMilestone, isNull);
    });
  });
}
