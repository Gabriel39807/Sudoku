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

  /// Player-visible lines, one per thing received (Spanish).
  List<String> get summaryLines => [
        if (totalTokens > 0) '+$totalTokens fichas',
        if (totalGems > 0) '+$totalGems gemas',
        if (shieldsAdded > 0) '+$shieldsAdded protector de racha',
        if (shieldCompensationTokens > 0)
          'Protector de racha: inventario lleno, +$shieldCompensationTokens fichas a cambio',
        if (wheelSpins > 0) '+$wheelSpins ${wheelSpins == 1 ? 'giro' : 'giros'} de ruleta',
        if (cosmetic != null) '${_cosmeticKindLabel(cosmetic!)}: ${cosmetic!.name} (${cosmetic!.rarity.label})',
        if (refundGems > 0) 'Ya tenías el cosmético: +$refundGems gemas',
        if (gemBonus > 0) '+${_percent(gemBonus)} % de gemas en cada partida',
        if (xpBonus > 0) '+${_percent(xpBonus)} % de XP en cada partida',
      ];

  static String _percent(double fraction) => (fraction * 100).round().toString();

  static String _cosmeticKindLabel(GrantedCosmetic c) => switch (c.kind) {
        MilestoneCosmeticKind.avatar => 'Avatar',
        MilestoneCosmeticKind.frame => 'Marco',
        MilestoneCosmeticKind.background => 'Fondo',
      };
}

/// The milestones of the daily streak with the Spanish text of what each pays.
/// Used by the streak screens, so the list always matches [EconomyConfig].
extension DailyStreakMilestoneText on DailyStreakMilestone {
  /// What the milestone pays, one short phrase per item.
  List<String> get rewardLines => [
        if (tokens > 0) '$tokens fichas',
        if (gems > 0) '$gems gemas',
        if (shields > 0) '$shields protector de racha',
        if (wheelSpins > 0) '$wheelSpins ${wheelSpins == 1 ? 'giro' : 'giros'} de ruleta',
        if (cosmetic == StreakCosmeticReward.rareChest) 'Cofre con cosmético Raro o mejor',
        if (cosmetic == StreakCosmeticReward.legendaryFrame) 'Marco Legendario',
      ];

  /// Passive bonuses the milestone switches on.
  List<String> get bonusLines => [
        if (gemBonus > 0) '+${(gemBonus * 100).round()} % de gemas por partida',
        if (xpBonus > 0) '+${(xpBonus * 100).round()} % de XP por partida',
      ];
}
