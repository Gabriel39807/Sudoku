import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpBoard(WidgetTester tester, ProviderContainer container, {required bool fog}) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: Scaffold(body: SudokuBoardWidget(fog: fog))),
    ));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('without fog every digit is drawn', (tester) async {
    final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
    await tester.runAsync(() async {
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
    });
    await pumpBoard(tester, container, fog: false);
    // 81 cells - 1 empty = 80 digits.
    final digits = find.byWidgetPredicate(
        (w) => w is Text && w.data != null && RegExp(r'^[1-9]$').hasMatch(w.data!));
    expect(digits, findsNWidgets(80));
    await tester.runAsync(() => finish(notifier));
  });

  testWidgets('with fog the digits the player filled outside the selection are hidden', (tester) async {
    final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
    await tester.runAsync(() async {
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      // Select a cell far from (0, 0): other row, column and block.
      notifier.selectCell(8, 8);
    });
    await pumpBoard(tester, container, fog: true);
    final digits = find.byWidgetPredicate(
        (w) => w is Text && w.data != null && RegExp(r'^[1-9]$').hasMatch(w.data!));
    // The digit in (0, 0) is hidden: one less than without fog.
    expect(digits, findsNWidgets(79));
    await tester.runAsync(() => finish(notifier));
  });

  testWidgets('with fog the digit shows again when the selection shares its row', (tester) async {
    final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
    await tester.runAsync(() async {
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      notifier.selectCell(0, 8); // same row as (0, 0)
    });
    await pumpBoard(tester, container, fog: true);
    final digits = find.byWidgetPredicate(
        (w) => w is Text && w.data != null && RegExp(r'^[1-9]$').hasMatch(w.data!));
    expect(digits, findsNWidgets(80));
    await tester.runAsync(() => finish(notifier));
  });
}
