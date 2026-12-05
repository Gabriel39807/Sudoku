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
    'frame_ocean': 150,
    'frame_rose': 160,
    'frame_lime': 160,
    'frame_gold': 200,
    'frame_rainbow': 200,
    'frame_flowers': 420,
    'frame_laurel': 450,
    'frame_hearts': 400,
    'frame_candy': 460,
    'frame_bloom': 1100,
    'frame_ice': 1050,
    'frame_bubbles': 1000,
    'frame_stars': 1150,
    'frame_fire': 2100,
    'frame_storm': 2200,
    'frame_sakura': 2150,
    'frame_bluefire': 3600,
    'frame_crown': 3800,
    'frame_red': 150,
    'frame_violet': 160,
    'frame_orange': 160,
    'frame_black': 190,
    'frame_copper': 180,
    'frame_mint': 170,
    'frame_sky': 170,
    'frame_stripes': 180,
    'frame_bee': 180,
    'frame_pearls': 200,
    'frame_gumballs': 200,
    'frame_scallop': 170,
    'frame_petal': 190,
    'frame_pixel': 200,
    'frame_paws': 400,
    'frame_paws_pink': 420,
    'frame_clover': 440,
    'frame_notes': 450,
    'frame_snowflake': 430,
    'frame_sea': 460,
    'frame_confetti': 440,
    'frame_gears': 480,
    'frame_emerald': 500,
    'frame_sapphire': 500,
    'frame_lavender': 420,
    'frame_olive': 450,
    'frame_love': 480,
    'frame_mintcandy': 460,
    'frame_butterflies': 1150,
    'frame_monarch': 1100,
    'frame_blizzard': 1050,
    'frame_tide': 1000,
    'frame_party': 1000,
    'frame_concert': 1100,
    'frame_clockwork': 1150,
    'frame_retro': 1100,
    'frame_toxic': 1200,
    'frame_sunset': 1200,
    'frame_lucky': 1050,
    'frame_halloween': 1200,
    'frame_comet': 2100,
    'frame_meteor': 2200,
    'frame_aurora': 2250,
    'frame_runes': 2150,
    'frame_vampire': 2200,
    'frame_redstorm': 2250,
    'frame_greenfire': 2150,
    'frame_emberdragon': 2300,
    'frame_cosmos': 3600,
    'frame_arcane': 3800,
    'frame_icephoenix': 3900,
    'frame_goldfire': 4000,
    'frame_candyland': 1050,
    'frame_soccer': 1000,
    'frame_race': 1100,
    'frame_panda': 1150,
    'frame_kittens': 1080,
    'frame_beehive': 1020,
    'frame_xmas': 1180,
    'frame_aquarium': 1200,
    'frame_train': 2100,
    'frame_lanterns': 2000,
    'frame_spooky': 2150,
    'frame_steampunk': 2200,
    'frame_slime': 2050,
    'frame_castle': 2250,
    'frame_solar': 3700,
    'frame_serpent': 4000,
    'frame_pharaoh': 3900,
    'frame_fireworks': 3600,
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
      for (final f in AvatarFrameCatalog.all.where((f) => f.id != 'none' && !f.id.startsWith('col_'))) {
        final band = bands[f.rarity]!;
        expect(f.gemCost, inInclusiveRange(band[0], band[1]), reason: f.id);
      }
    });
  });

  group('Avatar prices', () {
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
    test('avatars plus frames cost 195,940 gems', () {
      final total = [
        ...ShopCatalog.premiumAvatars,
        ...ShopCatalog.premiumAvatarFrames,
      ].fold<int>(0, (sum, e) => sum + e.gemCost);
      expect(total, 195940);
    });
  });
}
