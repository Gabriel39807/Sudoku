import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/adventure_content.dart';
import '../domain/chest.dart';
import '../domain/campaign_level.dart';
import '../data/adventure_storage.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import 'campaign_provider.dart';
import 'chest_granter.dart';

class AdventureState {
  final WorldMissionProgress missions;
  final Map<String, WorldChest> chests;
  final FragmentProgress fragments;
  final PerfectStreak perfectStreak;
  final CodexProgress codex;
  final Set<String> mentorSeen;
  final Set<String> tutorialsSeen;
  final WorldCompletionProgress worldCompletion;

  /// Chest rolls since the last Epic or better cosmetic (see `ChestPity`).
  final int chestPity;

  const AdventureState({
    this.missions = const WorldMissionProgress(),
    this.chests = const {},
    this.fragments = const FragmentProgress(),
    this.perfectStreak = const PerfectStreak(),
    this.codex = const CodexProgress(),
    this.mentorSeen = const {},
    this.tutorialsSeen = const {},
    this.worldCompletion = const WorldCompletionProgress(),
    this.chestPity = 0,
  });

  AdventureState copyWith({
    WorldMissionProgress? missions,
    Map<String, WorldChest>? chests,
    FragmentProgress? fragments,
    PerfectStreak? perfectStreak,
    CodexProgress? codex,
    Set<String>? mentorSeen,
    Set<String>? tutorialsSeen,
    WorldCompletionProgress? worldCompletion,
    int? chestPity,
  }) => AdventureState(
    missions: missions ?? this.missions,
    chests: chests ?? this.chests,
    fragments: fragments ?? this.fragments,
    perfectStreak: perfectStreak ?? this.perfectStreak,
    codex: codex ?? this.codex,
    mentorSeen: mentorSeen ?? this.mentorSeen,
    tutorialsSeen: tutorialsSeen ?? this.tutorialsSeen,
    worldCompletion: worldCompletion ?? this.worldCompletion,
    chestPity: chestPity ?? this.chestPity,
  );
}

class AdventureNotifier extends Notifier<AdventureState> {
  late Future<void> _ready;

  /// Completes when the saved adventure state has been read. Every change waits
  /// for it, so one made right after startup is not overwritten by the load.
  Future<void> get ready => _ready;

  @override
  AdventureState build() {
    _ready = _load();
    return const AdventureState();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      AdventureStorage.loadMissions(),
      AdventureStorage.loadChests(),
      AdventureStorage.loadFragments(),
      AdventureStorage.loadPerfectStreak(),
      AdventureStorage.loadCodex(),
      AdventureStorage.loadMentorSeen(),
      AdventureStorage.loadTutorialsSeen(),
      AdventureStorage.loadWorldCompletion(),
      AdventureStorage.loadChestPity(),
    ]);
    state = AdventureState(
      missions: results[0] as WorldMissionProgress,
      chests: results[1] as Map<String, WorldChest>,
      fragments: results[2] as FragmentProgress,
      perfectStreak: results[3] as PerfectStreak,
      codex: results[4] as CodexProgress,
      mentorSeen: results[5] as Set<String>,
      tutorialsSeen: results[6] as Set<String>,
      worldCompletion: results[7] as WorldCompletionProgress,
      chestPity: results[8] as int,
    );
  }

  // ── Missions ──────────────────────────────────────────────────────────

  Future<void> advanceMission(CampaignStage stage, String missionId, int amount) async {
    await _ready;
    final current = state.missions.get(missionId);
    final updated = state.missions.copyWith(
      progress: {...state.missions.progress, missionId: current + amount},
    );
    state = state.copyWith(missions: updated);
    await AdventureStorage.saveMissions(updated);

    // Check completion
    final missions = worldMissionsForStage(stage);
    final mission = missions.where((m) => m.id == missionId).firstOrNull;
    if (mission != null && (current + amount) >= mission.target && !state.missions.isCompleted(missionId)) {
      await _completeMission(stage, mission);
    }
  }

  Future<void> _completeMission(CampaignStage stage, WorldMission mission) async {
    final updated = state.missions.copyWith(
      completed: {...state.missions.completed, mission.id},
    );
    await ref.read(walletProvider.notifier).addTokens(mission.tokensReward);
    await ref.read(walletProvider.notifier).addGems(mission.gemsReward);
    if (mission.cosmeticRewardId != null) {
      // Future: unlock cosmetic
    }
    state = state.copyWith(missions: updated);
    await AdventureStorage.saveMissions(updated);
  }

  // ── Chests ────────────────────────────────────────────────────────────

  bool isChestClaimed(String chestId) => state.chests[chestId]?.claimed ?? false;

  /// The chests placed at [level] that were not opened yet.
  List<WorldChest> unclaimedChestsAt(int level) =>
      chestsAtLevel(level).where((c) => !isChestClaimed(c.id)).toList();

  /// Opens a chest and credits everything it holds (see [ChestGranter]).
  /// A chest opens once: it is marked as claimed and saved before anything is
  /// credited, so a failure in between can never pay it twice. Returns null for
  /// an unknown or already opened chest.
  Future<ChestResult?> claimChest(String chestId) async {
    await _ready;
    final chest = chestById(chestId);
    if (chest == null || isChestClaimed(chestId)) return null;

    final claimedChests = {...state.chests, chestId: chest.claim()};
    state = state.copyWith(chests: claimedChests);
    await AdventureStorage.saveChests(claimedChests);

    final granted = await ref.read(chestGranterProvider).grant(chest, pity: state.chestPity);
    state = state.copyWith(chestPity: granted.pity);
    await AdventureStorage.saveChestPity(granted.pity);
    return granted.result;
  }

  // ── Fragments ─────────────────────────────────────────────────────────

  Future<void> collectFragment(String stageKey, int index) async {
    await _ready;
    if (state.fragments.hasCollected(stageKey, index)) return;
    final updated = state.fragments.collect(stageKey, index);
    state = state.copyWith(fragments: updated);
    await AdventureStorage.saveFragments(updated);

    if (updated.collectedIn(stageKey) >= FragmentProgress.totalPerStage) {
      await ref.read(walletProvider.notifier).addGems(50);
    }
  }

  // ── Perfect-win streak ────────────────────────────────────────────────

  /// Records a finished game in the perfect-win streak (consecutive perfect
  /// wins; it is NOT the daily streak). A perfect win extends it, any other win
  /// or a loss ends it (the best streak is kept). Reaching a milestone pays a
  /// one-time bonus. The result says what the streak was before the game (the
  /// one that multiplied its gems) and after it.
  Future<PerfectStreakResult> recordPerfectStreakResult({
    required bool won,
    required bool perfect,
  }) async {
    await _ready;
    final before = state.perfectStreak;
    final after = won ? before.recordWin(perfect) : before.recordLoss();
    state = state.copyWith(perfectStreak: after);
    await AdventureStorage.savePerfectStreak(after);

    var gems = 0;
    var tokens = 0;
    final extended = after.currentStreak > before.currentStreak;
    if (extended && EconomyConfig.perfectStreakMilestones.contains(after.currentStreak)) {
      gems = after.currentStreak * EconomyConfig.perfectStreakMilestoneGemsPerWin;
      tokens = after.currentStreak * EconomyConfig.perfectStreakMilestoneTokensPerWin;
      await ref.read(walletProvider.notifier).addGems(gems);
      await ref.read(walletProvider.notifier).addTokens(tokens);
    }
    return PerfectStreakResult(
      streakBefore: before.currentStreak,
      streakAfter: after.currentStreak,
      gemMultiplierApplied: EconomyConfig.perfectStreakGemMultiplier(before.currentStreak),
      milestoneGems: gems,
      milestoneTokens: tokens,
    );
  }

  // ── Codex ─────────────────────────────────────────────────────────────

  Future<void> discoverTechnique(String techniqueId) async {
    await _ready;
    if (state.codex.hasSeen(techniqueId)) return;
    final updated = state.codex.markSeen(techniqueId);
    state = state.copyWith(codex: updated);
    await AdventureStorage.saveCodex(updated);
  }

  List<CodexEntry> get unlockedCodexEntries {
    final entries = CodexEntry.registry;
    final currentLevel = ref.read(campaignProvider).currentLevel;
    return entries.where((e) => e.unlockLevel <= currentLevel).toList();
  }

  // ── Mentor ───────────────────────────────────────────────────────────

  MentorMessage? mentorMessageForLevel(int level) {
    final notSeen = mentorMessages.where((m) => m.triggerLevel == level && !state.mentorSeen.contains(m.id));
    return notSeen.isEmpty ? null : notSeen.first;
  }

  Future<void> dismissMentor(String id) async {
    await _ready;
    final updated = {...state.mentorSeen, id};
    state = state.copyWith(mentorSeen: updated);
    await AdventureStorage.saveMentorSeen(updated);
  }

  // ── Tutorials ─────────────────────────────────────────────────────────

  bool hasSeenTutorial(String techniqueId) => state.tutorialsSeen.contains(techniqueId);

  Future<void> markTutorialSeen(String techniqueId) async {
    await _ready;
    final updated = {...state.tutorialsSeen, techniqueId};
    state = state.copyWith(tutorialsSeen: updated);
    await AdventureStorage.saveTutorialsSeen(updated);
  }

  // ── World Completion ───────────────────────────────────────────────────

  bool isWorldCleared(int stage) => state.worldCompletion.isCleared(stage);

  Future<void> markWorldCleared(int stage) async {
    await _ready;
    final updated = state.worldCompletion.markCleared(stage);
    state = state.copyWith(worldCompletion: updated);
    await AdventureStorage.saveWorldCompletion(updated);
  }

  // ── Biome ─────────────────────────────────────────────────────────────

  BiomeConfig biomeForStage(CampaignStage stage) => BiomeConfig.forStageNum(stage.datasetStage);

  Future<void> resetAll() async {
    await Future.wait([
      AdventureStorage.saveMissions(const WorldMissionProgress()),
      AdventureStorage.saveChests({}),
      AdventureStorage.saveFragments(const FragmentProgress()),
      AdventureStorage.savePerfectStreak(const PerfectStreak()),
      AdventureStorage.saveCodex(const CodexProgress()),
      AdventureStorage.saveMentorSeen({}),
      AdventureStorage.saveTutorialsSeen({}),
      AdventureStorage.saveWorldCompletion(const WorldCompletionProgress()),
      AdventureStorage.saveChestPity(0),
    ]);
    state = const AdventureState();
  }
}

final adventureProvider = NotifierProvider<AdventureNotifier, AdventureState>(
  AdventureNotifier.new,
);
