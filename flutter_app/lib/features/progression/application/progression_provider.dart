import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/player_level.dart';
import '../domain/level_up_grant.dart';
import 'level_reward_granter.dart';
import '../domain/achievement.dart';
import '../domain/daily_mission.dart';
import '../data/progression_storage.dart';
import '../../economy/application/wallet_provider.dart';
import '../../rewards/application/level_up_rewards.dart';
import '../../rewards/application/reward_queue_provider.dart';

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
    // Announced here so every source of XP says it: games, missions, lessons.
    final queue = ref.read(rewardQueueProvider.notifier);
    for (final reward in levelUpRewards(_lastGrants)) {
      queue.enqueue(reward);
    }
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
  /// Completes when the save has been read. Updates wait for it: they are the
  /// first thing to touch this provider when a game ends, and evaluating an
  /// empty map repeated old achievements and overwrote the stored ones.
  late Future<void> _ready;

  @override
  Map<String, Achievement> build() {
    _ready = _load();
    return {};
  }

  Future<void> _load() async {
    state = await ProgressionStorage.loadAchievements();
  }

  Future<void> checkAndUpdate(String id, int newProgress) async {
    await _ready;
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
    await _ready;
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

/// What a progress update paid: the missions it completed (their gems, tokens
/// and XP were already credited) and the levels the XP gained.
class MissionBatchResult {
  final List<DailyMission> completed;
  final int gems;
  final int tokens;
  final int xp;
  final int levelsGained;

  const MissionBatchResult({
    this.completed = const [],
    this.gems = 0,
    this.tokens = 0,
    this.xp = 0,
    this.levelsGained = 0,
  });
}

class MissionNotifier extends Notifier<List<DailyMission>> {
  late Future<void> _ready;

  /// Completes when today's missions have been read (and the rewards of
  /// missions completed but never paid have been credited). Updates wait for
  /// it, so the first win of a session is never lost.
  Future<void> get ready => _ready;

  @override
  List<DailyMission> build() {
    _ready = _load();
    return [];
  }

  Future<void> _load() async {
    state = await ProgressionStorage.loadMissions();
    await _creditCompleted();
  }

  Future<MissionBatchResult> updateProgress(String id, int delta) =>
      updateProgressBatch({id: delta});

  /// Adds progress to several missions at once (a finished game moves many).
  /// Every mission this completes pays gems, tokens and XP, once, in a single
  /// credit.
  Future<MissionBatchResult> updateProgressBatch(Map<String, int> deltas) async {
    await _ready;
    var changed = false;
    state = state.map((m) {
      final delta = deltas[m.id];
      if (delta == null || m.completed) return m;
      final newProgress = m.progress + delta;
      final completed = newProgress >= m.target;
      if (newProgress != m.progress || completed != m.completed) changed = true;
      return m.copyWith(progress: newProgress.clamp(0, m.target), completed: completed);
    }).toList();

    if (changed) {
      await ProgressionStorage.saveMissions(state);
    }
    return _creditCompleted();
  }

  /// Pays the missions that are completed and not paid yet. They are marked as
  /// paid and saved before the payment, so a failure can never pay them twice.
  Future<MissionBatchResult> _creditCompleted() async {
    final unpaid = state.where((m) => m.completed && !m.rewardClaimed).toList();
    if (unpaid.isEmpty) return const MissionBatchResult();

    final unpaidIds = unpaid.map((m) => m.id).toSet();
    state = [
      for (final m in state) unpaidIds.contains(m.id) ? m.copyWith(rewardClaimed: true) : m,
    ];
    await ProgressionStorage.saveMissions(state);

    final gems = unpaid.fold<int>(0, (sum, m) => sum + m.gemsReward);
    final tokens = unpaid.fold<int>(0, (sum, m) => sum + m.tokensReward);
    final xp = unpaid.fold<int>(0, (sum, m) => sum + m.xpReward);
    final wallet = ref.read(walletProvider.notifier);
    await wallet.addGems(gems);
    await wallet.addTokens(tokens);
    final levels = await ref.read(playerLevelProvider.notifier).addXp(xp);
    return MissionBatchResult(
      completed: unpaid,
      gems: gems,
      tokens: tokens,
      xp: xp,
      levelsGained: levels,
    );
  }

  Future<void> reload() async {
    state = await ProgressionStorage.loadMissions();
  }
}

final missionsProvider = NotifierProvider<MissionNotifier, List<DailyMission>>(
  MissionNotifier.new,
);
