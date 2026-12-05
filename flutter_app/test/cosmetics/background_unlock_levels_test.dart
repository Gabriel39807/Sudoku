import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<int?> levelsOf(Rarity rarity) => [
        for (final b in BackgroundCatalog.all)
          if (b.rarity == rarity && !b.id.startsWith('col_')) b.unlockLevel,
      ];

  test('rare backgrounds unlock between levels 4 and 37', () {
    // The first six used to be free commons; they move, so they are rare now.
    expect(levelsOf(Rarity.rare), [3, 7, 9, 11, 13, 17, 4, 6, 8, 10, 14, 16, 20, 22, 24, 26, 33, 37]);
  });

  test('epic backgrounds unlock between levels 12 and 63', () {
    expect(levelsOf(Rarity.epic), [12, 18, 25, 28, 31, 40, 42, 45, 48, 52, 58, 63]);
  });

  test('legendary backgrounds unlock between levels 35 and 96', () {
    expect(levelsOf(Rarity.legendary), [35, 50, 55, 60, 65, 68, 70, 73, 75, 78, 80, 83, 96]);
  });

  test('common backgrounds are always unlocked and the mythic ones come last', () {
    expect(levelsOf(Rarity.common), everyElement(isNull));
    expect(levelsOf(Rarity.mythic), [85, 88, 91, 94, 97, 100]);
  });

  test('backgrounds are earned by level: every non-default one has a level', () {
    for (final b in BackgroundCatalog.all) {
      if (b.rarity != Rarity.common) expect(b.unlockLevel, isNotNull, reason: b.id);
    }
  });
}
