import '../../../shared/rarity.dart';
import '../../economy/domain/consumable_type.dart';
import 'level_rewards.dart';

/// Units of a consumable a level actually gave. [added] can be less than
/// [requested] when the inventory was near its cap.
class GrantedItem {
  final ConsumableType type;
  final int requested;
  final int added;

  const GrantedItem({required this.type, required this.requested, required this.added});

  bool get cutByCap => added < requested;
}

/// A cosmetic a milestone really unlocked.
class GrantedCosmetic {
  final MilestoneCosmeticKind kind;
  final String id;
  final String name;
  final Rarity rarity;

  /// Image to show for backgrounds.
  final String? assetPath;

  const GrantedCosmetic({
    required this.kind,
    required this.id,
    required this.name,
    required this.rarity,
    this.assetPath,
  });
}

/// Everything the player received for reaching [level]: the gems and tokens of
/// the level plus, on a milestone, cosmetics, items and roulette spins.
class LevelUpGrant {
  final int level;
  final int gems;
  final int tokens;
  final List<GrantedItem> items;
  final int rouletteSpins;
  final List<GrantedCosmetic> cosmetics;

  /// Gems paid back for cosmetics the player already owned.
  final int refundGems;

  /// Cosmetics of the milestone that could not be granted (no asset of that
  /// rarity exists yet).
  final List<MilestoneCosmetic> skippedCosmetics;

  const LevelUpGrant({
    required this.level,
    required this.gems,
    required this.tokens,
    this.items = const [],
    this.rouletteSpins = 0,
    this.cosmetics = const [],
    this.refundGems = 0,
    this.skippedCosmetics = const [],
  });

  /// This grant plus [extra] cosmetics (backgrounds unlocked by reaching the level).
  LevelUpGrant withCosmetics(List<GrantedCosmetic> extra) {
    if (extra.isEmpty) return this;
    return LevelUpGrant(
      level: level,
      gems: gems,
      tokens: tokens,
      items: items,
      rouletteSpins: rouletteSpins,
      cosmetics: [...cosmetics, ...extra],
      refundGems: refundGems,
      skippedCosmetics: skippedCosmetics,
    );
  }

  /// Player-visible lines, one per thing received (not the cosmetics, which
  /// get their own unlock screen).
  List<String> get summaryLines => [
        if (gems + refundGems > 0) '+${gems + refundGems} gemas',
        if (tokens > 0) '+$tokens fichas',
        for (final item in items)
          if (item.added > 0)
            '+${item.added} ${item.added == 1 ? item.type.label : item.type.pluralLabel}'
                '${item.cutByCap ? ' (inventario lleno)' : ''}'
          else
            '${item.type.pluralLabel}: inventario lleno',
        if (rouletteSpins > 0) '+$rouletteSpins ${rouletteSpins == 1 ? 'giro' : 'giros'} de ruleta',
      ];
}
