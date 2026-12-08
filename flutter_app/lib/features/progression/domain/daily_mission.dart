import 'dart:math' as math;
import '../../economy/domain/economy_config.dart';
import '../../../l10n/catalog/catalog.dart';

enum MissionDifficulty {
  easy,
  medium,
  hard,
  elite,
}

class DailyMission {
  final String id;
  final String title;
  final String description;
  final int target;

  /// Rewards of the mission. They are rolled once, deterministically from the
  /// day and the id, and saved, so they never change between loads or updates.
  final int xpReward;
  final int gemsReward;
  final int tokensReward;

  /// True once the rewards were paid, so they are never paid twice.
  final bool rewardClaimed;
  final String dateKey;
  final MissionDifficulty difficulty;
  int progress;
  bool completed;

  /// [xpReward], [gemsReward] and [tokensReward] only need to be given when
  /// restoring saved values; otherwise they are derived from the day and the id.
  DailyMission({
    required String id,
    required String title,
    required String description,
    required int target,
    MissionDifficulty difficulty = MissionDifficulty.medium,
    String? dateKey,
    int progress = 0,
    bool completed = false,
    int? xpReward,
    int? gemsReward,
    int? tokensReward,
    bool rewardClaimed = false,
  }) : this._(
          id: id,
          title: title,
          description: description,
          target: target,
          difficulty: difficulty,
          dateKey: dateKey ?? todayKey(),
          progress: progress,
          completed: completed,
          xpReward: xpReward,
          gemsReward: gemsReward,
          tokensReward: tokensReward,
          rewardClaimed: rewardClaimed,
        );

  DailyMission._({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.difficulty,
    required this.dateKey,
    required this.progress,
    required this.completed,
    required int? xpReward,
    required int? gemsReward,
    required int? tokensReward,
    required this.rewardClaimed,
  })  : xpReward = xpReward ?? _rolledRewards(id, difficulty, dateKey).xp,
        gemsReward = gemsReward ?? _rolledRewards(id, difficulty, dateKey).gems,
        tokensReward = tokensReward ?? tokensFor(difficulty);

  double get ratio => target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  DailyMission copyWith({int? progress, bool? completed, bool? rewardClaimed}) =>
      DailyMission(
        id: id,
        title: title,
        description: description,
        target: target,
        difficulty: difficulty,
        dateKey: dateKey,
        progress: progress ?? this.progress,
        completed: completed ?? this.completed,
        xpReward: xpReward,
        gemsReward: gemsReward,
        tokensReward: tokensReward,
        rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'progress': progress,
    'completed': completed,
    'dateKey': dateKey,
    'xpReward': xpReward,
    'gemsReward': gemsReward,
    'tokensReward': tokensReward,
    'rewardClaimed': rewardClaimed,
  };

  /// Reads a saved mission. Missions saved before the rewards were stored have
  /// no reward keys: their rewards are derived (stable for that day and id).
  factory DailyMission.fromJson(Map<String, dynamic> json) =>
      DailyMission(
        id: json['id'] as String,
        title: _titleFor(json['id'] as String),
        description: _descFor(json['id'] as String),
        target: _targetFor(json['id'] as String),
        difficulty: _difficultyFor(json['id'] as String),
        dateKey: json['dateKey'] as String? ?? todayKey(),
        progress: json['progress'] as int? ?? 0,
        completed: json['completed'] as bool? ?? false,
        xpReward: json['xpReward'] as int?,
        gemsReward: json['gemsReward'] as int?,
        tokensReward: json['tokensReward'] as int?,
        rewardClaimed: json['rewardClaimed'] as bool? ?? false,
      );

  /// Tokens a mission of [d] pays.
  static int tokensFor(MissionDifficulty d) => switch (d) {
        MissionDifficulty.easy => EconomyConfig.missionTokensEasy,
        MissionDifficulty.medium => EconomyConfig.missionTokensMedium,
        MissionDifficulty.hard => EconomyConfig.missionTokensHard,
        MissionDifficulty.elite => EconomyConfig.missionTokensElite,
      };

  /// XP and gems rolled in the range of [d], always the same for the same day
  /// and mission id.
  static ({int xp, int gems}) _rolledRewards(String id, MissionDifficulty d, String dateKey) {
    final rng = math.Random(_stableHash('$dateKey|$id'));
    final (xpRange, gemsRange) = switch (d) {
      MissionDifficulty.easy => (EconomyConfig.missionXpEasy, EconomyConfig.missionGemsEasy),
      MissionDifficulty.medium => (EconomyConfig.missionXpMedium, EconomyConfig.missionGemsMedium),
      MissionDifficulty.hard => (EconomyConfig.missionXpHard, EconomyConfig.missionGemsHard),
      MissionDifficulty.elite => (EconomyConfig.missionXpElite, EconomyConfig.missionGemsElite),
    };
    return (xp: xpRange.roll(rng), gems: gemsRange.roll(rng));
  }

  /// FNV-1a, so the seed does not depend on the VM's String.hashCode.
  static int _stableHash(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  static String todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String _titleFor(String id) {
    switch (id) {
      case 'complete_easy': return tr('Easy Clear');
      case 'play_three': return tr('Jugador Frecuente');
      case 'perfect_win': return tr('Día Perfecto');
      case 'no_hints': return tr('Sin Ayuda');
      case 'solve_50': return tr('Resolvedor');
      case 'complete_expert': return tr('Expert Clear');
      case 'zero_errors': return tr('Impecable');
      case 'three_combos': return tr('Racha');
      default: return id;
    }
  }

  static String _descFor(String id) {
    switch (id) {
      case 'complete_easy': return tr('Completa una partida en Easy');
      case 'play_three': return tr('Juega 3 partidas');
      case 'perfect_win': return tr('Victoria perfecta (sin errores ni pistas)');
      case 'no_hints': return tr('Completa una partida sin usar pistas');
      case 'solve_50': return tr('Resuelve 50 celdas');
      case 'complete_expert': return tr('Completa una partida en Expert');
      case 'zero_errors': return tr('Completa una partida con 0 errores');
      case 'three_combos': return tr('Alcanza 3 combos en una partida');
      default: return id;
    }
  }

  static int _targetFor(String id) {
    switch (id) {
      case 'complete_easy': return 1;
      case 'play_three': return 3;
      case 'perfect_win': return 1;
      case 'no_hints': return 1;
      case 'solve_50': return 50;
      case 'complete_expert': return 1;
      case 'zero_errors': return 1;
      case 'three_combos': return 3;
      default: return 1;
    }
  }

  static MissionDifficulty _difficultyFor(String id) {
    switch (id) {
      case 'complete_easy': return MissionDifficulty.easy;
      case 'play_three': return MissionDifficulty.easy;
      case 'no_hints': return MissionDifficulty.medium;
      case 'solve_50': return MissionDifficulty.medium;
      case 'zero_errors': return MissionDifficulty.hard;
      case 'three_combos': return MissionDifficulty.hard;
      case 'perfect_win': return MissionDifficulty.hard;
      case 'complete_expert': return MissionDifficulty.elite;
      default: return MissionDifficulty.medium;
    }
  }
}

/// Generates daily missions for today.
List<DailyMission> generateDailyMissions() {
  final keys = [
    'complete_easy', 'play_three', 'perfect_win',
    'no_hints', 'solve_50', 'complete_expert',
    'zero_errors', 'three_combos',
  ];
  final random = DateTime.now().millisecondsSinceEpoch;
  final shuffled = List<String>.from(keys)..sort((a, b) => ((a.hashCode ^ random) % 100).compareTo((b.hashCode ^ random) % 100));
  return shuffled.take(3).map((id) => DailyMission(
    id: id,
    title: DailyMission._titleFor(id),
    description: DailyMission._descFor(id),
    target: DailyMission._targetFor(id),
    difficulty: DailyMission._difficultyFor(id),
  )).toList();
}
