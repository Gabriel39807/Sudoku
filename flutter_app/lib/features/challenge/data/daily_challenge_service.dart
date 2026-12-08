import '../../economy/domain/economy_config.dart';
import 'dart:math';
import '../../game/data/board_repository.dart';

class DailyChallengeService {
  DailyChallengeService._();

  static String? _lastDifficulty;
  static String? _lastBoardId;

  static String? get currentDifficulty => _lastDifficulty;
  static String? get currentBoardId => _lastBoardId;

  static Future<BoardData> loadDailyBoard() async {
    final board = await BoardRepository.loadDailyBoard(DateTime.now().toUtc());
    _lastDifficulty = board.raw['difficulty'] as String? ?? 'easy';
    _lastBoardId = board.id;
    return board;
  }

  static Future<BoardData> loadDailyBoardForDate(DateTime date) async {
    final board = await BoardRepository.loadDailyBoard(date.toUtc());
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
    return BoardRepository.pickDailyDifficulty(rng);
  }

  /// The gems a daily win pays: the same on any board, because the game is
  /// settled as 'daily' whatever its difficulty.
  static String get reward {
    final range = EconomyConfig.gameGemRanges['daily']!;
    return '${range.min}-${range.max}';
  }
}
