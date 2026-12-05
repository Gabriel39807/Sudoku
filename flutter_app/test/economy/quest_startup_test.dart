import 'package:flutter_app/features/economy/application/quest_granter.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/cosmetics/application/avatar_inventory_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('starting the app hands over what the saved level had already earned', () async {
    SharedPreferences.setMockInitialValues({'progression_level': 100, 'progression_xp': 0, 'progression_total_xp': 0});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(questStartupProvider.future);
    final prize = LookUnlocks.ids(LookKind.avatar)
        .firstWhere((id) => LookUnlocks.of(LookKind.avatar, id).level != null);
    expect(container.read(avatarInventoryProvider).ownsAvatar(prize), isTrue);
  });
}
