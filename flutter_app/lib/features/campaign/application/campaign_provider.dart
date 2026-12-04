import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/campaign_level.dart';
import '../domain/campaign_progress.dart';
import '../domain/campaign_reward.dart';
import '../domain/campaign_reward_calculator.dart';
import '../domain/campaign_star_rules.dart';
import '../data/campaign_storage.dart';
import '../../progression/application/progression_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../economy/application/wallet_provider.dart';
import '../../challenge/application/streak_provider.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/audio/audio_events.dart';

/// What winning a campaign level did.
///
/// [stars] and the other figures describe THIS play. [paid] is what this play
/// credited (zero on a replay that did not improve the stars); the best result
/// the level has is in [bestStars].
class CampaignResult {
  final int levelsGained;
  final List<String> unlockedBgIds;
  final int stars;
  final bool isBoss;
  final CampaignReward paid;

  /// True when the level had never been cleared.
  final bool isFirstClear;

  /// Best stars before this play (0 when it was never cleared).
  final int previousBestStars;

  /// Best stars after this play.
  final int bestStars;

  const CampaignResult({
    required this.levelsGained,
    required this.unlockedBgIds,
    required this.stars,
    required this.isBoss,
    this.paid = CampaignReward.none,
    this.isFirstClear = false,
    this.previousBestStars = 0,
    this.bestStars = 0,
  });

  /// True when this play beat the stars the level already had.
  bool get improvedStars => !isFirstClear && stars > previousBestStars;
}

class CampaignNotifier extends Notifier<CampaignProgress> {
  late Future<void> _ready;

  /// Completes when the saved progress has been read. Every change waits for
  /// it, so one made right after startup is not overwritten by the load.
  Future<void> get ready => _ready;

  @override
  CampaignProgress build() {
    _ready = _load();
    return const CampaignProgress();
  }

  Future<void> _load() async {
    final progress = await CampaignStorage.load();
    state = progress;
  }

  Future<void> startRun(int level) async {
    await _ready;
    if (state.activeRunLevel == level) return;
    final updated = state.copyWith(activeRunLevel: level);
    state = updated;
    await CampaignStorage.save(updated);
  }

  Future<void> clearRun() async {
    await _ready;
    if (state.activeRunLevel == 0) return;
    final updated = state.copyWith(activeRunLevel: 0);
    state = updated;
    await CampaignStorage.save(updated);
  }

  /// Records a won level and credits what it pays (see
  /// [CampaignRewardCalculator]: the first clear pays everything, a replay only
  /// the improvement). The progress is saved before anything is credited, so a
  /// failure in between can never pay a level twice.
  Future<CampaignResult> completeLevel(
    int level,
    int timeSeconds,
    int mistakes, {
    RunAids aids = const RunAids(),
  }) async {
    await _ready;
    final stage = CampaignStage.fromLevel(level);
    final stars = CampaignStarRules.compute(
      level: level,
      timeSeconds: timeSeconds,
      mistakes: mistakes,
      aids: aids,
    );
    final previous = state.resultFor(level);
    final paid = CampaignRewardCalculator.payout(level: level, stars: stars, previous: previous);
    final firstClear = previous == null || !previous.completed;

    final updated = state.completeLevel(level, timeSeconds, mistakes, stars: stars, paid: paid);
    state = updated;
    await CampaignStorage.save(updated);

    final wallet = ref.read(walletProvider.notifier);
    if (paid.tokens > 0) await wallet.addTokens(paid.tokens);
    if (paid.gems > 0) await wallet.addGems(paid.gems);

    var levelsGained = 0;
    var unlockedBgIds = <String>[];
    if (paid.xp > 0) {
      levelsGained = await ref.read(playerLevelProvider.notifier).addXp(paid.xp);
      if (levelsGained > 0) {
        final newLevel = ref.read(playerLevelProvider).level;
        unlockedBgIds = ref.read(cosmeticInventoryProvider.notifier).checkNewUnlocksAtLevel(newLevel);
      }
    }

    await ref.read(streakProvider.notifier).onDailyWin();
    unawaited(ref.read(audioServiceProvider).play(AudioEvent.campaignAdvance));

    return CampaignResult(
      levelsGained: levelsGained,
      unlockedBgIds: unlockedBgIds,
      stars: stars,
      isBoss: stage.isBossLevel(level),
      paid: paid,
      isFirstClear: firstClear,
      previousBestStars: previous?.stars ?? 0,
      bestStars: updated.resultFor(level)?.stars ?? stars,
    );
  }

  Future<void> reset() async {
    await CampaignStorage.reset();
    state = const CampaignProgress();
  }

  bool isLevelUnlocked(int level) => state.isUnlocked(level);
  bool isLevelCompleted(int level) => state.isCompleted(level);
  CampaignLevelResult? resultFor(int level) => state.resultFor(level);

  CampaignStage get currentStage => state.currentStage ?? CampaignStage.miniSudoku;
}

final campaignProvider = NotifierProvider<CampaignNotifier, CampaignProgress>(
  CampaignNotifier.new,
);
