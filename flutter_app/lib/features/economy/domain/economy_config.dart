import 'dart:math' as math;

/// An inclusive integer range used to roll a reward (for example 6-8 gems).
///
/// [roll] draws with `min + rng.nextInt(max - min + 1)`, so a range of
/// `RewardRange(6, 8)` behaves exactly like the old `6 + rng.nextInt(3)`.
class RewardRange {
  final int min;
  final int max;

  const RewardRange(this.min, this.max) : assert(max >= min);

  int roll(math.Random rng) => min + rng.nextInt(max - min + 1);
}

/// Reward table of one campaign stage: the ranges a level of the stage rolls
/// its base reward in (see `CampaignRewardCalculator`).
class StageReward {
  final RewardRange xp;
  final RewardRange tokens;
  final RewardRange gems;

  const StageReward({
    required this.xp,
    required this.tokens,
    required this.gems,
  });
}

/// A pack of wheel spins sold for tokens.
class SpinPack {
  final int tokenCost;
  final int spins;

  const SpinPack({required this.tokenCost, required this.spins});
}

/// One prize of the lucky wheel: [id] (see `WheelReward`), the [amount] it
/// gives (units, or the multiplier for `x2_reward`) and its [weight] in the draw.
class WheelPrizeSpec {
  final String id;
  final int amount;
  final int weight;

  const WheelPrizeSpec(this.id, {required this.amount, required this.weight});
}

/// Minimum perfect-streak length that grants [multiplier] on gems.
class StreakGemTier {
  final int minStreak;
  final double multiplier;

  const StreakGemTier(this.minStreak, this.multiplier);
}

/// The cosmetic a daily-streak milestone gives besides currency.
enum StreakCosmeticReward {
  none,

  /// A random cosmetic of Rare rarity or better (see
  /// [EconomyConfig.dailyStreakChestRarityWeights]).
  rareChest,

  /// A Legendary avatar frame.
  legendaryFrame,
}

/// One milestone of the daily streak (spec 5.1). It is paid once per streak run.
///
/// [gemBonus] and [xpBonus] are passive bonuses (fractions: 0.05 = +5 %) that
/// apply to every finished game while the streak is at least [days]; 0 means
/// the milestone does not change that bonus.
class DailyStreakMilestone {
  final int days;
  final int tokens;
  final int gems;
  final int shields;
  final int wheelSpins;
  final double gemBonus;
  final double xpBonus;
  final StreakCosmeticReward cosmetic;

  const DailyStreakMilestone({
    required this.days,
    this.tokens = 0,
    this.gems = 0,
    this.shields = 0,
    this.wheelSpins = 0,
    this.gemBonus = 0.0,
    this.xpBonus = 0.0,
    this.cosmetic = StreakCosmeticReward.none,
  });
}

/// Cosmetic odds of one kind of campaign chest (spec 5.4): the chance that the
/// chest holds a cosmetic and, when it does, the weights of its rarity (by
/// `Rarity.name`).
class ChestCosmeticOdds {
  final int chancePercent;
  final Map<String, int> rarityWeights;

  const ChestCosmeticOdds({required this.chancePercent, required this.rarityWeights});
}

/// Single place for the economy numbers (rewards, prices, caps).
///
/// Everything here is pure Dart so it can be read from any layer and tested
/// without Flutter. Only numbers live here; the logic that uses them stays in
/// the providers and domain models.
class EconomyConfig {
  EconomyConfig._();

  // ── Rewards per finished game ──────────────────────────────────────────

  /// Gems per finished game, by difficulty id ('daily' is the daily challenge).
  static const gameGemRanges = <String, RewardRange>{
    'easy': RewardRange(6, 8),
    'intermediate': RewardRange(8, 10),
    'hard': RewardRange(10, 12),
    'expert': RewardRange(12, 15),
    'evil': RewardRange(15, 18),
    'mythic': RewardRange(20, 25),
    'daily': RewardRange(8, 10),
  };

  /// Extra gems for the first game won each day: the reason to come back, and
  /// what keeps the collections within reach.
  static const firstWinOfDayGemBonus = 40;

  /// Tokens per finished game, by difficulty id.
  static const gameTokensByDifficulty = <String, int>{
    'easy': 2,
    'intermediate': 3,
    'hard': 4,
    'expert': 6,
    'evil': 8,
    'mythic': 12,
  };

  /// Tokens the daily challenge pays (it has no difficulty of its own).
  static const dailyChallengeTokens = 10;

  /// Extra gems (fraction of the base) for a game with no errors, no hints and
  /// no autocomplete.
  static const gamePerfectGemBonus = 0.20;

  /// Extra gems (fraction of the base) for a game with no errors that used
  /// hints or autocomplete.
  static const gameNoErrorsGemBonus = 0.15;

  /// Guaranteed extra tokens on a perfect game (no errors, hints or autocomplete).
  static const gamePerfectBonusTokens = 1;

  // ── Perfect-win streak (consecutive perfect wins: no errors, hints or autocomplete) ──

  /// Gem multiplier by perfect-win streak, highest tier first.
  /// This is NOT the daily-login streak.
  static const perfectStreakGemTiers = <StreakGemTier>[
    StreakGemTier(30, 1.20),
    StreakGemTier(20, 1.15),
    StreakGemTier(10, 1.10),
    StreakGemTier(1, 1.05),
  ];

  static double perfectStreakGemMultiplier(int streak) {
    for (final tier in perfectStreakGemTiers) {
      if (streak >= tier.minStreak) return tier.multiplier;
    }
    return 1.0;
  }

  /// Perfect-win streak lengths that pay a one-time bonus when reached
  /// (gems = streak x [perfectStreakMilestoneGemsPerWin], tokens = streak x
  /// [perfectStreakMilestoneTokensPerWin]).
  static const perfectStreakMilestones = <int>[10, 25, 50];
  static const perfectStreakMilestoneGemsPerWin = 2;
  static const perfectStreakMilestoneTokensPerWin = 1;

  // ── Daily streak (consecutive days with a win, spec 5.1) ───────────────
  // Not the perfect-win streak above.

  /// Milestones of the daily streak, in ascending order. Each is paid once per
  /// streak run: when the streak is lost they can be earned again.
  static const dailyStreakMilestones = <DailyStreakMilestone>[
    DailyStreakMilestone(days: 3, tokens: 15),
    DailyStreakMilestone(days: 7, tokens: 30, shields: 1, gemBonus: 0.05),
    DailyStreakMilestone(days: 14, tokens: 50, gems: 25, xpBonus: 0.10),
    DailyStreakMilestone(days: 30, tokens: 100, gems: 60, wheelSpins: 1, gemBonus: 0.10),
    DailyStreakMilestone(days: 60, tokens: 200, gems: 120, cosmetic: StreakCosmeticReward.rareChest),
    DailyStreakMilestone(days: 100, tokens: 300, gems: 200, cosmetic: StreakCosmeticReward.legendaryFrame),
  ];

  /// Rarity odds of the cosmetic of the 60-day chest, by `Rarity.name`. They
  /// are the boss-chest odds (spec 5.4): Rare or better.
  static const dailyStreakChestRarityWeights = <String, int>{
    'rare': 55,
    'epic': 35,
    'legendary': 10,
  };

  /// Passive gem bonus of a daily streak of [streak] days. The best milestone
  /// reached wins: the 10 % of day 30 replaces the 5 % of day 7, it does not add
  /// to it.
  static double dailyStreakGemBonusFor(int streak) => _bestStreakBonus(streak, (m) => m.gemBonus);

  /// Passive XP bonus of a daily streak of [streak] days (same rule as gems).
  static double dailyStreakXpBonusFor(int streak) => _bestStreakBonus(streak, (m) => m.xpBonus);

  static double _bestStreakBonus(int streak, double Function(DailyStreakMilestone) pick) {
    var best = 0.0;
    for (final m in dailyStreakMilestones) {
      if (m.days <= streak && pick(m) > 0) best = pick(m);
    }
    return best;
  }

  // ── Player level ───────────────────────────────────────────────────────

  /// Gems granted for reaching [level]: 10 up to level 24, 15 from 25 to 49,
  /// 20 from 50.
  static int levelUpGemsFor(int level) => level >= 50 ? 20 : (level >= 25 ? 15 : 10);

  /// Tokens granted for reaching [level]: 10 up to level 49, 15 from 50.
  static int levelUpTokensFor(int level) => level >= 50 ? 15 : 10;

  /// A cosmetic the player already owns is paid back as this fraction of its
  /// price in gems.
  static const duplicateCosmeticRefund = 0.35;

  // ── Daily missions ─────────────────────────────────────────────────────

  static const missionXpEasy = RewardRange(15, 25);
  static const missionXpMedium = RewardRange(30, 45);
  static const missionXpHard = RewardRange(50, 70);
  static const missionXpElite = RewardRange(80, 120);

  static const missionGemsEasy = RewardRange(2, 4);
  static const missionGemsMedium = RewardRange(4, 7);
  static const missionGemsHard = RewardRange(8, 12);
  static const missionGemsElite = RewardRange(15, 25);

  /// Tokens a mission pays, fixed by difficulty (spec 5.7).
  static const missionTokensEasy = 5;
  static const missionTokensMedium = 8;
  static const missionTokensHard = 12;
  static const missionTokensElite = 20;

  // ── Campaign ───────────────────────────────────────────────────────────

  /// Reward multiplier by stars earned in a level.
  static double campaignStarMultiplier(int stars) => switch (stars) {
        1 => 1.10,
        2 => 1.20,
        3 => 1.40,
        _ => 1.0,
      };

  /// Par time of a campaign level, in seconds, by board size (4, 6, 8 or 9).
  /// Finishing within it is one of the two conditions of the third star.
  static int campaignParSeconds(int boardSize) => switch (boardSize) {
        4 => 60,
        6 => 180,
        8 => 300,
        _ => 600,
      };

  // Tokens are three times the old values (spec 5.1: campaign level completed,
  // tokens = current value x 3). Gems did not change.
  static const campaignMiniSudoku = StageReward(
    xp: RewardRange(32, 48),
    tokens: RewardRange(3, 6),
    gems: RewardRange(3, 5),
  );
  static const campaignIntermediate = StageReward(
    xp: RewardRange(50, 70),
    tokens: RewardRange(6, 9),
    gems: RewardRange(5, 7),
  );
  static const campaignAdvanced = StageReward(
    xp: RewardRange(72, 98),
    tokens: RewardRange(9, 15),
    gems: RewardRange(7, 9),
  );
  /// Extra pay for playing a harder assist mode. Not used in the campaign,
  /// whose levels set their own limits.
  static const assistXpMultiplier = {'expert': 1.10, 'extreme': 1.25};
  static const assistGemMultiplier = {'extreme': 1.20};

  /// From this many mistakes on, gems and tokens are halved: with unlimited
  /// mistakes a board could be solved by guessing.
  static const guessingErrorThreshold = 6;

  static const campaignAssisted = StageReward(
    xp: RewardRange(105, 135),
    tokens: RewardRange(9, 12),
    gems: RewardRange(7, 9),
  );
  static const campaignBeginner = StageReward(
    xp: RewardRange(125, 155),
    tokens: RewardRange(9, 15),
    gems: RewardRange(8, 10),
  );
  static const campaignIntermediate9 = StageReward(
    xp: RewardRange(140, 170),
    tokens: RewardRange(12, 18),
    gems: RewardRange(10, 12),
  );
  static const campaignAdvanced9 = StageReward(
    xp: RewardRange(155, 190),
    tokens: RewardRange(12, 21),
    gems: RewardRange(10, 12),
  );
  static const campaignExpert9 = StageReward(
    xp: RewardRange(170, 210),
    tokens: RewardRange(15, 24),
    gems: RewardRange(12, 15),
  );
  static const campaignEvil9 = StageReward(
    xp: RewardRange(190, 230),
    tokens: RewardRange(18, 30),
    gems: RewardRange(15, 18),
  );
  static const campaignMythic9 = StageReward(
    xp: RewardRange(210, 260),
    tokens: RewardRange(24, 39),
    gems: RewardRange(18, 22),
  );

  // ── Campaign bosses (mechanics, not rewards) ───────────────────────────

  /// Time attack boss: the countdown is this fraction of the par time of the
  /// level (see `campaignParSeconds`).
  static const bossTimeAttackParFraction = 0.5;

  /// Mixed boss: its countdown is this fraction of the par time (more generous
  /// than a pure time attack because it also removes every help).
  static const bossMixedParFraction = 0.75;

  /// Mixed boss: mistakes it allows before the defeat (the last one is fatal).
  static const bossMixedMaxMistakes = 2;

  /// Perfect boss: the first mistake is the defeat.
  static const bossPerfectMaxMistakes = 1;

  /// First world (dataset stage) where the mixed boss also hides the board
  /// with fog.
  static const bossFogFromWorld = 6;

  /// Seconds a revived time attack gets back when the defeat was the countdown.
  static const reviveExtraSeconds = 60;

  /// How long the "freeze time" consumable stops the clock.
  static const timeFreezeSeconds = 60;

  // ── Campaign chests: cosmetics (spec 5.4) ─────────────────────────────

  /// Odds by chest kind (`ChestType.name`). Mini chests never hold a cosmetic.
  static const chestCosmeticOdds = <String, ChestCosmeticOdds>{
    'world': ChestCosmeticOdds(
      chancePercent: 15,
      rarityWeights: {'common': 70, 'rare': 25, 'epic': 5},
    ),
    'boss': ChestCosmeticOdds(
      chancePercent: 35,
      rarityWeights: {'rare': 55, 'epic': 35, 'legendary': 10},
    ),
    'completion': ChestCosmeticOdds(
      chancePercent: 100,
      rarityWeights: {'epic': 55, 'legendary': 40, 'mythic': 5},
    ),
  };

  /// After this many chest rolls with a cosmetic chance that did not produce an
  /// Epic or better cosmetic, the next one is a guaranteed Epic.
  static const chestPityRolls = 10;

  // ── Wheel ──────────────────────────────────────────────────────────────

  /// Spin packs sold for tokens.
  static const wheelTokenSpinPacks = <SpinPack>[
    SpinPack(tokenCost: 15, spins: 1),
    SpinPack(tokenCost: 50, spins: 4),
    SpinPack(tokenCost: 110, spins: 10),
  ];

  /// Most spins that can be stored at once. A spin pack that would go over it
  /// is refused (nothing is charged); a "free spin" prize may still exceed it.
  static const wheelMaxStoredSpins = 20;

  /// Prize table, in the order the segments are drawn on the wheel (kinds are
  /// interleaved so neighbours never share a color). Total weight is 121.
  static const wheelPrizes = <WheelPrizeSpec>[
    WheelPrizeSpec('token_5', amount: 5, weight: 14),
    WheelPrizeSpec('gem_2', amount: 2, weight: 14),
    WheelPrizeSpec('hint_1', amount: 1, weight: 12),
    WheelPrizeSpec('token_10', amount: 10, weight: 12),
    WheelPrizeSpec('gem_5', amount: 5, weight: 12),
    WheelPrizeSpec('advanced_notes_1', amount: 1, weight: 5),
    WheelPrizeSpec('token_20', amount: 20, weight: 8),
    WheelPrizeSpec('x2_reward', amount: 2, weight: 3),
    WheelPrizeSpec('gem_10', amount: 10, weight: 8),
    WheelPrizeSpec('hint_2', amount: 2, weight: 7),
    WheelPrizeSpec('token_40', amount: 40, weight: 3),
    WheelPrizeSpec('free_spin', amount: 1, weight: 4),
    WheelPrizeSpec('gem_15', amount: 15, weight: 4),
    WheelPrizeSpec('empty', amount: 0, weight: 8),
    WheelPrizeSpec('hint_3', amount: 3, weight: 3),
    WheelPrizeSpec('token_75', amount: 75, weight: 2),
    WheelPrizeSpec('advanced_notes_2', amount: 2, weight: 2),
  ];

  // ── Shop: consumables ──────────────────────────────────────────────────
  // A consumable is paid with tokens OR gems, never both.

  // Paid with tokens.
  static const hintTokenCost = 8;
  static const hintPack5TokenCost = 32;
  static const hintPack15TokenCost = 90;
  static const advancedNoteTokenCost = 3;
  static const advancedNotePack10TokenCost = 24;
  static const streakShieldTokenCost = 60;
  static const streakShieldPack3TokenCost = 150;
  static const errorCheckTokenCost = 6;
  static const eagleEyeTokenCost = 4;

  // Paid with gems.
  static const errorShieldGemCost = 12;
  static const timeFreezeGemCost = 10;
  static const reviveGemCost = 25;

  // ── Inventory caps (how many of each consumable can be held) ───────────

  static const maxHints = 30;
  static const maxAdvancedNotes = 15;
  static const maxStreakShields = 3;
  static const maxErrorChecks = 10;
  static const maxEagleEyes = 10;
  static const maxErrorShields = 5;
  static const maxTimeFreezes = 5;
  static const maxRevives = 3;

  // ── Consumables per game ───────────────────────────────────────────────

  static const campaignFreeHints = 3;
  static const maxBoughtHintsPerGame = 3;
  static const maxErrorShieldsPerGame = 1;
  static const maxTimeFreezesPerGame = 2;
  static const maxRevivesPerGame = 1;

  // ── XP per game (spec 5.2) ─────────────────────────────────────────────
  //
  // XP = round(base * max(xpMinMultiplier, m)), where
  // m = 1 + bonuses - penalties (see `XpCalculator.fromStats`).

  /// Base XP by difficulty id.
  static const xpBaseByDifficulty = <String, int>{
    'easy': 40,
    'intermediate': 65,
    'hard': 100,
    'expert': 150,
    'evil': 220,
    'mythic': 330,
  };

  /// Target time in seconds by difficulty id (used for the speed bonus).
  static const xpTargetSeconds = <String, int>{
    'easy': 480,
    'intermediate': 720,
    'hard': 1080,
    'expert': 1500,
    'evil': 2100,
    'mythic': 3000,
  };

  /// Bonus for a game with no errors, no hints and no autocomplete.
  static const xpCleanBonus = 0.30;

  /// Bonus for finishing under the target time.
  static const xpUnderTargetBonus = 0.10;

  /// Bonus for finishing under [xpFastTargetFraction] of the target time
  /// (replaces [xpUnderTargetBonus], they do not add up).
  static const xpFastBonus = 0.20;
  static const xpFastTargetFraction = 0.8;

  /// Bonus for the best combo (consecutive correct moves) of the game.
  static const xpComboTier1Min = 10;
  static const xpComboTier1Bonus = 0.05;
  static const xpComboTier2Min = 20;
  static const xpComboTier2Bonus = 0.10;

  /// Penalty per hint, up to [xpHintPenaltyMax]. Flat penalties for errors and
  /// autocomplete.
  static const xpHintPenalty = 0.10;
  static const xpHintPenaltyMax = 0.30;
  static const xpErrorPenalty = 0.15;
  static const xpAutocompletePenalty = 0.35;

  /// The multiplier never goes below this.
  static const xpMinMultiplier = 0.25;

  /// Game-level XP multipliers applied after the calculator.
  static const xpDailyChallengeMultiplier = 1.20;
  static const xpFirstWinOfDayMultiplier = 1.30;
}
