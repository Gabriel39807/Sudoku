import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/progression/domain/xp_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds the input of a game finished just under the target time (no speed
/// bonus beyond the +10 %) and without combos, like the spec table assumes.
XpInput game(
  String difficulty, {
  int errors = 0,
  int hints = 0,
  bool auto = false,
  int? elapsed,
  int combo = 0,
}) {
  return XpInput(
    difficulty: difficulty,
    errors: errors,
    hints: hints,
    autoCompleted: auto,
    elapsedSeconds: elapsed ?? EconomyConfig.xpTargetSeconds[difficulty]! - 1,
    maxCombo: combo,
  );
}

void main() {
  group('XpCalculator.fromStats (spec 5.2 table)', () {
    // difficulty: [clean, 1 error, 3 errors + 2 hints]
    const expected = <String, List<int>>{
      'easy': [56, 38, 30],
      'intermediate': [91, 62, 49],
      'hard': [140, 95, 75],
      'expert': [210, 142, 113],
      'evil': [308, 209, 165],
      'mythic': [462, 314, 248],
    };

    for (final e in expected.entries) {
      final d = e.key;
      test('$d clean game', () {
        expect(XpCalculator.fromStats(game(d)).total, e.value[0]);
      });
      test('$d with 1 error', () {
        expect(XpCalculator.fromStats(game(d, errors: 1)).total, e.value[1]);
      });
      test('$d with 3 errors and 2 hints', () {
        expect(
          XpCalculator.fromStats(game(d, errors: 3, hints: 2)).total,
          e.value[2],
        );
      });
    }
  });

  group('XpCalculator.fromStats (rules)', () {
    test('bases per difficulty', () {
      expect(EconomyConfig.xpBaseByDifficulty, {
        'easy': 40,
        'intermediate': 65,
        'hard': 100,
        'expert': 150,
        'evil': 220,
        'mythic': 330,
      });
    });

    test('there is no per-difficulty XP ceiling any more', () {
      // A clean, fast, big-combo mythic game goes past the old 350 cap.
      final r = XpCalculator.fromStats(game('mythic', elapsed: 100, combo: 30));
      expect(r.total, greaterThan(350));
    });

    test('finishing under 80 % of the target pays +20 % instead of +10 %', () {
      final target = EconomyConfig.xpTargetSeconds['hard']!;
      final fast = XpCalculator.fromStats(game('hard', elapsed: target * 4 ~/ 5 - 1));
      final slowish = XpCalculator.fromStats(game('hard', elapsed: target - 1));
      expect(fast.total, 150); // 100 * (1 + .30 + .20)
      expect(slowish.total, 140); // 100 * (1 + .30 + .10)
    });

    test('over the target time there is no speed bonus', () {
      final target = EconomyConfig.xpTargetSeconds['hard']!;
      expect(XpCalculator.fromStats(game('hard', elapsed: target)).total, 130);
    });

    test('combo of 10 pays +5 % and combo of 20 pays +10 %', () {
      expect(XpCalculator.fromStats(game('hard', combo: 9)).total, 140);
      expect(XpCalculator.fromStats(game('hard', combo: 10)).total, 145);
      expect(XpCalculator.fromStats(game('hard', combo: 19)).total, 145);
      expect(XpCalculator.fromStats(game('hard', combo: 20)).total, 150);
    });

    test('each hint costs 10 % up to 30 %', () {
      // 1 hint: no clean bonus, +10 speed, -10 hint => 1.0
      expect(XpCalculator.fromStats(game('hard', hints: 1)).total, 100);
      expect(XpCalculator.fromStats(game('hard', hints: 3)).total, 80);
      expect(XpCalculator.fromStats(game('hard', hints: 9)).total, 80);
    });

    test('autocomplete costs 35 % and removes the clean bonus', () {
      expect(XpCalculator.fromStats(game('hard', auto: true)).total, 75);
    });

    test('the multiplier never goes under 0.25', () {
      final r = XpCalculator.fromStats(
        game('hard', errors: 5, hints: 9, auto: true, elapsed: 100000),
      );
      expect(r.multiplier, 0.25);
      expect(r.total, 25);
    });

    test('unknown difficulty ids (daily) are paid like easy', () {
      final daily = XpCalculator.fromStats(
        const XpInput(
          difficulty: 'daily',
          errors: 0,
          hints: 0,
          autoCompleted: false,
          elapsedSeconds: 100,
          maxCombo: 0,
        ),
      );
      expect(daily.base, EconomyConfig.xpBaseByDifficulty['easy']);
    });

    test('a clean game always pays more than a bad one of the same difficulty', () {
      for (final d in EconomyConfig.xpBaseByDifficulty.keys) {
        final clean = XpCalculator.fromStats(game(d)).total;
        final bad = XpCalculator.fromStats(game(d, errors: 1, hints: 2)).total;
        expect(bad, lessThan(clean), reason: d);
      }
    });

    test('the breakdown lists the modifiers that applied', () {
      final r = XpCalculator.fromStats(game('easy', errors: 1, hints: 2, combo: 10));
      expect(
        r.modifiers.map((m) => m.kind),
        containsAll([
          XpModifierKind.underTarget,
          XpModifierKind.combo,
          XpModifierKind.hints,
          XpModifierKind.errors,
        ]),
      );
      expect(r.modifiers.map((m) => m.kind), isNot(contains(XpModifierKind.clean)));
    });
  });
}
