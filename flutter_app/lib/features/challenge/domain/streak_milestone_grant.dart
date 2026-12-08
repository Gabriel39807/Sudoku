import '../../economy/domain/economy_config.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/level_up_grant.dart';
import '../../../l10n/catalog/catalog.dart';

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
        if (totalTokens > 0) StreakRewardItem(StreakRewardKind.tokens, trf('+{totalTokens} fichas', {'totalTokens': totalTokens})),
        if (totalGems > 0) StreakRewardItem(StreakRewardKind.gems, trf('+{totalGems} gemas', {'totalGems': totalGems})),
        if (shieldsAdded > 0) StreakRewardItem(StreakRewardKind.shield, trf('+{shieldsAdded} protector de racha', {'shieldsAdded': shieldsAdded})),
        if (shieldCompensationTokens > 0)
          StreakRewardItem(
            StreakRewardKind.shield,
            trf('Protector de racha: inventario lleno, +{shieldCompensationTokens} fichas a cambio', {'shieldCompensationTokens': shieldCompensationTokens}),
          ),
        if (wheelSpins > 0)
          StreakRewardItem(StreakRewardKind.wheelSpin, wheelSpins == 1 ? tr('+1 giro de ruleta') : trf('+{n} giros de ruleta', {'n': wheelSpins})),
        if (cosmetic != null)
          StreakRewardItem(
            cosmetic!.kind == MilestoneCosmeticKind.frame ? StreakRewardKind.frame : StreakRewardKind.chest,
            trf('{a0}: {a1} ({a2})', {'a0': _cosmeticKindLabel(cosmetic!), 'a1': cosmetic!.name, 'a2': cosmetic!.rarity.label}),
          ),
        if (refundGems > 0)
          StreakRewardItem(StreakRewardKind.gems, trf('Ya tenías el cosmético: +{refundGems} gemas', {'refundGems': refundGems})),
        if (gemBonus > 0)
          StreakRewardItem(StreakRewardKind.gemBonus, trf('+{a0} % de gemas en cada partida', {'a0': _percent(gemBonus)})),
        if (xpBonus > 0)
          StreakRewardItem(StreakRewardKind.xpBonus, trf('+{a0} % de XP en cada partida', {'a0': _percent(xpBonus)})),
      ];

  /// Player-visible lines, one per thing received (Spanish).
  List<String> get summaryLines => [for (final item in items) item.text];

  static String _percent(double fraction) => (fraction * 100).round().toString();

  static String _cosmeticKindLabel(GrantedCosmetic c) => switch (c.kind) {
        MilestoneCosmeticKind.avatar => tr('Avatar'),
        MilestoneCosmeticKind.frame => tr('Marco'),
        MilestoneCosmeticKind.background => tr('Fondo'),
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
        if (tokens > 0) StreakRewardItem(StreakRewardKind.tokens, trf('{tokens} fichas', {'tokens': tokens})),
        if (gems > 0) StreakRewardItem(StreakRewardKind.gems, trf('{gems} gemas', {'gems': gems})),
        if (shields > 0) StreakRewardItem(StreakRewardKind.shield, trf('{shields} protector de racha', {'shields': shields})),
        if (wheelSpins > 0)
          StreakRewardItem(StreakRewardKind.wheelSpin, wheelSpins == 1 ? tr('1 giro de ruleta') : trf('{n} giros de ruleta', {'n': wheelSpins})),
        if (cosmetic == StreakCosmeticReward.rareChest)
          StreakRewardItem(StreakRewardKind.chest, tr('Cofre con cosmético Raro o mejor')),
        if (cosmetic == StreakCosmeticReward.legendaryFrame)
          StreakRewardItem(StreakRewardKind.frame, tr('Marco Legendario')),
      ];

  /// The passive bonuses the milestone switches on.
  List<StreakRewardItem> get bonusItems => [
        if (gemBonus > 0)
          StreakRewardItem(StreakRewardKind.gemBonus, trf('+{a0} % de gemas por partida', {'a0': (gemBonus * 100).round()})),
        if (xpBonus > 0)
          StreakRewardItem(StreakRewardKind.xpBonus, trf('+{a0} % de XP por partida', {'a0': (xpBonus * 100).round()})),
      ];
}
