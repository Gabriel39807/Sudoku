import 'dart:math';
import '../../game/data/board_repository_v2.dart';

class DailyChallengeService {
  DailyChallengeService._();

  static String? _lastDifficulty;
  static String? _lastBoardId;

  static String? get currentDifficulty => _lastDifficulty;
  static String? get currentBoardId => _lastBoardId;

  static Future<BoardData> loadDailyBoard() async {
    final board = await BoardRepositoryV2.loadDailyBoard(DateTime.now().toUtc());
    _lastDifficulty = board.raw['difficulty'] as String? ?? 'easy';
    _lastBoardId = board.id;
    return board;
  }

  static Future<BoardData> loadDailyBoardForDate(DateTime date) async {
    final board = await BoardRepositoryV2.loadDailyBoard(date.toUtc());
    _lastDifficulty = board.raw['difficulty'] as String? ?? 'easy';
    _lastBoardId = board.id;
    return board;
  }

  static String get todayDate {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String? difficultyForDate(DateTime date) {
    final d = date.toUtc();
    final seed = d.year * 10000 + d.month * 100 + d.day;
    final rng = Random(seed);
    return BoardRepositoryV2.pickDailyDifficulty(rng);
  }

  static String rewardForDifficulty(String difficulty) {
    return switch (difficulty) {
      'easy' => '6-8',
      'intermediate' => '8-10',
      'hard' => '10-14',
      'expert' => '12-18',
      'evil' => '14-22',
      'mythic' => '16-25',
      _ => '?',
    };
  }
}
