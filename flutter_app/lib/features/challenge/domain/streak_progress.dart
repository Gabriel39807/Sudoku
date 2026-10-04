import '../../economy/domain/economy_config.dart';

/// Where a milestone stands for a streak.
enum MilestoneStatus {
  /// Reached: already paid.
  claimed,

  /// The next one to reach.
  next,

  /// Further ahead.
  locked,
}

/// A daily streak of [days] days measured against the milestones of
/// [EconomyConfig.dailyStreakMilestones]: how far the next one is, what it
/// pays and which passive bonuses are active. Pure data for the streak screens.
class StreakProgress {
  /// The streak the player really has (see `effectiveStreak`).
  final int days;

  const StreakProgress._(this.days);

  factory StreakProgress.of(int days) => StreakProgress._(days < 0 ? 0 : days);

  List<DailyStreakMilestone> get _all => EconomyConfig.dailyStreakMilestones;

  /// The first milestone not reached yet, or null after the last one.
  DailyStreakMilestone? get next => _all.where((m) => m.days > days).firstOrNull;

  /// Day of the last milestone reached (0 before the first).
  int get previousDays {
    var last = 0;
    for (final m in _all) {
      if (m.days <= days) last = m.days;
    }
    return last;
  }

  int get daysToNext => next == null ? 0 : next!.days - days;

  /// How far the player is from [previousDays] to the day of [next], from 0 to 1.
  double get fraction {
    final n = next;
    if (n == null) return 1.0;
    final span = n.days - previousDays;
    return span <= 0 ? 1.0 : ((days - previousDays) / span).clamp(0.0, 1.0);
  }

  MilestoneStatus statusOf(DailyStreakMilestone milestone) {
    if (milestone.days <= days) return MilestoneStatus.claimed;
    return milestone.days == next?.days ? MilestoneStatus.next : MilestoneStatus.locked;
  }

  /// Passive bonus active now (fractions, 0 = none).
  double get gemBonus => EconomyConfig.dailyStreakGemBonusFor(days);
  double get xpBonus => EconomyConfig.dailyStreakXpBonusFor(days);

  /// The next milestone that raises a passive bonus, to tell the player what
  /// to aim for. Null when every bonus is already at its best.
  DailyStreakMilestone? get nextBonusMilestone =>
      _all.where((m) => m.days > days && (m.gemBonus > 0 || m.xpBonus > 0)).firstOrNull;
}
