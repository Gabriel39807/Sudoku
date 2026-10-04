import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/daily_streak_bonus.dart';

/// The per-game bonus of the daily-login streak.
///
/// Hook: today it is always [DailyStreakBonus.none]. When the daily streak
/// milestones are granted, make this provider read the streak and return the
/// gem and XP fractions; `GameNotifier` already feeds them to the reward.
final dailyStreakBonusProvider = Provider<DailyStreakBonus>(
  (ref) => DailyStreakBonus.none,
);
