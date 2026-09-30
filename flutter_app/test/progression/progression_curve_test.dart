import 'package:flutter_app/features/progression/domain/player_level.dart';
import 'package:flutter_app/features/progression/domain/progression_curve.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgressionCurve', () {
    test('valores de referencia', () {
      expect(ProgressionCurve.xpForLevel(1), 100);
      expect(ProgressionCurve.xpForLevel(10), 830);
      expect(ProgressionCurve.xpForLevel(11), 950);
      expect(ProgressionCurve.xpForLevel(25), 2630);
      expect(ProgressionCurve.xpForLevel(26), 2810);
      expect(ProgressionCurve.xpForLevel(50), 7130);
      expect(ProgressionCurve.xpForLevel(100), 19630);
    });

    test('el XP necesario crece siempre', () {
      for (var l = 1; l < 150; l++) {
        expect(ProgressionCurve.xpForLevel(l + 1), greaterThan(ProgressionCurve.xpForLevel(l)), reason: 'nivel $l');
      }
    });

    test('XP acumulado hasta el nivel 100 es 810.810', () {
      expect(ProgressionCurve.cumulativeXp(1), 0);
      expect(ProgressionCurve.cumulativeXp(10), 3260);
      expect(ProgressionCurve.cumulativeXp(25), 28310);
      expect(ProgressionCurve.cumulativeXp(50), 148060);
      expect(ProgressionCurve.cumulativeXp(100), 810810);
    });

    test('los tramos y titulos cambian en los niveles esperados', () {
      expect(ProgressionCurve.tier(10), ProgressionTier.onboarding);
      expect(ProgressionCurve.tier(11), ProgressionTier.midgame);
      expect(ProgressionCurve.tier(26), ProgressionTier.longGame);
      expect(ProgressionCurve.tier(50), ProgressionTier.endgame);
      expect(ProgressionCurve.titleForLevel(1), 'Beginner');
      expect(ProgressionCurve.titleForLevel(96), 'Eternal Solver');
    });
  });

  group('PlayerLevel.addXp', () {
    test('sumar menos XP del necesario no sube de nivel', () {
      final p = PlayerLevel.addXp(const PlayerLevel(), 99);
      expect(p.level, 1);
      expect(p.currentXp, 99);
      expect(p.totalXp, 99);
    });

    test('sube exactamente al alcanzar el umbral y conserva el sobrante', () {
      final p = PlayerLevel.addXp(const PlayerLevel(), 130);
      expect(p.level, 2);
      expect(p.currentXp, 30);
      expect(p.totalXp, 130);
    });

    test('puede subir varios niveles de una vez', () {
      final p = PlayerLevel.addXp(const PlayerLevel(), ProgressionCurve.cumulativeXp(10));
      expect(p.level, 10);
      expect(p.currentXp, 0);
    });

    test('el XP total coincide con el acumulado de la curva', () {
      final p = PlayerLevel.addXp(const PlayerLevel(), 28310 + 5);
      expect(p.level, 25);
      expect(p.currentXp, 5);
    });
  });
}
