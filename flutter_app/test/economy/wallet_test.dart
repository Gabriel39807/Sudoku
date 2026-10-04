import 'package:flutter_app/features/economy/domain/consumable_type.dart';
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

  group('Wallet consumables', () {
    test('new consumables start at zero', () {
      const w = Wallet();
      for (final t in ConsumableType.values) {
        expect(w.countOf(t), 0, reason: t.name);
      }
    });

    test('countOf and withConsumable address every type', () {
      var w = const Wallet();
      var n = 1;
      for (final t in ConsumableType.values) {
        w = w.withConsumable(t, n++);
      }
      n = 1;
      for (final t in ConsumableType.values) {
        expect(w.countOf(t), n++, reason: t.name);
      }
      expect(w.hintConsumables, 1);
      expect(w.advancedNoteConsumables, 2);
      expect(w.streakShields, 3);
      expect(w.errorCheckConsumables, 4);
      expect(w.eagleEyeConsumables, 5);
      expect(w.errorShieldConsumables, 6);
      expect(w.timeFreezeConsumables, 7);
      expect(w.reviveConsumables, 8);
    });

    test('withConsumable leaves currencies and other consumables alone', () {
      const w = Wallet(gems: 10, tokens: 20, hintConsumables: 3);
      final r = w.withConsumable(ConsumableType.revive, 2);
      expect(r.gems, 10);
      expect(r.tokens, 20);
      expect(r.hintConsumables, 3);
      expect(r.reviveConsumables, 2);
    });

    test('toJson/fromJson keeps the new consumables', () {
      const w = Wallet(
        errorCheckConsumables: 4,
        eagleEyeConsumables: 5,
        errorShieldConsumables: 2,
        timeFreezeConsumables: 1,
        reviveConsumables: 3,
      );
      final r = Wallet.fromJson(w.toJson());
      expect(r.errorCheckConsumables, 4);
      expect(r.eagleEyeConsumables, 5);
      expect(r.errorShieldConsumables, 2);
      expect(r.timeFreezeConsumables, 1);
      expect(r.reviveConsumables, 3);
    });

    test('a wallet saved before the new consumables existed still loads', () {
      // Exactly the keys the previous app version wrote.
      final r = Wallet.fromJson({
        'gems': 321,
        'tokens': 45,
        'hintConsumables': 7,
        'advancedNoteConsumables': 3,
        'streakShields': 2,
        'ownedPremiumCosmetics': ['geo_circle'],
      });
      expect(r.gems, 321);
      expect(r.tokens, 45);
      expect(r.hintConsumables, 7);
      expect(r.advancedNoteConsumables, 3);
      expect(r.streakShields, 2);
      expect(r.ownedPremiumCosmetics, ['geo_circle']);
      expect(r.errorCheckConsumables, 0);
      expect(r.eagleEyeConsumables, 0);
      expect(r.errorShieldConsumables, 0);
      expect(r.timeFreezeConsumables, 0);
      expect(r.reviveConsumables, 0);
    });

    test("a very old wallet with only 'souls' loads", () {
      final r = Wallet.fromJson({'souls': 12, 'tokens': 4});
      expect(r.gems, 12);
      expect(r.tokens, 4);
      expect(r.reviveConsumables, 0);
    });

    test('negative saved counts are treated as zero', () {
      final r = Wallet.fromJson({'hintConsumables': -3, 'reviveConsumables': -1});
      expect(r.hintConsumables, 0);
      expect(r.reviveConsumables, 0);
    });

    test('caps match the consumable types', () {
      expect(Wallet.maxHints, ConsumableType.hint.cap);
      expect(Wallet.maxAdvancedNotes, ConsumableType.advancedNote.cap);
      expect(Wallet.maxStreakShields, ConsumableType.streakShield.cap);
    });
  });
}
