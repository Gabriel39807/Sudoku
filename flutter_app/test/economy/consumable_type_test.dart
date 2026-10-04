import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConsumableType', () {
    test('there are eight consumable types', () {
      expect(ConsumableType.values.length, 8);
    });

    test('caps come from the economy config', () {
      expect(ConsumableType.hint.cap, EconomyConfig.maxHints);
      expect(ConsumableType.advancedNote.cap, EconomyConfig.maxAdvancedNotes);
      expect(ConsumableType.streakShield.cap, EconomyConfig.maxStreakShields);
      expect(ConsumableType.errorCheck.cap, EconomyConfig.maxErrorChecks);
      expect(ConsumableType.eagleEye.cap, EconomyConfig.maxEagleEyes);
      expect(ConsumableType.errorShield.cap, EconomyConfig.maxErrorShields);
      expect(ConsumableType.timeFreeze.cap, EconomyConfig.maxTimeFreezes);
      expect(ConsumableType.revive.cap, EconomyConfig.maxRevives);
    });

    test('Spanish names', () {
      expect(ConsumableType.hint.label, 'Pista');
      expect(ConsumableType.hint.pluralLabel, 'Pistas');
      expect(ConsumableType.advancedNote.label, 'Nota avanzada');
      expect(ConsumableType.streakShield.label, 'Protector de racha');
      expect(ConsumableType.errorCheck.label, 'Revisar errores');
      expect(ConsumableType.eagleEye.label, 'Ojo de águila');
      expect(ConsumableType.errorShield.label, 'Escudo de error');
      expect(ConsumableType.timeFreeze.label, 'Congelar tiempo');
      expect(ConsumableType.revive.label, 'Revivir');
    });

    test('every type has a non-empty plural label', () {
      for (final t in ConsumableType.values) {
        expect(t.pluralLabel, isNotEmpty, reason: t.name);
      }
    });
  });
}
