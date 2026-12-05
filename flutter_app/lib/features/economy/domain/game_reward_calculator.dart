import 'dart:math' as math;

import '../../progression/domain/xp_calculator.dart';
import '../../settings/domain/settings_model.dart';
import 'economy_config.dart';

/// Everything the reward of a won game depends on.
class GameRewardInput {
  /// Session difficulty id (`easy` ... `mythic`) or [dailyDifficultyId].
  final String difficulty;
  final int errors;
  final int hints;
  final bool autoCompleted;
  final int elapsedSeconds;
  final int maxCombo;

  /// Current perfect-win streak (consecutive games without errors). This is
  /// NOT the daily-login streak.
  final int perfectStreak;

  /// True when this is the first win of the day (pays more XP).
  final bool firstWinOfDay;

  /// Hook for the daily-login streak: fraction of extra gems per game
  /// (0.05 = +5 %). Zero until the streak milestones grant it.
  final double dailyStreakGemBonus;

  /// Hook for the daily-login streak: fraction of extra XP per game
  /// (0.10 = +10 %). Zero until the streak milestones grant it.
  final double dailyStreakXpBonus;

  /// A shield or a revive was used.
  final bool assisted;
  final bool timeFrozen;

  /// Least demanding assist mode used during the game.
  final AssistMode assistMode;

  /// Difficulty the XP is paid by, when it is not [difficulty] (the daily
  /// challenge pays by the difficulty of its board).
  final String? xpDifficulty;

  const GameRewardInput({
    required this.difficulty,
    required this.errors,
    required this.hints,
    required this.autoCompleted,
    required this.elapsedSeconds,
    required this.maxCombo,
    this.perfectStreak = 0,
    this.firstWinOfDay = false,
    this.dailyStreakGemBonus = 0.0,
    this.dailyStreakXpBonus = 0.0,
    this.assisted = false,
    this.timeFrozen = false,
    this.xpDifficulty,
    this.assistMode = AssistMode.classic,
  });

  bool get isDaily => difficulty == GameRewardCalculator.dailyDifficultyId;

  /// No errors, no hints and no autocomplete.
  bool get isPerfect => errors == 0 && hints == 0 && !autoCompleted && !assisted;

  XpInput get xpInput => XpInput(
        difficulty: xpDifficulty ?? difficulty,
        errors: errors,
        hints: hints,
        autoCompleted: autoCompleted,
        elapsedSeconds: elapsedSeconds,
        maxCombo: maxCombo,
        assisted: assisted,
        timeFrozen: timeFrozen,
      );
}

/// What a won game pays. `GameNotifier` only applies it to the wallet and the
/// player level.
class GameReward {
  final int gems;
  final int tokens;
  final int xp;
  final bool perfect;

  /// XP breakdown before the game-level multipliers (for the victory screen).
  final XpResult xpResult;
  final bool dailyBonusApplied;
  final bool firstWinBonusApplied;
  final AssistMode assistMode;

  /// XP the assist mode added.
  final int assistXp;

  const GameReward({
    required this.gems,
    required this.tokens,
    required this.xp,
    required this.perfect,
    required this.xpResult,
    required this.dailyBonusApplied,
    required this.firstWinBonusApplied,
    this.assistMode = AssistMode.classic,
    this.assistXp = 0,
  });
}

class GameRewardCalculator {
  GameRewardCalculator._();

  /// Difficulty id of the daily challenge session.
  static const dailyDifficultyId = 'daily';

  /// Reward of a won game. [rng] only draws the gems inside their range, so a
  /// seeded generator gives a repeatable result.
  static GameReward compute(GameRewardInput input, math.Random rng) {
    final perfect = input.isPerfect;

    // Gems: roll in the range, bonus for a clean game, perfect-win streak
    // multiplier, then the daily-streak hook.
    final gemsBase = EconomyConfig.gameGemRanges[input.difficulty]?.roll(rng) ?? 0;
    var gems = gemsBase;
    if (perfect) {
      gems = gemsBase + (gemsBase * EconomyConfig.gamePerfectGemBonus).round();
    } else if (input.errors == 0 && !input.assisted) {
      gems = gemsBase + (gemsBase * EconomyConfig.gameNoErrorsGemBonus).round();
    }
    final streakMultiplier = EconomyConfig.perfectStreakGemMultiplier(input.perfectStreak);
    if (streakMultiplier != 1.0) {
      gems = (gems * streakMultiplier).round();
    }
    if (input.dailyStreakGemBonus > 0) {
      gems = (gems * (1 + input.dailyStreakGemBonus)).round();
    }

    final gemBonus = EconomyConfig.assistGemMultiplier[input.assistMode.name];
    if (gemBonus != null) {
      gems = (gems * gemBonus).round();
    }
    final guessing = input.errors >= EconomyConfig.guessingErrorThreshold;
    if (guessing) {
      gems = (gems / 2).round();
    }
    // Flat, after every multiplier.
    if (input.firstWinOfDay && gemsBase > 0) {
      gems += EconomyConfig.firstWinOfDayGemBonus;
    }

    // Tokens: fixed by difficulty (the daily challenge has its own amount) and
    // one guaranteed extra token for a perfect game. Nothing is random.
    final baseTokens = input.isDaily
        ? EconomyConfig.dailyChallengeTokens
        : (EconomyConfig.gameTokensByDifficulty[input.difficulty] ?? 0);
    var tokens = baseTokens + (perfect && baseTokens > 0 ? EconomyConfig.gamePerfectBonusTokens : 0);

    if (guessing) {
      tokens ~/= 2;
    }

    // XP: the 5.2 formula, then the daily challenge and first-win multipliers
    // (they existed before), then the daily-streak hook.
    final xpResult = XpCalculator.fromStats(input.xpInput);
    var xp = xpResult.total;
    if (input.isDaily) {
      xp = (xp * EconomyConfig.xpDailyChallengeMultiplier).round();
    }
    if (input.firstWinOfDay) {
      xp = (xp * EconomyConfig.xpFirstWinOfDayMultiplier).round();
    }
    if (input.dailyStreakXpBonus > 0) {
      xp = (xp * (1 + input.dailyStreakXpBonus)).round();
    }

    final beforeAssist = xp;
    xp = (xp * (EconomyConfig.assistXpMultiplier[input.assistMode.name] ?? 1)).round();

    return GameReward(
      gems: gems,
      tokens: tokens,
      xp: xp,
      perfect: perfect,
      xpResult: xpResult,
      dailyBonusApplied: input.isDaily,
      firstWinBonusApplied: input.firstWinOfDay,
      assistMode: input.assistMode,
      assistXp: xp - beforeAssist,
    );
  }
}
