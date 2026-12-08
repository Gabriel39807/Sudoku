import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/completion_burst.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_area_layout.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_cheer.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_controls.dart';
import 'package:flutter_app/features/game/presentation/widgets/keypad_widget.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

const _header = Key('header');

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Placing the 5 in the first cell completes the first column (the second cell
/// stays empty, so nothing else of the first row or block is complete).
Future<void> _completeColumn(WidgetTester tester) async {
  final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
  _screen(tester, const Size(500, 900));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            GameCheer(child: SizedBox(key: _header, height: 120, width: double.infinity)),
            Expanded(child: SudokuBoardWidget()),
          ],
        ),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.runAsync(() async {
    notifier.selectCell(0, 0);
    notifier.inputNumber(5);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  addTearDown(() => finish(notifier));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the cheer is shown over the scoreboard, never over the board', (tester) async {
    await _completeColumn(tester);
    final cheer = tester.getRect(find.byKey(const Key('game-cheer')));
    expect(find.text('¡Columna completada!'), findsOneWidget);
    // Gomi celebrates with it, inside the card.
    expect(find.descendant(of: find.byKey(const Key('game-cheer')), matching: find.byType(CandyKitty)), findsOneWidget);
    expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.happy);
    expect(cheer.bottom, lessThanOrEqualTo(tester.getRect(find.byKey(_header)).bottom + 0.5));
    expect(cheer.overlaps(tester.getRect(find.byKey(SudokuBoardWidget.canvasKey))), isFalse);
    // It takes the place of the scoreboard instead of sitting on top of it.
    expect(cheer.size, tester.getSize(find.byKey(_header)));
    final scoreboard = find.ancestor(of: find.byKey(_header), matching: find.byType(Opacity)).first;
    expect(tester.widget<Opacity>(scoreboard).opacity, 0);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('game-cheer')), findsNothing);
    expect(tester.widget<Opacity>(scoreboard).opacity, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('completing a column lights it up with fireworks', (tester) async {
    await _completeColumn(tester);
    expect(find.byType(CompletionBurst), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(CompletionBurst), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in [const Size(360, 640), const Size(400, 800), const Size(740, 360), const Size(1280, 800)]) {
    testWidgets('the autocomplete button covers nothing at $size', (tester) async {
      _screen(tester, size);
      const actions = Key('actions');
      const auto = Key('auto');
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GameAreaLayout(
              header: SizedBox(height: 90),
              board: SizedBox.expand(),
              controls: GameControls(
                actions: SizedBox(key: actions, height: 76, width: double.infinity),
                extra: SizedBox(key: auto, height: 46, width: 220),
                keypad: KeypadWidget(),
              ),
            ),
          ),
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.byKey(auto));
      expect(button.overlaps(tester.getRect(find.byKey(actions))), isFalse);
      for (var n = 1; n <= 9; n++) {
        final key = tester.getRect(find.text('$n'));
        expect(button.overlaps(key), isFalse, reason: 'key $n');
        expect(key.bottom, lessThanOrEqualTo(size.height), reason: 'key $n');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
