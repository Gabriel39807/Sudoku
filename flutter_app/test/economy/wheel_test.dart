import 'dart:math';

import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_test/flutter_test.dart';

WheelReward byId(String id) => wheelSegments.firstWhere((s) => s.reward.id == id).reward;
double weightOf(String id) => wheelSegments.firstWhere((s) => s.reward.id == id).weight;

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

  group('Ruleta (tabla de la seccion 5.6)', () {
    // id -> [amount, weight]
    const spec = <String, List<int>>{
      'token_5': [5, 14],
      'token_10': [10, 12],
      'token_20': [20, 8],
      'token_40': [40, 3],
      'token_75': [75, 2],
      'gem_2': [2, 14],
      'gem_5': [5, 12],
      'gem_10': [10, 8],
      'gem_15': [15, 4],
      'hint_1': [1, 12],
      'hint_2': [2, 7],
      'hint_3': [3, 3],
      'advanced_notes_1': [1, 5],
      'advanced_notes_2': [2, 2],
      'x2_reward': [2, 3],
      'free_spin': [1, 4],
      'empty': [0, 8],
    };

    test('cada premio tiene la cantidad y el peso de la especificacion', () {
      expect(wheelSegments.map((s) => s.reward.id).toSet(), spec.keys.toSet());
      for (final e in spec.entries) {
        expect(byId(e.key).amount, e.value[0], reason: '${e.key} amount');
        expect(weightOf(e.key), e.value[1], reason: '${e.key} weight');
      }
    });

    test('el peso total es 121 y "Intentar de nuevo" ronda el 6,6 %', () {
      expect(totalWeight, 121);
      expect(weightOf('empty') / totalWeight, closeTo(0.066, 0.001));
    });

    test('los segmentos salen de EconomyConfig.wheelPrizes en el mismo orden', () {
      expect(
        wheelSegments.map((s) => [s.reward.id, s.reward.amount, s.weight.toInt()]),
        EconomyConfig.wheelPrizes.map((p) => [p.id, p.amount, p.weight]),
      );
    });

    test('precios de giro: 15 por 1, 50 por 4 y 110 por 10', () {
      expect(
        EconomyConfig.wheelTokenSpinPacks.map((p) => [p.tokenCost, p.spins]),
        [
          [15, 1],
          [50, 4],
          [110, 10],
        ],
      );
    });

    test('valor esperado exacto: ~5,1 fichas y ~1,9 gemas por giro', () {
      double ev(bool Function(WheelReward) test) => wheelSegments
              .where((s) => test(s.reward))
              .fold<double>(0, (a, s) => a + s.reward.amount * s.weight) /
          totalWeight;
      expect(ev((r) => r.kind == WheelPrizeKind.tokens), closeTo(5.12, 0.01));
      expect(ev((r) => r.kind == WheelPrizeKind.gems), closeTo(1.88, 0.01));
    });

    test('muestreo con semilla fija: la frecuencia y el valor esperado coinciden', () {
      final rng = Random(2024);
      const n = 200000;
      var tokens = 0.0;
      var gems = 0.0;
      var empty = 0;
      final hits = List<int>.filled(wheelSegments.length, 0);
      for (var i = 0; i < n; i++) {
        final idx = pickWeightedIndex(random: rng);
        hits[idx]++;
        final r = wheelSegments[idx].reward;
        if (r.kind == WheelPrizeKind.tokens) tokens += r.amount;
        if (r.kind == WheelPrizeKind.gems) gems += r.amount;
        if (r.isEmpty) empty++;
      }
      expect(tokens / n, closeTo(5.12, 0.12));
      expect(gems / n, closeTo(1.88, 0.06));
      expect(empty / n, closeTo(0.066, 0.004));
      for (var i = 0; i < wheelSegments.length; i++) {
        expect(hits[i] / n, closeTo(wheelSegments[i].weight / totalWeight, 0.005), reason: wheelSegments[i].reward.id);
      }
    });

    test('el mismo seed da la misma secuencia', () {
      final r1 = Random(7);
      final r2 = Random(7);
      final a = List.generate(50, (_) => pickWeightedIndex(random: r1));
      final b = List.generate(50, (_) => pickWeightedIndex(random: r2));
      expect(a, b);
      expect(a.toSet().length, greaterThan(5));
    });

    test('cada premio declara el tipo que dice su id', () {
      expect(byId('token_5').kind, WheelPrizeKind.tokens);
      expect(byId('gem_2').kind, WheelPrizeKind.gems);
      expect(byId('hint_3').kind, WheelPrizeKind.hints);
      expect(byId('advanced_notes_2').kind, WheelPrizeKind.advancedNotes);
      expect(byId('x2_reward').kind, WheelPrizeKind.doubleNext);
      expect(byId('free_spin').kind, WheelPrizeKind.freeSpin);
      expect(byId('empty').kind, WheelPrizeKind.tryAgain);
      expect(byId('hint_1').consumable, ConsumableType.hint);
      expect(byId('advanced_notes_1').consumable, ConsumableType.advancedNote);
      expect(byId('token_5').consumable, isNull);
    });

    test('rarezas: el mayor premio de fichas es jackpot y "Intentar de nuevo" es comun', () {
      expect(byId('token_75').rarity, RewardRarity.jackpot);
      expect(byId('token_40').rarity, RewardRarity.rare);
      expect(byId('gem_15').rarity, RewardRarity.rare);
      expect(byId('hint_3').rarity, RewardRarity.rare);
      expect(byId('x2_reward').rarity, RewardRarity.rare);
      expect(byId('empty').rarity, RewardRarity.common);
      // A bigger amount of the same kind never has a lower tier.
      for (final ids in [
        ['token_5', 'token_10', 'token_20', 'token_40', 'token_75'],
        ['gem_2', 'gem_5', 'gem_10', 'gem_15'],
        ['hint_1', 'hint_2', 'hint_3'],
        ['advanced_notes_1', 'advanced_notes_2'],
      ]) {
        final tiers = ids.map((id) => byId(id).rarity.index).toList();
        expect([...tiers]..sort(), tiers, reason: ids.first);
      }
    });

    test('las etiquetas visibles estan en espanol y la cantidad se ve en el gajo', () {
      expect(byId('token_5').label, 'Tokens');
      expect(byId('gem_2').label, 'Gemas');
      expect(byId('hint_1').label, 'Pista');
      expect(byId('hint_2').label, 'Pistas');
      expect(byId('advanced_notes_1').label, 'Nota avanzada');
      expect(byId('advanced_notes_2').label, 'Notas avanzadas');
      expect(byId('x2_reward').label, 'Premio x2');
      expect(byId('free_spin').label, 'Giro gratis');
      expect(byId('empty').label, 'Intentar de nuevo');
      expect(byId('token_40').displayText, endsWith('40'));
      expect(byId('x2_reward').displayText, endsWith('x2'));
      expect(byId('hint_3').displayText, endsWith('3'));
      for (final s in wheelSegments) {
        expect(s.reward.displayText.trim(), isNotEmpty, reason: s.reward.id);
        expect(s.reward.icon, isNotEmpty, reason: s.reward.id);
      }
    });

    test('segmentos vecinos nunca comparten color', () {
      final n = wheelSegments.length;
      for (var i = 0; i < n; i++) {
        expect(wheelSegments[i].color, isNot(wheelSegments[(i + 1) % n].color), reason: wheelSegments[i].reward.id);
      }
    });
  });

  group('Ruleta (efecto de x2)', () {
    test('x2 duplica la cantidad de los premios con cantidad, tope aparte', () {
      expect(byId('token_10').amountWith(2), 20);
      expect(byId('gem_5').amountWith(2), 10);
      expect(byId('hint_2').amountWith(2), 4);
      expect(byId('advanced_notes_1').amountWith(2), 2);
      expect(byId('free_spin').amountWith(2), 2);
    });

    test('x2 no cambia a x2, "Intentar de nuevo" ni el multiplicador 1', () {
      expect(byId('x2_reward').canBeDoubled, isFalse);
      expect(byId('empty').canBeDoubled, isFalse);
      expect(byId('x2_reward').amountWith(2), byId('x2_reward').amount);
      expect(byId('token_10').amountWith(1), 10);
    });
  });
}
