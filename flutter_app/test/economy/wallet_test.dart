import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Wallet (funcionamiento actual)', () {
    test('empieza en cero', () {
      const w = Wallet();
      expect(w.gems, 0);
      expect(w.tokens, 0);
      expect(w.hintConsumables, 0);
      expect(w.advancedNoteConsumables, 0);
      expect(w.streakShields, 0);
      expect(w.ownedPremiumCosmetics, isEmpty);
    });

    test('toJson/fromJson conserva todos los campos', () {
      const w = Wallet(
        gems: 120,
        tokens: 45,
        hintConsumables: 7,
        advancedNoteConsumables: 3,
        streakShields: 2,
        ownedPremiumCosmetics: ['geo_circle', 'frame_neon'],
      );
      final r = Wallet.fromJson(w.toJson());
      expect(r.gems, 120);
      expect(r.tokens, 45);
      expect(r.hintConsumables, 7);
      expect(r.advancedNoteConsumables, 3);
      expect(r.streakShields, 2);
      expect(r.ownedPremiumCosmetics, ['geo_circle', 'frame_neon']);
    });

    test("migra la clave antigua 'souls' a gemas", () {
      final r = Wallet.fromJson({'souls': 88});
      expect(r.gems, 88);
    });

    test('un JSON vacio da una cartera vacia', () {
      final r = Wallet.fromJson({});
      expect(r.gems, 0);
      expect(r.tokens, 0);
    });

    test('copyWith solo cambia lo indicado', () {
      const w = Wallet(gems: 10, tokens: 5);
      final c = w.copyWith(gems: 99);
      expect(c.gems, 99);
      expect(c.tokens, 5);
    });
  });

  group('Wallet (objetivo de diseno)', () {
    test('tope de pistas >= 30', () {
      expect(Wallet.maxHints, greaterThanOrEqualTo(30));
    });

    test('tope de notas avanzadas >= 15', () {
      expect(Wallet.maxAdvancedNotes, greaterThanOrEqualTo(15));
    });
  });
}
