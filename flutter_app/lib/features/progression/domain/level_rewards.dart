import '../../../shared/rarity.dart';
import '../../economy/domain/consumable_type.dart';

/// What kind of cosmetic a milestone unlocks.
enum MilestoneCosmeticKind { avatar, frame, background }

/// A cosmetic of a given rarity. Which exact item is granted is decided when
/// the milestone is claimed (the first one the player does not own yet).
class MilestoneCosmetic {
  final MilestoneCosmeticKind kind;
  final Rarity rarity;

  const MilestoneCosmetic(this.kind, this.rarity);
}

/// Units of a consumable granted by a milestone.
class MilestoneItem {
  final ConsumableType type;
  final int amount;

  const MilestoneItem(this.type, this.amount);
}

/// The reward of one milestone level (spec 5.5). Gems and tokens for simply
/// reaching a level are not here: they come from `EconomyConfig`.
class LevelReward {
  final int level;
  final List<MilestoneCosmetic> cosmetics;
  final List<MilestoneItem> items;

  /// Extra roulette spins.
  final int rouletteSpins;

  const LevelReward({
    required this.level,
    this.cosmetics = const [],
    this.items = const [],
    this.rouletteSpins = 0,
  });

  String get id => 'reward_lvl$level';
  String get name => 'Hito del nivel $level';
}

class LevelRewardRegistry {
  LevelRewardRegistry._();

  static const List<LevelReward> _rewards = [
    LevelReward(
      level: 5,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.avatar, Rarity.common)],
      items: [MilestoneItem(ConsumableType.hint, 5)],
    ),
    LevelReward(
      level: 10,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.avatar, Rarity.rare)],
      items: [MilestoneItem(ConsumableType.streakShield, 1)],
    ),
    LevelReward(
      level: 15,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.frame, Rarity.rare)],
      items: [MilestoneItem(ConsumableType.advancedNote, 5)],
    ),
    LevelReward(
      level: 20,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.avatar, Rarity.epic)],
      items: [MilestoneItem(ConsumableType.hint, 10)],
    ),
    LevelReward(
      level: 25,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.background, Rarity.epic)],
      items: [MilestoneItem(ConsumableType.errorShield, 2)],
    ),
    LevelReward(
      level: 30,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.frame, Rarity.epic)],
      rouletteSpins: 3,
    ),
    LevelReward(
      level: 40,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.background, Rarity.legendary)],
      items: [MilestoneItem(ConsumableType.hint, 15)],
    ),
    LevelReward(
      level: 50,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.avatar, Rarity.legendary)],
      items: [MilestoneItem(ConsumableType.revive, 2)],
    ),
    LevelReward(
      level: 60,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.frame, Rarity.legendary)],
      items: [MilestoneItem(ConsumableType.errorShield, 3)],
    ),
    // Level 65 and 90 are not in the spec 5.5 table. The spec also asks for a
    // milestone at least every 10 levels up to 100, which its table breaks
    // (60 -> 75 -> 100). Level 65 is where the spec unlocks a legendary
    // background; level 90 repeats the level 60 reward (3 error shields).
    LevelReward(
      level: 65,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.background, Rarity.legendary)],
    ),
    LevelReward(
      level: 75,
      cosmetics: [MilestoneCosmetic(MilestoneCosmeticKind.background, Rarity.legendary)],
      rouletteSpins: 5,
    ),
    LevelReward(
      level: 90,
      items: [MilestoneItem(ConsumableType.errorShield, 3)],
    ),
    LevelReward(
      level: 100,
      cosmetics: [
        MilestoneCosmetic(MilestoneCosmeticKind.avatar, Rarity.mythic),
        MilestoneCosmetic(MilestoneCosmeticKind.background, Rarity.mythic),
      ],
      items: [MilestoneItem(ConsumableType.revive, 5)],
    ),
  ];

  /// The milestone of exactly [level], if there is one.
  static List<LevelReward> unlockedAt(int level) {
    return _rewards.where((r) => r.level == level).toList();
  }

  /// Milestones up to [newLevel] whose id is not in [alreadyClaimed].
  static List<LevelReward> checkNewUnlocks(int newLevel, Set<String> alreadyClaimed) {
    return _rewards.where((r) => r.level <= newLevel && !alreadyClaimed.contains(r.id)).toList();
  }

  static List<LevelReward> get all => List.unmodifiable(_rewards);
}
