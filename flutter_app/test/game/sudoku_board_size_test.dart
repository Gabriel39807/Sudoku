import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Screen and slot sizes in dp: tablet portrait, tablet landscape, phone.
  const cases = [
    (screen: Size(711, 1137), slot: Size(700, 590)),
    (screen: Size(1137, 711), slot: Size(700, 340)),
    (screen: Size(393, 852), slot: Size(361, 440)),
  ];

  for (final c in cases) {
    testWidgets('the board stays inside its ${c.slot} slot', (tester) async {
      final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
      tester.view.physicalSize = c.screen;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.fromSize(size: c.slot, child: const SudokuBoardWidget()),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));

      final canvas = tester.getSize(find.byKey(SudokuBoardWidget.canvasKey));
      expect(canvas.width, lessThanOrEqualTo(c.slot.width));
      expect(canvas.height, lessThanOrEqualTo(c.slot.height));
      expect(canvas.width, canvas.height);

      await tester.runAsync(() => finish(notifier));
    });
  }

  // Image frames (gold, crystal...) keep their art proportions on a tablet.
  test('a tablet keeps an image frame proportions when the slot is small', () {
    final fit = SudokuBoardWidget.fitBoard(
        shortestSide: 711, slot: const Size(700, 590), drawnFrame: false);

    const base = 711 * 0.95;
    const ideal = base * (1 - 2 * 80 / 1024);
    expect(fit.grid / fit.canvas, moreOrLessEquals(ideal / (base + 64), epsilon: 0.001));
  });
}
