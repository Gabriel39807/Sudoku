import 'package:flutter_app/features/challenge/domain/streak_tier.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the flame grows exactly on milestone days', () {
    final milestoneDays = EconomyConfig.dailyStreakMilestones.map((m) => m.days).toSet();
    // Every tier after the first two starts on a milestone day.
    for (final tier in StreakTier.values.where((t) => t.min > 1)) {
      expect(milestoneDays, contains(tier.min), reason: tier.label);
    }
  });

  test('every streak has exactly one tier', () {
    for (var d = 0; d <= 150; d++) {
      expect(StreakTier.values.where((t) => t.contains(d)), hasLength(1), reason: 'day $d');
    }
  });

  test('the tier of a streak', () {
    expect(StreakTier.forStreak(0), StreakTier.extinct);
    expect(StreakTier.forStreak(2), StreakTier.ember);
    expect(StreakTier.forStreak(3), StreakTier.blazing);
    expect(StreakTier.forStreak(7), StreakTier.inferno);
    expect(StreakTier.forStreak(14), StreakTier.legendary);
    expect(StreakTier.forStreak(30), StreakTier.mythic);
    expect(StreakTier.forStreak(100), StreakTier.mythic);
  });
}
