import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/learning_progress.dart';

class LessonStorage {
  static const _progressKey = 'learning_progress';
  static const _completedSetKey = 'learning_completed_set';

  static Future<Map<String, LessonProgress>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_progressKey);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) =>
        MapEntry(k, LessonProgress.fromJson(v as Map<String, dynamic>)));
  }

  static Future<void> saveProgress(Map<String, LessonProgress> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final map = progress.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_progressKey, jsonEncode(map));
  }

  static Future<int> loadCompletedCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_completedSetKey) ?? 0;
  }

  static Future<void> saveCompletedCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_completedSetKey, count);
  }
}
