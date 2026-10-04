import 'dart:math' as math;

import '../../../shared/rarity.dart';
import '../../economy/domain/economy_config.dart';
import '../../progression/domain/level_rewards.dart';

/// Kind of cosmetic a chest can hold (the same kinds as the level milestones).
typedef CosmeticKind = MilestoneCosmeticKind;

/// One real cosmetic of the catalog a chest can give.
class CosmeticOption {
  final CosmeticKind kind;
  final String id;
  final String name;
  final Rarity rarity;

  /// Price in gems, null for cosmetics that are not sold (backgrounds).
  final int? price;
  final String? assetPath;

  const CosmeticOption({
    required this.kind,
    required this.id,
    required this.name,
    required this.rarity,
    this.price,
    this.assetPath,
  });

  /// Key used to know whether the player owns it.
  String get key => '${kind.name}:$id';
}

/// The cosmetic a chest gave.
class CosmeticPick {
  final CosmeticOption option;

  /// True when the player already owned it: they get [refundGems] instead.
  final bool duplicate;
  final int refundGems;

  /// The rarity of what was really given (lower than the wanted one when the
  /// catalog has nothing of the wanted rarity).
  Rarity get resolvedRarity => option.rarity;

  const CosmeticPick({required this.option, required this.duplicate, required this.refundGems});
}

/// Chooses the cosmetic a chest gives for a rarity.
///
/// Among the items of the rarity it prefers one the player does not own. When
/// they own all of them it picks one and pays 35 % of its price in gems (a
/// background has no price, so it cannot be refunded). When the rarity has no
/// usable item, it falls back to the nearest lower rarity that has one.
class ChestCosmeticPicker {
  ChestCosmeticPicker._();

  static CosmeticPick? pick({
    required Rarity wanted,
    required List<CosmeticOption> catalog,
    required Set<String> owned,
    required math.Random rng,
  }) {
    for (var i = wanted.index; i >= 0; i--) {
      final pool = catalog.where((o) => o.rarity == Rarity.values[i]).toList();
      final unowned = pool.where((o) => !owned.contains(o.key)).toList();
      if (unowned.isNotEmpty) {
        return CosmeticPick(
          option: unowned[rng.nextInt(unowned.length)],
          duplicate: false,
          refundGems: 0,
        );
      }
      final refundable = pool.where((o) => (o.price ?? 0) > 0).toList();
      if (refundable.isNotEmpty) {
        final option = refundable[rng.nextInt(refundable.length)];
        return CosmeticPick(
          option: option,
          duplicate: true,
          refundGems: (option.price! * EconomyConfig.duplicateCosmeticRefund).round(),
        );
      }
    }
    return null;
  }
}
