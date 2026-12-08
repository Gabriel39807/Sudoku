import '../../../l10n/catalog/catalog.dart';
import '../../../shared/rarity.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../../economy/domain/look_unlocks.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/level_up_grant.dart';

/// What the player is told about the levels they just gained: one card per
/// level with what it paid, followed by each piece it unlocked.
List<UnlockReward> levelUpRewards(List<LevelUpGrant> grants) => [
      for (final grant in grants) ...[
        _levelCard(grant),
        for (final cosmetic in grant.cosmetics) _cosmeticCard(cosmetic, grant.level),
      ],
    ];

UnlockReward _levelCard(LevelUpGrant grant) {
  final level = grant.level;
  return UnlockReward(
    id: 'level_up_$level',
    type: RewardType.levelUp,
    rarity: level >= 25
        ? Rarity.legendary
        : level >= 15
            ? Rarity.epic
            : level >= 5
                ? Rarity.rare
                : Rarity.common,
    title: trf('¡Nivel {level}!', {'level': level}),
    cosmeticId: 'level_up_$level',
    metadata: {'level': level, 'lines': [...grant.summaryLines, ...LookUnlocks.announcementsAt(level)]},
  );
}

UnlockReward _cosmeticCard(GrantedCosmetic cosmetic, int level) {
  return UnlockReward(
    id: 'level_reward_${cosmetic.id}',
    type: switch (cosmetic.kind) {
      MilestoneCosmeticKind.avatar => RewardType.avatar,
      MilestoneCosmeticKind.frame => RewardType.frame,
      MilestoneCosmeticKind.background => RewardType.background,
    },
    rarity: cosmetic.rarity,
    title: cosmetic.name,
    description: 'Recompensa del nivel $level',
    cosmeticId: cosmetic.id,
    metadata: cosmetic.assetPath == null ? null : {'assetPath': cosmetic.assetPath},
  );
}
