import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<int?> levelsOf(Rarity rarity) => [
        for (final b in BackgroundCatalog.all)
          if (b.rarity == rarity) b.unlockLevel,
      ];

  test('rare backgrounds unlock at levels 4 and 8', () {
    expect(levelsOf(Rarity.rare), [4, 8]);
  });

  test('epic backgrounds unlock at levels 12, 18 and 25', () {
    expect(levelsOf(Rarity.epic), [12, 18, 25]);
  });

  test('legendary backgrounds unlock at levels 35, 50, 65 and 80', () {
    expect(levelsOf(Rarity.legendary), [35, 50, 65, 80]);
  });

  test('common backgrounds are always unlocked and there is no mythic one yet', () {
    expect(levelsOf(Rarity.common), [null, null]);
    expect(levelsOf(Rarity.mythic), isEmpty);
  });

  test('backgrounds are earned by level: every non-default one has a level', () {
    for (final b in BackgroundCatalog.all) {
      if (b.rarity != Rarity.common) expect(b.unlockLevel, isNotNull, reason: b.id);
    }
  });
}
