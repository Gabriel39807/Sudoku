import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelRewardRegistry (funcionamiento actual)', () {
    test('los IDs son unicos', () {
      final ids = LevelRewardRegistry.all.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('unlockedAt devuelve solo las recompensas de ese nivel', () {
      expect(LevelRewardRegistry.unlockedAt(5).map((r) => r.id), ['reward_lvl5_frame']);
      expect(LevelRewardRegistry.unlockedAt(4), isEmpty);
    });

    test('checkNewUnlocks devuelve lo pendiente hasta ese nivel', () {
      final r = LevelRewardRegistry.checkNewUnlocks(10, {'reward_lvl3_bg'});
      final ids = r.map((e) => e.id).toSet();
      expect(ids, containsAll(['reward_lvl5_frame', 'reward_lvl8_wheel', 'reward_lvl10_palette']));
      expect(ids, isNot(contains('reward_lvl3_bg')));
      expect(ids, isNot(contains('reward_lvl15_bg')));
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
