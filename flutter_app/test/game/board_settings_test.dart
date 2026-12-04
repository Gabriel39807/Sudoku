import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_app/features/settings/application/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

const _tint = Color(0xFF7A5FFF);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final on in [true, false]) {
    testWidgets('region highlight ${on ? "tints" : "leaves alone"} the block', (tester) async {
      final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
      await tester.runAsync(() async {
        await container.read(settingsProvider.notifier).setHighlightRegion(on);
        notifier.selectCell(0, 0);
      });
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const MaterialApp(home: Scaffold(body: SudokuBoardWidget()))));
      await tester.pump(const Duration(milliseconds: 300));

      final tinted = tester.widgetList(find.byWidgetPredicate((w) {
        final color = switch (w) {
          Container(decoration: BoxDecoration d) => d.color,
          Container(color: final c) => c,
          AnimatedContainer(decoration: BoxDecoration d) => d.color,
          _ => null,
        };
        return color == _tint.withValues(alpha: 0.08);
      }));
      expect(tinted, on ? isNotEmpty : isEmpty);
      await tester.runAsync(() => finish(notifier));
    });
  }
}
