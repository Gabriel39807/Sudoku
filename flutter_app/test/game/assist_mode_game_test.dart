import 'package:flutter_app/features/settings/application/settings_provider.dart';
import 'package:flutter_app/features/settings/domain/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('switching to extreme for the last number earns no extreme bonus', () async {
    final (container, notifier) = await startGame(blanks: 2);
    final done = notifier.gameOverEvent.first;
    notifier.selectCell(0, 0);
    notifier.inputNumber(gameTestSolution[0]);
    await container.read(settingsProvider.notifier).setAssistMode(AssistMode.extreme);
    notifier.selectCell(0, 1);
    notifier.inputNumber(gameTestSolution[1]);
    await done;
    expect(notifier.lastReward!.assistMode, AssistMode.classic);
    await finish(notifier);
  });

  test('a whole game in extreme earns it', () async {
    final (container, notifier) = await startGame(blanks: 1);
    await container.read(settingsProvider.notifier).setAssistMode(AssistMode.extreme);
    final done = notifier.gameOverEvent.first;
    notifier.selectCell(0, 0);
    notifier.inputNumber(gameTestSolution[0]);
    await done;
    expect(notifier.lastReward!.assistMode, AssistMode.extreme);
    await finish(notifier);
  });
}
