import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/player_level.dart';
import '../domain/level_up_grant.dart';
import 'level_reward_granter.dart';
import '../domain/achievement.dart';
import '../domain/daily_mission.dart';
import '../data/progression_storage.dart';

/// Notifier for player level & XP.
class PlayerLevelNotifier extends Notifier<PlayerLevel> {
  late Future<void> _ready;
  List<LevelUpGrant> _lastGrants = const [];

  /// Completes when the saved level has been read and the milestones the player
  /// already earned (but never received) have been granted. [addXp] waits for
  /// it, so an early call never overwrites the saved progression.
  Future<void> get ready => _ready;

  /// What the last [addXp] call granted, one entry per level gained (empty when
  /// no level was gained). The level-up screens read it.
  List<LevelUpGrant> get lastGrants => _lastGrants;

  @override
  PlayerLevel build() {
    _ready = _load();
    return const PlayerLevel();
  }

  Future<void> _load() async {
    state = await ProgressionStorage.loadPlayerLevel();
    // Players that were above a milestone before milestones were granted get
    // the missing ones once; later loads find them already claimed.
    await ref.read(levelRewardGranterProvider).claimPendingMilestones(state.level);
  }

  /// Add XP, auto level-up, return number of levels gained. Each level gained
  /// pays its gems and tokens and, on a milestone, its reward (see
  /// [lastGrants]).
  Future<int> addXp(int amount) async {
    await _ready;
    final oldLevel = state.level;
    state = PlayerLevel.addXp(state, amount);
    await ProgressionStorage.savePlayerLevel(state);
    final levelsGained = state.level - oldLevel;
    _lastGrants = levelsGained > 0
        ? await ref.read(levelRewardGranterProvider).grantLevels(oldLevel + 1, state.level)
        : const [];
    return levelsGained;
  }

  Future<void> reload() async {
    state = await ProgressionStorage.loadPlayerLevel();
  }
}

final playerLevelProvider = NotifierProvider<PlayerLevelNotifier, PlayerLevel>(
  PlayerLevelNotifier.new,
);

// ── Achievements ────────────────────────────────────────────────────────────

class AchievementNotifier extends Notifier<Map<String, Achievement>> {
  @override
  Map<String, Achievement> build() {
    _load();
    return {};
  }

  Future<void> _load() async {
    state = await ProgressionStorage.loadAchievements();
  }

  Future<void> checkAndUpdate(String id, int newProgress) async {
    final registry = AchievementRegistry.byId(id);
    if (registry == null) return;
    final current = state[id] ?? registry;
    if (current.unlocked) return;

    final progress = newProgress > current.progress ? newProgress : current.progress;
    final unlocked = progress >= current.target && !current.unlocked;

    state = {
      ...state,
      id: current.copyWith(
        progress: progress,
        unlocked: unlocked,
        unlockedAt: unlocked ? DateTime.now() : null,
      ),
    };

    if (unlocked) {
      await ProgressionStorage.saveAchievements(state);
    }
  }

  // Batch update multiple achievements at once
  Future<List<String>> checkBatch(Map<String, int> updates) async {
    final newlyUnlocked = <String>[];
    var changed = false;

    for (final e in updates.entries) {
      final registry = AchievementRegistry.byId(e.key);
      if (registry == null) continue;
      final current = state[e.key] ?? registry;
      if (current.unlocked) continue;

      final progress = e.value > current.progress ? e.value : current.progress;
      final unlocked = progress >= current.target && !current.unlocked;

      if (unlocked) newlyUnlocked.add(e.key);
      if (progress != current.progress || unlocked) {
        changed = true;
        state = {
          ...state,
          e.key: current.copyWith(
            progress: progress,
            unlocked: unlocked,
            unlockedAt: unlocked ? DateTime.now() : null,
          ),
        };
      }
    }

    if (changed) {
      await ProgressionStorage.saveAchievements(state);
    }
    return newlyUnlocked;
  }

  Future<void> reload() async {
    state = await ProgressionStorage.loadAchievements();
  }
}

final achievementsProvider = NotifierProvider<AchievementNotifier, Map<String, Achievement>>(
  AchievementNotifier.new,
);

// ── Daily Missions ──────────────────────────────────────────────────────────

class MissionNotifier extends Notifier<List<DailyMission>> {
  @override
  List<DailyMission> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    state = await ProgressionStorage.loadMissions();
  }

  Future<void> updateProgress(String id, int delta) async {
    var changed = false;
    state = state.map((m) {
      if (m.id != id || m.completed) return m;
      final newProgress = m.progress + delta;
      final completed = newProgress >= m.target;
      if (newProgress != m.progress || completed != m.completed) changed = true;
      return m.copyWith(progress: newProgress.clamp(0, m.target), completed: completed);
    }).toList();

    if (changed) {
      await ProgressionStorage.saveMissions(state);
    }
  }

  Future<void> reload() async {
    state = await ProgressionStorage.loadMissions();
  }
}

final missionsProvider = NotifierProvider<MissionNotifier, List<DailyMission>>(
  MissionNotifier.new,
);
