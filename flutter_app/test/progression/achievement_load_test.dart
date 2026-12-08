import 'dart:convert';

import 'package:flutter_app/features/learning/application/learning_provider.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The game reads this provider for the first time when a game ends.
  test('checking before the save was read neither repeats nor loses achievements', () async {
    final unlocked = {'progress': 5, 'unlocked': true, 'unlockedAt': '2026-01-01T00:00:00.000'};
    SharedPreferences.setMockInitialValues({
      'progression_achievements': jsonEncode({'combo_5': unlocked, 'wins_1': unlocked}),
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final newly = await container.read(achievementsProvider.notifier).checkBatch({'combo_5': 7, 'combo_10': 11});
    expect(newly, ['combo_10']);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('progression_achievements')!) as Map<String, dynamic>;
    expect((saved['wins_1'] as Map)['unlocked'], isTrue);
    expect((saved['combo_5'] as Map)['unlocked'], isTrue);
  });

  test('viewing a lesson before the save was read keeps the others', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    final notifier = first.read(learningProvider.notifier);
    await notifier.markViewed('naked_single');
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    await second.read(learningProvider.notifier).markViewed('hidden_single');
    await Future<void>.delayed(Duration.zero);
    expect(second.read(learningProvider).keys, containsAll(['naked_single', 'hidden_single']));
  });
}
