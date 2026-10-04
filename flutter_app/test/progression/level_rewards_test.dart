import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelRewardRegistry (spec 5.5 table)', () {
    test('milestones are the ones of the spec plus the 65 and 90 fillers', () {
      // The spec table (5, 10, 15, 20, 25, 30, 40, 50, 60, 75, 100) leaves
      // 61-70 and 81-90 empty, against its own "a milestone at least every 10
      // levels" rule, so 65 (legendary background level) and 90 were added.
      expect(
        LevelRewardRegistry.all.map((r) => r.level),
        [5, 10, 15, 20, 25, 30, 40, 50, 60, 65, 75, 90, 100],
      );
    });

    test('los IDs son unicos', () {
      final ids = LevelRewardRegistry.all.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('cosmetics by level', () {
      MilestoneCosmetic only(int level) => LevelRewardRegistry.unlockedAt(level).single.cosmetics.single;
      expect((only(5).kind, only(5).rarity), (MilestoneCosmeticKind.avatar, Rarity.common));
      expect((only(10).kind, only(10).rarity), (MilestoneCosmeticKind.avatar, Rarity.rare));
      expect((only(15).kind, only(15).rarity), (MilestoneCosmeticKind.frame, Rarity.rare));
      expect((only(20).kind, only(20).rarity), (MilestoneCosmeticKind.avatar, Rarity.epic));
      expect((only(25).kind, only(25).rarity), (MilestoneCosmeticKind.background, Rarity.epic));
      expect((only(30).kind, only(30).rarity), (MilestoneCosmeticKind.frame, Rarity.epic));
      expect((only(40).kind, only(40).rarity), (MilestoneCosmeticKind.background, Rarity.legendary));
      expect((only(50).kind, only(50).rarity), (MilestoneCosmeticKind.avatar, Rarity.legendary));
      expect((only(60).kind, only(60).rarity), (MilestoneCosmeticKind.frame, Rarity.legendary));
      expect((only(65).kind, only(65).rarity), (MilestoneCosmeticKind.background, Rarity.legendary));
      expect((only(75).kind, only(75).rarity), (MilestoneCosmeticKind.background, Rarity.legendary));
    });

    test('level 100 grants a mythic avatar and a mythic background', () {
      final r = LevelRewardRegistry.unlockedAt(100).single;
      expect(
        r.cosmetics.map((c) => (c.kind, c.rarity)),
        [
          (MilestoneCosmeticKind.avatar, Rarity.mythic),
          (MilestoneCosmeticKind.background, Rarity.mythic),
        ],
      );
    });

    test('items and roulette spins by level', () {
      List<(ConsumableType, int)> items(int level) =>
          LevelRewardRegistry.unlockedAt(level).single.items.map((i) => (i.type, i.amount)).toList();
      int spins(int level) => LevelRewardRegistry.unlockedAt(level).single.rouletteSpins;

      expect(items(5), [(ConsumableType.hint, 5)]);
      expect(items(10), [(ConsumableType.streakShield, 1)]);
      expect(items(15), [(ConsumableType.advancedNote, 5)]);
      expect(items(20), [(ConsumableType.hint, 10)]);
      expect(items(25), [(ConsumableType.errorShield, 2)]);
      expect(spins(30), 3);
      expect(items(40), [(ConsumableType.hint, 15)]);
      expect(items(50), [(ConsumableType.revive, 2)]);
      expect(items(60), [(ConsumableType.errorShield, 3)]);
      expect(spins(75), 5);
      expect(items(90), [(ConsumableType.errorShield, 3)]);
      expect(items(100), [(ConsumableType.revive, 5)]);
    });

    test('unlockedAt devuelve solo el hito de ese nivel', () {
      expect(LevelRewardRegistry.unlockedAt(5).map((r) => r.id), ['reward_lvl5']);
      expect(LevelRewardRegistry.unlockedAt(4), isEmpty);
    });

    test('checkNewUnlocks devuelve lo pendiente hasta ese nivel', () {
      final r = LevelRewardRegistry.checkNewUnlocks(20, {'reward_lvl5'});
      final ids = r.map((e) => e.id).toSet();
      expect(ids, {'reward_lvl10', 'reward_lvl15', 'reward_lvl20'});
    });

    test('la lista publica no se puede modificar', () {
      expect(() => LevelRewardRegistry.all.add(LevelRewardRegistry.all.first), throwsUnsupportedError);
    });
  });

  group('LevelRewardRegistry (objetivo de diseno)', () {
    test('hay un hito al menos cada 10 niveles hasta el 100', () {
      final levels = LevelRewardRegistry.all.map((r) => r.level).toSet();
      for (var start = 1; start <= 91; start += 10) {
        expect(levels.any((l) => l >= start && l < start + 10), isTrue, reason: 'sin hito entre $start y ${start + 9}');
      }
    });

    test('hay recompensa en el nivel 100', () {
      expect(LevelRewardRegistry.unlockedAt(100), isNotEmpty);
    });
  });
}
