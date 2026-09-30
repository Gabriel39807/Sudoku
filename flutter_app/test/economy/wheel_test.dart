import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Ruleta (funcionamiento actual)', () {
    test('todos los pesos son positivos y suman totalWeight', () {
      for (final s in wheelSegments) {
        expect(s.weight, greaterThan(0), reason: s.reward.id);
      }
      final sum = wheelSegments.fold<double>(0, (a, s) => a + s.weight);
      expect(totalWeight, sum);
    });

    test('los IDs de premio son unicos', () {
      final ids = wheelSegments.map((s) => s.reward.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('los premios de moneda tienen cantidad positiva', () {
      for (final s in wheelSegments.where((s) => s.reward.isCurrency)) {
        expect(s.reward.amount, greaterThan(0), reason: s.reward.id);
        expect(s.reward.currencyType, isNotNull);
      }
    });

    test('exactamente un segmento vacio', () {
      expect(wheelSegments.where((s) => s.reward.isEmpty).length, 1);
    });
  });

  group('Ruleta (objetivo de diseno)', () {
    test("'Intentar de nuevo' sale como maximo el 10 % de las veces", () {
      final empty = wheelSegments.where((s) => s.reward.isEmpty).fold<double>(0, (a, s) => a + s.weight);
      expect(empty / totalWeight, lessThanOrEqualTo(0.10));
    });

    test('el premio maximo de fichas es al menos 5 giros de 15 fichas', () {
      final max = wheelSegments
          .where((s) => s.reward.id.startsWith('token'))
          .map((s) => s.reward.amount)
          .reduce((a, b) => a > b ? a : b);
      expect(max, greaterThanOrEqualTo(75));
    });

    test('el valor esperado de fichas por giro es al menos 5', () {
      final ev = wheelSegments
              .where((s) => s.reward.id.startsWith('token'))
              .fold<double>(0, (a, s) => a + s.reward.amount * s.weight) /
          totalWeight;
      expect(ev, greaterThanOrEqualTo(5));
    });
  });
}
