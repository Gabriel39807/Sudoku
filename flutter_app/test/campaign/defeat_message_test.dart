import 'package:flutter_app/features/campaign/domain/defeat_message.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DefeatMessage.forLevel', () {
    test('a perfect boss says one mistake was enough', () {
      final m = DefeatMessage.forLevel(250, DefeatReason.mistakes);
      expect(m.title, 'EL JEFE TE DERROTÓ');
      expect(m.subtitle, contains('Un solo error'));
    });

    test('a time attack boss says the time ran out', () {
      final m = DefeatMessage.forLevel(275, DefeatReason.timeUp);
      expect(m.title, 'SE ACABÓ EL TIEMPO');
      expect(m.subtitle, contains('Nivel 275'));
    });

    test('a boss defeated by mistakes names the limit', () {
      final m = DefeatMessage.forLevel(325, DefeatReason.mistakes);
      expect(m.title, 'EL JEFE TE DERROTÓ');
      expect(m.subtitle, contains('errores'));
    });

    test('a normal level asks to try again', () {
      final m = DefeatMessage.forLevel(30, DefeatReason.mistakes);
      expect(m.title, 'INTÉNTALO DE NUEVO');
      expect(m.subtitle, contains('errores'));
    });

    test('with no known reason it falls back to the normal message', () {
      final m = DefeatMessage.forLevel(30, null);
      expect(m.title, 'INTÉNTALO DE NUEVO');
    });
  });
}
