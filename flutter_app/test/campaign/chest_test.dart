import 'dart:math' as math;

import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/domain/chest_cosmetic_picker.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

/// The generator the chests have always used, to pin the base amounts.
class _Lcg {
  int state;
  _Lcg(this.state);
  int nextInt(int max) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return state % max;
  }
}

WorldChest chest(ChestType type, int level) =>
    WorldChest(id: 'test_$level', level: level, type: type);

void main() {
  group('chests of a world', () {
    test('world 4 has its mini, world, two boss and completion chests', () {
      // The every-ten-levels chests are checked with the grand trophies.
      final chests = chestsForStage(CampaignStage.assisted).where((c) => !c.id.contains('_extra_'));
      expect(chests.map((c) => (c.id, c.level, c.type)), [
        ('s4_mini', 235, ChestType.mini),
        ('s4_world', 245, ChestType.world),
        ('s4_boss_mini', 250, ChestType.boss),
        ('s4_boss_main', 275, ChestType.boss),
        ('s4_complete', 325, ChestType.completion),
      ]);
    });

    test('a world without bosses has mini, world and completion chests', () {
      final chests = chestsForStage(CampaignStage.miniSudoku);
      expect(chests.where((c) => !c.id.contains('_extra_')).map((c) => c.level), [10, 20, 50]);
      expect(chests.last.type, ChestType.completion);
    });

    test('chestsAtLevel finds the chest of a level and nothing elsewhere', () {
      expect(chestsAtLevel(275).single.id, 's4_boss_main');
      expect(chestsAtLevel(325).single.type, ChestType.completion);
      expect(chestsAtLevel(274), isEmpty);
    });

    test('every playable level has at most one chest', () {
      for (final stage in CampaignStage.values.where((s) => !s.comingSoon)) {
        final levels = chestsForStage(stage).map((c) => c.level).toList();
        expect(levels.toSet().length, levels.length, reason: stage.name);
      }
    });

    test('chestById finds any chest by id', () {
      expect(chestById('s4_world')!.level, 245);
      expect(chestById('nope'), isNull);
    });
  });

  group('chest rewards are deterministic per chest', () {
    test('the same chest always rolls the same reward', () {
      for (final c in chestsForStage(CampaignStage.assisted)) {
        final a = c.generateReward(4);
        final b = c.generateReward(4);
        expect([a.tokens, a.gems, a.hints, a.advancedNotes, a.spins, a.cosmeticRarity],
            [b.tokens, b.gems, b.hints, b.advancedNotes, b.spins, b.cosmeticRarity],
            reason: c.id);
      }
    });

    test('the base amounts keep the seeded sequence of the first version', () {
      final rng = _Lcg(10 * 7 + 1 * 13);
      final reward = chest(ChestType.mini, 10).generateReward(1);
      expect(reward.tokens, 1 + rng.nextInt(3));
      expect(reward.gems, 1 + rng.nextInt(2));
      expect(reward.hints, rng.nextInt(2));
    });

    test('a mini chest never holds a cosmetic', () {
      for (var level = 1; level < 200; level++) {
        final r = chest(ChestType.mini, level).generateReward(1);
        expect(r.rollsCosmetic, isFalse);
        expect(r.cosmeticRarity, isNull);
      }
    });
  });

  group('cosmetic odds (spec 5.4)', () {
    // A large sample of distinct chests of one type.
    Map<Rarity?, int> sample(ChestType type) {
      final counts = <Rarity?, int>{};
      for (var level = 1; level <= 6000; level++) {
        final r = chest(type, level).generateReward(1 + level % 9);
        counts[r.cosmeticRarity] = (counts[r.cosmeticRarity] ?? 0) + 1;
      }
      return counts;
    }

    double share(Map<Rarity?, int> counts, Rarity? key) =>
        (counts[key] ?? 0) / counts.values.fold(0, (a, b) => a + b);

    test('world chest: 15 % hold a cosmetic, Common 70 / Rare 25 / Epic 5', () {
      final counts = sample(ChestType.world);
      expect(share(counts, null), closeTo(0.85, 0.02));
      final withCosmetic = 6000 - (counts[null] ?? 0);
      expect((counts[Rarity.common] ?? 0) / withCosmetic, closeTo(0.70, 0.05));
      expect((counts[Rarity.rare] ?? 0) / withCosmetic, closeTo(0.25, 0.05));
      expect((counts[Rarity.epic] ?? 0) / withCosmetic, closeTo(0.05, 0.03));
      expect(counts[Rarity.legendary], isNull);
    });

    test('boss chest: 35 % hold a cosmetic, Rare 55 / Epic 35 / Legendary 10', () {
      final counts = sample(ChestType.boss);
      expect(share(counts, null), closeTo(0.65, 0.02));
      final withCosmetic = 6000 - (counts[null] ?? 0);
      expect((counts[Rarity.rare] ?? 0) / withCosmetic, closeTo(0.55, 0.05));
      expect((counts[Rarity.epic] ?? 0) / withCosmetic, closeTo(0.35, 0.05));
      expect((counts[Rarity.legendary] ?? 0) / withCosmetic, closeTo(0.10, 0.04));
      expect(counts[Rarity.common], isNull);
    });

    test('completion chest: always a cosmetic, Epic 55 / Legendary 40 / Mythic 5', () {
      final counts = sample(ChestType.completion);
      expect(counts[null], isNull);
      expect((counts[Rarity.epic] ?? 0) / 6000, closeTo(0.55, 0.05));
      expect((counts[Rarity.legendary] ?? 0) / 6000, closeTo(0.40, 0.05));
      expect((counts[Rarity.mythic] ?? 0) / 6000, closeTo(0.05, 0.03));
    });

    test('the odds in the config are the ones of the spec', () {
      expect(EconomyConfig.chestCosmeticOdds['world']!.chancePercent, 15);
      expect(EconomyConfig.chestCosmeticOdds['boss']!.chancePercent, 35);
      expect(EconomyConfig.chestCosmeticOdds['completion']!.chancePercent, 100);
      expect(EconomyConfig.chestPityRolls, 10);
    });
  });

  group('pity: a guaranteed Epic after 10 rolls without one', () {
    ChestReward planned(Rarity? rarity, {bool rolls = true}) =>
        ChestReward(rollsCosmetic: rolls, cosmeticRarity: rarity);

    test('a roll without Epic counts for the pity, even with no cosmetic', () {
      final a = ChestPity.resolve(planned(null), 3);
      expect(a.rarity, isNull);
      expect(a.pity, 4);
      final b = ChestPity.resolve(planned(Rarity.rare), 3);
      expect(b.rarity, Rarity.rare);
      expect(b.pity, 4);
    });

    test('an Epic or better resets the counter', () {
      expect(ChestPity.resolve(planned(Rarity.epic), 7).pity, 0);
      expect(ChestPity.resolve(planned(Rarity.legendary), 9).pity, 0);
    });

    test('at 10 the next roll is a guaranteed Epic and resets the counter', () {
      for (final planRarity in [null, Rarity.common, Rarity.rare]) {
        final outcome = ChestPity.resolve(planned(planRarity), 10);
        expect(outcome.rarity, Rarity.epic);
        expect(outcome.guaranteed, isTrue);
        expect(outcome.pity, 0);
      }
    });

    test('a planned Legendary is kept when the pity triggers', () {
      final outcome = ChestPity.resolve(planned(Rarity.legendary), 10);
      expect(outcome.rarity, Rarity.legendary);
      expect(outcome.guaranteed, isFalse);
      expect(outcome.pity, 0);
    });

    test('chests that cannot hold a cosmetic do not touch the counter', () {
      final outcome = ChestPity.resolve(planned(null, rolls: false), 6);
      expect(outcome.pity, 6);
      expect(outcome.rarity, isNull);
    });

    test('nine rolls without Epic do not trigger it yet', () {
      expect(ChestPity.resolve(planned(Rarity.common), 8).rarity, Rarity.common);
    });
  });

  group('ChestCosmeticPicker', () {
    const catalog = [
      CosmeticOption(kind: CosmeticKind.avatar, id: 'c1', name: 'C1', rarity: Rarity.common, price: 100),
      CosmeticOption(kind: CosmeticKind.frame, id: 'c2', name: 'C2', rarity: Rarity.common, price: 200),
      CosmeticOption(kind: CosmeticKind.avatar, id: 'r1', name: 'R1', rarity: Rarity.rare, price: 300),
      CosmeticOption(kind: CosmeticKind.background, id: 'r2', name: 'R2', rarity: Rarity.rare),
    ];

    test('picks an item of the wanted rarity the player does not own', () {
      final pick = ChestCosmeticPicker.pick(
        wanted: Rarity.rare,
        catalog: catalog,
        owned: {'avatar:r1'},
        rng: math.Random(1),
      )!;
      expect(pick.option.id, 'r2');
      expect(pick.duplicate, isFalse);
      expect(pick.refundGems, 0);
    });

    test('is deterministic for the same seed', () {
      final a = ChestCosmeticPicker.pick(wanted: Rarity.common, catalog: catalog, owned: {}, rng: math.Random(7))!;
      final b = ChestCosmeticPicker.pick(wanted: Rarity.common, catalog: catalog, owned: {}, rng: math.Random(7))!;
      expect(a.option.id, b.option.id);
    });

    test('a duplicate pays 35 % of its price in gems', () {
      final pick = ChestCosmeticPicker.pick(
        wanted: Rarity.common,
        catalog: catalog,
        owned: {'avatar:c1', 'frame:c2'},
        rng: math.Random(3),
      )!;
      expect(pick.duplicate, isTrue);
      final price = pick.option.price!;
      expect(pick.refundGems, (price * EconomyConfig.duplicateCosmeticRefund).round());
      expect(pick.refundGems, greaterThan(0));
    });

    test('a rarity with no items falls back to the nearest lower one', () {
      final pick = ChestCosmeticPicker.pick(
        wanted: Rarity.epic,
        catalog: catalog,
        owned: {},
        rng: math.Random(1),
      )!;
      expect(pick.option.rarity, Rarity.rare);
      expect(pick.resolvedRarity, Rarity.rare);
    });

    test('owned items without a price cannot be refunded: falls back lower', () {
      final pick = ChestCosmeticPicker.pick(
        wanted: Rarity.rare,
        catalog: const [
          CosmeticOption(kind: CosmeticKind.background, id: 'bg', name: 'BG', rarity: Rarity.rare),
          CosmeticOption(kind: CosmeticKind.avatar, id: 'c1', name: 'C1', rarity: Rarity.common, price: 100),
        ],
        owned: {'background:bg'},
        rng: math.Random(1),
      )!;
      expect(pick.option.id, 'c1');
    });

    test('returns null when there is nothing at all', () {
      expect(
        ChestCosmeticPicker.pick(wanted: Rarity.common, catalog: const [], owned: {}, rng: math.Random(1)),
        isNull,
      );
    });
  });
}
