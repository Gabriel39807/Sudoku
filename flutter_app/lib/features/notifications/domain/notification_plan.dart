/// What the game can remind you of.
///
/// The order is the priority: when a day would get more than [maxPerDay]
/// notices, the first ones stay.
enum NoticeKind { streakRisk, freeSpin, dailyChallenge }

class PlannedNotification {
  final NoticeKind kind;
  final DateTime at;
  const PlannedNotification(this.kind, this.at);

  @override
  String toString() => '${kind.name}@$at';
}

/// What the player allows: all of it, or each notice on its own.
class NoticeChoices {
  final bool enabled;
  final bool freeSpin;
  final bool dailyChallenge;
  final bool streakRisk;

  const NoticeChoices({
    this.enabled = true,
    this.freeSpin = true,
    this.dailyChallenge = true,
    this.streakRisk = true,
  });

  bool allows(NoticeKind kind) =>
      enabled &&
      switch (kind) {
        NoticeKind.freeSpin => freeSpin,
        NoticeKind.dailyChallenge => dailyChallenge,
        NoticeKind.streakRisk => streakRisk,
      };
}

const maxPerDay = 2;

// Local times. Approximate on purpose: Android may shift them a little, which
// keeps the game away from the exact-alarm permission.
const _freeSpinHour = 10;
const _dailyHour = 12;
const _streakHour = 20;

/// The notices worth scheduling from [now]. Looks at most until tomorrow: the
/// game plans again every time it is opened or sent to the background, so a
/// player who stops coming back is reminded once and then left alone.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required bool freeSpinUsedToday,
  required int streakDays,
  required bool wonToday,
  NoticeChoices choices = const NoticeChoices(),
}) {
  DateTime at(int dayOffset, int hour) => DateTime(now.year, now.month, now.day + dayOffset, hour);

  // Today at [hour] while it is still ahead, otherwise tomorrow.
  DateTime nextAt(int hour) => at(0, hour).isAfter(now) ? at(0, hour) : at(1, hour);

  final planned = <PlannedNotification>[];

  if (choices.allows(NoticeKind.freeSpin) && freeSpinUsedToday) {
    planned.add(PlannedNotification(NoticeKind.freeSpin, at(1, _freeSpinHour)));
  }

  if (choices.allows(NoticeKind.dailyChallenge)) {
    final today = at(0, _dailyHour);
    final due = !wonToday && today.isAfter(now) ? today : at(1, _dailyHour);
    planned.add(PlannedNotification(NoticeKind.dailyChallenge, due));
  }

  if (choices.allows(NoticeKind.streakRisk) && streakDays >= 2) {
    if (wonToday) {
      planned.add(PlannedNotification(NoticeKind.streakRisk, at(1, _streakHour)));
    } else if (at(0, _streakHour).isAfter(now)) {
      planned.add(PlannedNotification(NoticeKind.streakRisk, nextAt(_streakHour)));
    }
  }

  // At most two per day; the streak outranks the rest.
  final byPriority = [...planned]..sort((a, b) => a.kind.index.compareTo(b.kind.index));
  final perDay = <String, int>{};
  final kept = <PlannedNotification>[];
  for (final item in byPriority) {
    final day = '${item.at.year}-${item.at.month}-${item.at.day}';
    final count = perDay[day] ?? 0;
    if (count >= maxPerDay) continue;
    perDay[day] = count + 1;
    kept.add(item);
  }
  return kept..sort((a, b) => a.at.compareTo(b.at));
}
