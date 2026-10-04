/// Bonuses the daily-login streak adds to every finished game.
///
/// Both are fractions: 0.05 means +5 %. They come from the daily streak
/// milestones (spec 5.1) and are zero while the streak is below 7 days. This is
/// NOT the perfect-win streak.
class DailyStreakBonus {
  final double gemFraction;
  final double xpFraction;

  const DailyStreakBonus({this.gemFraction = 0.0, this.xpFraction = 0.0});

  static const none = DailyStreakBonus();
}
