import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the combo figure is the running combo, not the best one', () {
    const state = GameState(correctStreak: 2, maxCombo: 5);
    expect(state.sessionStats.currentCombo, 2);
  });

  test('a restored game already knows which digits are complete', () async {
    // Only the first cell (a 5) is empty: the other digits are all placed.
    final (_, notifier) = await startGame(blanks: 1);
    final digits = notifier.state.completedDigits;
    expect(digits[3], 9);
    expect(digits[5], 8);
    await finish(notifier);
  });
}
