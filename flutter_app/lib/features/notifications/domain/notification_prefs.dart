import 'package:shared_preferences/shared_preferences.dart';

import 'notification_plan.dart';

enum NoticeDecision { undecided, enabled, declined }

/// What the player chose about notifications, saved on the device.
class NotificationPrefs {
  final NoticeDecision decision;
  final bool freeSpin;
  final bool dailyChallenge;
  final bool streakRisk;

  const NotificationPrefs({
    this.decision = NoticeDecision.undecided,
    this.freeSpin = true,
    this.dailyChallenge = true,
    this.streakRisk = true,
  });

  NoticeChoices get choices => NoticeChoices(
        enabled: decision == NoticeDecision.enabled,
        freeSpin: freeSpin,
        dailyChallenge: dailyChallenge,
        streakRisk: streakRisk,
      );

  NotificationPrefs copyWith({NoticeDecision? decision, bool? freeSpin, bool? dailyChallenge, bool? streakRisk}) =>
      NotificationPrefs(
        decision: decision ?? this.decision,
        freeSpin: freeSpin ?? this.freeSpin,
        dailyChallenge: dailyChallenge ?? this.dailyChallenge,
        streakRisk: streakRisk ?? this.streakRisk,
      );

  static const _decisionKey = 'notice_decision';
  static const _spinKey = 'notice_free_spin';
  static const _dailyKey = 'notice_daily';
  static const _streakKey = 'notice_streak';

  static Future<NotificationPrefs> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_decisionKey);
    return NotificationPrefs(
      decision: NoticeDecision.values.firstWhere((d) => d.name == name, orElse: () => NoticeDecision.undecided),
      freeSpin: prefs.getBool(_spinKey) ?? true,
      dailyChallenge: prefs.getBool(_dailyKey) ?? true,
      streakRisk: prefs.getBool(_streakKey) ?? true,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_decisionKey, decision.name);
    await prefs.setBool(_spinKey, freeSpin);
    await prefs.setBool(_dailyKey, dailyChallenge);
    await prefs.setBool(_streakKey, streakRisk);
  }
}
