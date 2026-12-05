import 'package:flutter_app/features/economy/application/quest_granter.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/collections.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a level already passed still hands over its backgrounds', () async {
    final due = BackgroundCatalog.all
        .firstWhere((b) => b.id.startsWith('col_') && LookUnlocks.of(LookKind.background, b.id).level != null);
    SharedPreferences.setMockInitialValues({'progression_level': 100});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(questGranterProvider).sync();
    expect(container.read(cosmeticInventoryProvider).isUnlocked(due.id), isTrue);
  });

  // What an active player earns in a day: three hard games, the first-win
  // bonus, missions and the wheel.
  const perDay = 3 * 11 + EconomyConfig.firstWinOfDayGemBonus + 18 + 2;

  test('collection pieces are within reach: weeks, not months', () {
    var dearest = 0;
    for (final collection in Collections.all) {
      var total = 0;
      for (final p in collection.pieces) {
        final gems = LookUnlocks.of(p.kind, p.id).gems ?? 0;
        total += gems;
        if (gems > dearest) dearest = gems;
      }
      expect(total / perDay, lessThan(90), reason: collection.name);
    }
    expect(dearest / perDay, lessThan(25));
  });
}
