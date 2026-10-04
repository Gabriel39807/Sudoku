import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rarity', () {
    test('has the five tiers in ascending order', () {
      expect(Rarity.values.map((r) => r.name),
          ['common', 'rare', 'epic', 'legendary', 'mythic']);
    });

    test('Spanish labels', () {
      expect(Rarity.common.label, 'COMÚN');
      expect(Rarity.rare.label, 'RARO');
      expect(Rarity.epic.label, 'ÉPICO');
      expect(Rarity.legendary.label, 'LEGENDARIO');
      expect(Rarity.mythic.label, 'MÍTICO');
    });

    test('short labels', () {
      expect(Rarity.values.map((r) => r.labelShort), ['C', 'R', 'E', 'L', 'M']);
    });

    test('asset directory keeps the historical folder names', () {
      expect(Rarity.common.assetDirectory, 'common');
      expect(Rarity.rare.assetDirectory, 'rare');
      expect(Rarity.epic.assetDirectory, 'epic');
      expect(Rarity.legendary.assetDirectory, 'legendary');
      // Mythic assets live in the folder called "premium".
      expect(Rarity.mythic.assetDirectory, 'premium');
    });

    group('fromName', () {
      test('parses English ids', () {
        for (final r in Rarity.values) {
          expect(Rarity.fromName(r.name), r);
        }
      });

      test('is case-insensitive and accepts Spanish names', () {
        expect(Rarity.fromName('RARE'), Rarity.rare);
        expect(Rarity.fromName('raro'), Rarity.rare);
        expect(Rarity.fromName('épico'), Rarity.epic);
        expect(Rarity.fromName('epico'), Rarity.epic);
        expect(Rarity.fromName('legendario'), Rarity.legendary);
        expect(Rarity.fromName('mítico'), Rarity.mythic);
        expect(Rarity.fromName('mitico'), Rarity.mythic);
      });

      test('falls back to common for unknown names', () {
        expect(Rarity.fromName('uncommon'), Rarity.common);
        expect(Rarity.fromName(''), Rarity.common);
      });
    });
  });
}
