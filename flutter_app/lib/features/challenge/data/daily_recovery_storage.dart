import 'package:shared_preferences/shared_preferences.dart';

class DailyRecoveryStorage {
  DailyRecoveryStorage._();

  static const _freeUsedKey = 'daily_recovery_free_used_date';
  static const _recoveredDatesKey = 'daily_recovery_dates';

  static const int recoveryTokenCost = 20;

  static String _todayKey() {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static Future<bool> isFreeRecoveryUsedToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_freeUsedKey) == _todayKey();
  }

  static Future<void> markFreeRecoveryUsedToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_freeUsedKey, _todayKey());
  }

  static Future<Set<String>> getRecoveredDates() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_recoveredDatesKey);
    return raw?.toSet() ?? {};
  }

  static Future<void> markRecovered(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_recoveredDatesKey) ?? [];
    existing.add(dateKey);
    await prefs.setStringList(_recoveredDatesKey, existing.toSet().toList());
  }
}
