/// Bonuses the daily-login streak adds to every finished game.
///
/// Both are fractions: 0.05 means +5 %. They are zero until the streak
/// milestones grant them (spec 5.1). This is NOT the perfect-win streak.
class DailyStreakBonus {
  final double gemFraction;
  final double xpFraction;

  const DailyStreakBonus({this.gemFraction = 0.0, this.xpFraction = 0.0});

  static const none = DailyStreakBonus();
}
