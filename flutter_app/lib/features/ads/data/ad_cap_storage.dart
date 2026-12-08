import 'package:shared_preferences/shared_preferences.dart';

import '../domain/ad_service.dart';

/// How many ads each placement has paid on a day (UTC, like the daily recovery).
class AdCapStorage {
  AdCapStorage._();

  static String _key(AdPlacement placement) => 'ads_paid_${placement.name}';

  static String _day(DateTime now) => now.toUtc().toIso8601String().substring(0, 10);

  /// Saved as "day:count"; a count from another day is worth zero.
  static Future<int> paidOn(AdPlacement placement, DateTime now) async {
    final prefs = await SharedPreferences.getInstance();
    final parts = prefs.getString(_key(placement))?.split(':');
    if (parts == null || parts.first != _day(now)) return 0;
    return int.tryParse(parts.last) ?? 0;
  }

  static Future<void> recordPaid(AdPlacement placement, DateTime now) async {
    final count = await paidOn(placement, now) + 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(placement), '${_day(now)}:$count');
  }
}
