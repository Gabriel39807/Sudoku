import 'dart:math' as math;

import '../../economy/domain/economy_config.dart';
import 'campaign_level.dart';
import 'campaign_progress.dart';
import 'campaign_reward.dart';

/// What a campaign level pays.
///
/// Every level has a fixed base reward: a roll inside the range of its world,
/// seeded with the level number, so the same level always pays the same (and
/// the amount shown before playing is the amount paid). On top of the base:
/// - XP is multiplied by the stars of the win (1.10 / 1.20 / 1.40),
/// - a boss multiplies XP, tokens and gems (x1.5 / x2 / x3 / x5).
///
/// The first clear pays the full reward. A replay only pays the improvement:
/// the difference between the reward of the new best stars and what the level
/// already paid. Replays that do not improve the stars pay nothing, so a level
/// cannot be farmed.
class CampaignRewardCalculator {
  CampaignRewardCalculator._();

  /// Reward table of the world [stage].
  static StageReward tableFor(CampaignStage stage) => switch (stage) {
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

  /// The base reward of [level] (before stars and boss multipliers).
  static CampaignReward baseFor(int level) {
    final table = tableFor(CampaignStage.fromLevel(level));
    final rng = math.Random(level * 7919 + 101);
    return CampaignReward(
      xp: table.xp.roll(rng),
      tokens: table.tokens.roll(rng),
      gems: table.gems.roll(rng),
    );
  }

  /// The whole reward of [level] cleared with [stars].
  static CampaignReward forStars(int level, int stars) {
    final stage = CampaignStage.fromLevel(level);
    final boss = stage.bossMultiplierForLevel(level);
    final base = baseFor(level);
    return CampaignReward(
      xp: (base.xp * EconomyConfig.campaignStarMultiplier(stars) * boss).round(),
      tokens: (base.tokens * boss).round(),
      gems: (base.gems * boss).round(),
    );
  }

  /// The most [level] can pay (three stars). Shown before playing.
  static CampaignReward maxFor(int level) => forStars(level, 3);

  /// What clearing [level] with [stars] pays now, given the saved [previous]
  /// result of that level (null when it was never cleared).
  static CampaignReward payout({
    required int level,
    required int stars,
    required CampaignLevelResult? previous,
  }) {
    final full = forStars(level, stars);
    if (previous == null || !previous.completed) return full;
    if (stars <= previous.stars) return CampaignReward.none;
    return CampaignReward(
      xp: math.max(0, full.xp - previous.xpEarned),
      tokens: math.max(0, full.tokens - previous.tokensEarned),
      gems: math.max(0, full.gems - previous.gemsEarned),
    );
  }
}
