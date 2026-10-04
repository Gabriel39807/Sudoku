/// What a daily win does to the streak (see [DailyStreak.resolveWin]).
class DailyWinResolution {
  /// The day already counted (or the device clock went back): nothing changes.
  final bool alreadyCounted;

  final int newStreak;

  /// Shields to spend, one per missed day. Zero unless shields covered a gap.
  final int shieldsToConsume;

  /// Days were missed and the shields did not cover them.
  final bool streakLost;

  /// The win starts a new run (first win ever, or after a loss): the milestones
  /// paid in the previous run can be earned again.
  final bool startsNewRun;

  const DailyWinResolution({
    this.alreadyCounted = false,
    this.newStreak = 0,
    this.shieldsToConsume = 0,
    this.streakLost = false,
    this.startsNewRun = false,
  });
}

/// The daily-login streak: consecutive calendar days with a win in the daily
/// challenge or the campaign. Not the perfect-win streak.
class DailyStreak {
  final int currentStreak;
  final int bestStreak;
  final DateTime? lastDailyDate;

  /// Milestones (in days) already paid in the current run.
  final Set<int> claimedMilestones;

  /// False when this was read from data saved before milestones were paid: the
  /// ones already reached have to be granted once.
  final bool milestonesTracked;

  const DailyStreak({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastDailyDate,
    this.claimedMilestones = const {},
    this.milestonesTracked = true,
  });

  bool completedOn(DateTime today) =>
      lastDailyDate != null && _dayNumber(lastDailyDate!) == _dayNumber(today);

  bool get completedToday => completedOn(DateTime.now());

  /// The streak the player really has on [today]. The stored number is only
  /// updated by a win, so after missed days it is stale: this is 0 when the run
  /// is already lost (fewer [shields] than missed days) and the stored streak
  /// otherwise, because the shields will cover the gap on the next win.
  int effectiveStreak(DateTime today, {int shields = 0}) {
    final last = lastDailyDate;
    if (last == null) return 0;
    final missed = _dayNumber(today) - _dayNumber(last) - 1;
    if (missed <= 0) return currentStreak;
    return shields >= missed ? currentStreak : 0;
  }

  /// Days with no win between the last win and [today] (0 when the player won
  /// yesterday or today, or has never won).
  int missedDays(DateTime today) {
    final last = lastDailyDate;
    if (last == null) return 0;
    final missed = _dayNumber(today) - _dayNumber(last) - 1;
    return missed > 0 ? missed : 0;
  }

  /// Works out what a win on [today] does, given the [shields] the player has.
  ///
  /// Shields cover one missed day each, but only when there are enough for ALL
  /// the missed days: otherwise the streak is lost and none is spent.
  DailyWinResolution resolveWin(DateTime today, {required int shields}) {
    final last = lastDailyDate;
    if (last == null) {
      return const DailyWinResolution(newStreak: 1, startsNewRun: true);
    }
    final diff = _dayNumber(today) - _dayNumber(last);
    if (diff <= 0) return const DailyWinResolution(alreadyCounted: true);
    if (diff == 1) return DailyWinResolution(newStreak: currentStreak + 1);
    final missed = diff - 1;
    if (shields >= missed) {
      return DailyWinResolution(newStreak: currentStreak + 1, shieldsToConsume: missed);
    }
    return const DailyWinResolution(newStreak: 1, streakLost: true, startsNewRun: true);
  }

  DailyStreak copyWith({
    int? currentStreak,
    int? bestStreak,
    DateTime? lastDailyDate,
    Set<int>? claimedMilestones,
    bool? milestonesTracked,
  }) =>
      DailyStreak(
        currentStreak: currentStreak ?? this.currentStreak,
        bestStreak: bestStreak ?? this.bestStreak,
        lastDailyDate: lastDailyDate ?? this.lastDailyDate,
        claimedMilestones: claimedMilestones ?? this.claimedMilestones,
        milestonesTracked: milestonesTracked ?? this.milestonesTracked,
      );

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'lastDailyDate': lastDailyDate?.toIso8601String(),
        'claimedMilestones': (claimedMilestones.toList()..sort()),
      };

  factory DailyStreak.fromJson(Map<String, dynamic> json) {
    final claimed = json['claimedMilestones'];
    return DailyStreak(
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      lastDailyDate: json['lastDailyDate'] != null
          ? DateTime.parse(json['lastDailyDate'] as String)
          : null,
      claimedMilestones: claimed is List ? claimed.whereType<num>().map((e) => e.toInt()).toSet() : const {},
      milestonesTracked: claimed is List,
    );
  }

  /// Calendar day as a number: immune to daylight-saving days of 23 or 25 hours.
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}
