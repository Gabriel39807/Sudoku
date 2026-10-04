import 'dart:math' as math;
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/campaign_level.dart';
import '../domain/campaign_progress.dart';
import '../data/campaign_storage.dart';
import '../../progression/application/progression_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../challenge/application/streak_provider.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/audio/audio_events.dart';

class CampaignReward {
  final int playerXp;
  final int tokens;
  final int gems;

  const CampaignReward({
    required this.playerXp,
    required this.tokens,
    required this.gems,
  });
}

class CampaignResult {
  final int levelsGained;
  final List<String> unlockedBgIds;
  final int stars;
  final bool isBoss;

  const CampaignResult({
    required this.levelsGained,
    required this.unlockedBgIds,
    required this.stars,
    required this.isBoss,
  });
}

class CampaignNotifier extends Notifier<CampaignProgress> {
  @override
  CampaignProgress build() {
    _load();
    return const CampaignProgress();
  }

  Future<void> _load() async {
    final progress = await CampaignStorage.load();
    state = progress;
  }

  Future<void> startRun(int level) async {
    if (state.activeRunLevel == level) return;
    final updated = state.copyWith(activeRunLevel: level);
    state = updated;
    await CampaignStorage.save(updated);
  }

  Future<void> clearRun() async {
    if (state.activeRunLevel == 0) return;
    final updated = state.copyWith(activeRunLevel: 0);
    state = updated;
    await CampaignStorage.save(updated);
  }

  Future<CampaignResult> completeLevel(int level, int timeSeconds, int mistakes) async {
    final stage = CampaignStage.fromLevel(level);
    final rng = math.Random();

    final isBoss = stage.isBossLevel(level);
    final bossMult = stage.bossMultiplierForLevel(level);

    final baseReward = _rewardForStage(stage, rng);
    final stars = _computeStars(timeSeconds, mistakes, level, stage);
    final starMultiplier = EconomyConfig.campaignStarMultiplier(stars);

    final mult = starMultiplier * (isBoss ? bossMult : 1.0);
    final finalXp = (baseReward.playerXp * mult).round();
    final finalTokens = isBoss ? (baseReward.tokens * bossMult).round() : baseReward.tokens;
    final finalGems = isBoss ? (baseReward.gems * bossMult).round() : baseReward.gems;

    final levelsGained = await ref.read(playerLevelProvider.notifier).addXp(finalXp);

    List<String> unlockedBgIds = [];
    if (levelsGained > 0) {
      final newLevel = ref.read(playerLevelProvider).level;
      unlockedBgIds = ref.read(cosmeticInventoryProvider.notifier).checkNewUnlocksAtLevel(newLevel);
    }

    await ref.read(walletProvider.notifier).addTokens(finalTokens);
    await ref.read(walletProvider.notifier).addGems(finalGems);

    final updated = state.completeLevel(level, timeSeconds, mistakes, finalXp, finalTokens, finalGems,
        overrideStars: stars);
    state = updated;
    await CampaignStorage.save(updated);
    await ref.read(streakProvider.notifier).onDailyWin();
    unawaited(ref.read(audioServiceProvider).play(AudioEvent.campaignAdvance));

    return CampaignResult(levelsGained: levelsGained, unlockedBgIds: unlockedBgIds, stars: stars, isBoss: isBoss);
  }

  int _computeStars(int timeSeconds, int mistakes, int level, CampaignStage stage) {
    final variant = stage.variant;
    final maxTime = switch (variant.boardSize) { 4 => 60, 6 => 180, 8 => 300, _ => 600 };
    if (stage.isBossLevel(level)) {
      return mistakes == 0 ? 3 : 1;
    }
    final noErrors = mistakes == 0;
    final timeOk = timeSeconds <= maxTime;
    if (noErrors && timeOk) return 3;
    if (noErrors || timeOk) return 2;
    return 1;
  }

  CampaignReward _rewardForStage(CampaignStage stage, math.Random rng) {
    final table = _rewardTable(stage);
    return CampaignReward(
      playerXp: table.xp.roll(rng),
      tokens: table.tokens.roll(rng),
      gems: table.gems.roll(rng),
    );
  }

  CampaignReward previewReward(int level) {
    final stage = CampaignStage.fromLevel(level);
    final isBoss = stage.isBossLevel(level);
    final bossMult = stage.bossMultiplierForLevel(level);
    final mult = isBoss ? bossMult : 1.0;
    final table = _rewardTable(stage);

    return CampaignReward(
      playerXp: (table.previewXp * mult).round(),
      tokens: (table.previewTokens * mult).round(),
      gems: (table.previewGems * mult).round(),
    );
  }

  StageReward _rewardTable(CampaignStage stage) {
    return switch (stage) {
      CampaignStage.miniSudoku => EconomyConfig.campaignMiniSudoku,
      CampaignStage.intermediate => EconomyConfig.campaignIntermediate,
      CampaignStage.advanced => EconomyConfig.campaignAdvanced,
      CampaignStage.assisted => EconomyConfig.campaignAssisted,
      CampaignStage.beginner => EconomyConfig.campaignBeginner,
      CampaignStage.intermediate9 => EconomyConfig.campaignIntermediate9,
      CampaignStage.advanced9 => EconomyConfig.campaignAdvanced9,
      CampaignStage.expert9 => EconomyConfig.campaignExpert9,
      CampaignStage.evil9 => EconomyConfig.campaignEvil9,
      CampaignStage.mythic9 => EconomyConfig.campaignMythic9,
    };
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
