import '../../economy/domain/economy_config.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/level_up_grant.dart';

/// Everything the player received for reaching a daily-streak milestone, as it
/// really happened (a full shield inventory or an owned cosmetic change it).
class StreakMilestoneGrant {
  final int days;
  final int tokens;
  final int gems;

  /// Shields actually added to the inventory.
  final int shieldsAdded;

  /// Tokens paid instead of a shield that did not fit (the inventory was full).
  final int shieldCompensationTokens;

  final int wheelSpins;

  /// The cosmetic unlocked, or null when there was none or it was paid back.
  final GrantedCosmetic? cosmetic;

  /// Gems paid back because the cosmetic was already owned.
  final int refundGems;

  /// Passive bonuses this milestone switches on (fractions, 0 = none).
  final double gemBonus;
  final double xpBonus;

  const StreakMilestoneGrant({
    required this.days,
    this.tokens = 0,
    this.gems = 0,
    this.shieldsAdded = 0,
    this.shieldCompensationTokens = 0,
    this.wheelSpins = 0,
    this.cosmetic,
    this.refundGems = 0,
    this.gemBonus = 0.0,
    this.xpBonus = 0.0,
  });

  /// Tokens the player received in total, shield compensation included.
  int get totalTokens => tokens + shieldCompensationTokens;

  /// Gems the player received in total, cosmetic refund included.
  int get totalGems => gems + refundGems;

  /// Everything received, one entry per thing, with its Spanish text.
  List<StreakRewardItem> get items => [
        if (totalTokens > 0) StreakRewardItem(StreakRewardKind.tokens, '+$totalTokens fichas'),
        if (totalGems > 0) StreakRewardItem(StreakRewardKind.gems, '+$totalGems gemas'),
        if (shieldsAdded > 0) StreakRewardItem(StreakRewardKind.shield, '+$shieldsAdded protector de racha'),
        if (shieldCompensationTokens > 0)
          StreakRewardItem(
            StreakRewardKind.shield,
            'Protector de racha: inventario lleno, +$shieldCompensationTokens fichas a cambio',
          ),
        if (wheelSpins > 0)
          StreakRewardItem(StreakRewardKind.wheelSpin, '+$wheelSpins ${wheelSpins == 1 ? 'giro' : 'giros'} de ruleta'),
        if (cosmetic != null)
          StreakRewardItem(
            cosmetic!.kind == MilestoneCosmeticKind.frame ? StreakRewardKind.frame : StreakRewardKind.chest,
            '${_cosmeticKindLabel(cosmetic!)}: ${cosmetic!.name} (${cosmetic!.rarity.label})',
          ),
        if (refundGems > 0)
          StreakRewardItem(StreakRewardKind.gems, 'Ya tenías el cosmético: +$refundGems gemas'),
        if (gemBonus > 0)
          StreakRewardItem(StreakRewardKind.gemBonus, '+${_percent(gemBonus)} % de gemas en cada partida'),
        if (xpBonus > 0)
          StreakRewardItem(StreakRewardKind.xpBonus, '+${_percent(xpBonus)} % de XP en cada partida'),
      ];

  /// Player-visible lines, one per thing received (Spanish).
  List<String> get summaryLines => [for (final item in items) item.text];

  static String _percent(double fraction) => (fraction * 100).round().toString();

  static String _cosmeticKindLabel(GrantedCosmetic c) => switch (c.kind) {
        MilestoneCosmeticKind.avatar => 'Avatar',
        MilestoneCosmeticKind.frame => 'Marco',
        MilestoneCosmeticKind.background => 'Fondo',
      };
}

/// What kind of thing a milestone item is (the screens pick its icon by it).
enum StreakRewardKind { tokens, gems, shield, wheelSpin, chest, frame, gemBonus, xpBonus }

/// One thing a milestone pays, with its Spanish text.
class StreakRewardItem {
  final StreakRewardKind kind;
  final String text;
  const StreakRewardItem(this.kind, this.text);
}

/// The milestones of the daily streak with the Spanish text of what each pays.
/// Used by the streak screens, so the list always matches [EconomyConfig].
extension DailyStreakMilestoneText on DailyStreakMilestone {
  /// What the milestone hands out once, in the order it is shown.
  List<StreakRewardItem> get rewardItems => [
        if (tokens > 0) StreakRewardItem(StreakRewardKind.tokens, '$tokens fichas'),
        if (gems > 0) StreakRewardItem(StreakRewardKind.gems, '$gems gemas'),
        if (shields > 0) StreakRewardItem(StreakRewardKind.shield, '$shields protector de racha'),
        if (wheelSpins > 0)
          StreakRewardItem(StreakRewardKind.wheelSpin, '$wheelSpins ${wheelSpins == 1 ? 'giro' : 'giros'} de ruleta'),
        if (cosmetic == StreakCosmeticReward.rareChest)
          const StreakRewardItem(StreakRewardKind.chest, 'Cofre con cosmético Raro o mejor'),
        if (cosmetic == StreakCosmeticReward.legendaryFrame)
          const StreakRewardItem(StreakRewardKind.frame, 'Marco Legendario'),
      ];

  /// The passive bonuses the milestone switches on.
  List<StreakRewardItem> get bonusItems => [
        if (gemBonus > 0)
          StreakRewardItem(StreakRewardKind.gemBonus, '+${(gemBonus * 100).round()} % de gemas por partida'),
        if (xpBonus > 0)
          StreakRewardItem(StreakRewardKind.xpBonus, '+${(xpBonus * 100).round()} % de XP por partida'),
      ];
}
