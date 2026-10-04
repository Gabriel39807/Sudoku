import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const framePrices = {
    'frame_metallic': 150,
    'frame_minimal': 200,
    'frame_energy': 400,
    'frame_crystal': 500,
    'frame_neon': 1000,
    'frame_cosmic': 1200,
    'frame_dragon': 2000,
    'frame_phoenix': 2300,
    'frame_void': 3500,
    'frame_aether': 4000,
  };

  group('Frame prices (spec 5.4)', () {
    test('shop catalog uses the new frame prices', () {
      final actual = {
        for (final f in ShopCatalog.premiumAvatarFrames) f.id: f.gemCost,
      };
      expect(actual, framePrices);
    });

    test('frame definitions use the same prices as the shop', () {
      for (final e in framePrices.entries) {
        expect(AvatarFrameCatalog.byId(e.key)!.gemCost, e.value, reason: e.key);
      }
    });

    test('frame prices fall in the spec band of their rarity', () {
      const bands = {
        Rarity.common: [150, 200],
        Rarity.rare: [400, 500],
        Rarity.epic: [1000, 1200],
        Rarity.legendary: [2000, 2300],
        Rarity.mythic: [3500, 4000],
      };
      for (final f in AvatarFrameCatalog.all.where((f) => f.id != 'none')) {
        final band = bands[f.rarity]!;
        expect(f.gemCost, inInclusiveRange(band[0], band[1]), reason: f.id);
      }
    });
  });

  group('Avatar prices (unchanged)', () {
    test('shop avatars and avatar definitions agree on price and rarity', () {
      for (final a in ShopCatalog.premiumAvatars) {
        final def = AvatarCatalog.byId(a.id)!;
        expect(def.gemCost, a.gemCost, reason: a.id);
        expect(def.rarity.name, a.rarity, reason: a.id);
      }
    });

    test('avatar prices fall in the spec band of their rarity', () {
      const bands = {
        'common': [100, 150],
        'rare': [250, 400],
        'epic': [600, 900],
        'legendary': [1200, 1800],
        'mythic': [2500, 3000],
      };
      for (final a in ShopCatalog.premiumAvatars) {
        final band = bands[a.rarity]!;
        expect(a.gemCost, inInclusiveRange(band[0], band[1]), reason: a.id);
      }
    });
  });

  group('Full catalog', () {
    test('avatars plus frames cost 31,900 gems', () {
      final total = [
        ...ShopCatalog.premiumAvatars,
        ...ShopCatalog.premiumAvatarFrames,
      ].fold<int>(0, (sum, e) => sum + e.gemCost);
      expect(total, 31900);
    });
  });
}
