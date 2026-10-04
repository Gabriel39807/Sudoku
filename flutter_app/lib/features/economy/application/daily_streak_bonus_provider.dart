import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../challenge/application/streak_provider.dart';
import '../domain/daily_streak_bonus.dart';
import '../domain/economy_config.dart';

/// The per-game bonus of the daily streak (spec 5.1), read from the streak the
/// player really has today: once days were missed that the shields cannot
/// cover, the bonus is gone even before the next win refreshes the stored
/// number. `GameNotifier` feeds the fractions to the reward calculator.
///
/// The best milestone reached wins, they do not add up: from 30 days the 10 % of
/// gems replaces the 5 % of day 7.
final dailyStreakBonusProvider = Provider<DailyStreakBonus>((ref) {
  // Watching the streak keeps it loaded and refreshes the bonus when it changes.
  ref.watch(streakProvider);
  final days = ref.watch(effectiveDailyStreakProvider);
  return DailyStreakBonus(
    gemFraction: EconomyConfig.dailyStreakGemBonusFor(days),
    xpFraction: EconomyConfig.dailyStreakXpBonusFor(days),
  );
});
