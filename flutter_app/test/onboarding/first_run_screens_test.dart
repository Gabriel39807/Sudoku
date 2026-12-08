import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/campaign/presentation/codex_unlock_screen.dart';
import 'package:flutter_app/features/campaign/presentation/tutorial_screen.dart';
import 'package:flutter_app/features/onboarding/presentation/gradual_unlock_screen.dart';
import 'package:flutter_app/features/onboarding/presentation/tutorial_overlay.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  void phone(WidgetTester tester, [Size size = const Size(400, 850)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  for (final variant in SudokuVariant.values) {
    testWidgets('the rules tutorial of ${variant.name} shows a legal sudoku', (tester) async {
      phone(tester);
      await tester.pumpWidget(MaterialApp(
          home: TutorialScreen(level: 1, variant: variant, onComplete: () {})));
      await tester.pump(const Duration(seconds: 1));

      final n = variant.boardSize;
      final w = variant.config.subgridWidth, h = variant.config.subgridHeight;
      final cells = tester
          .widgetList<Text>(find.descendant(
              of: find.byKey(const ValueKey('tutorial_board')), matching: find.byType(Text)))
          .map((t) => int.parse(t.data!))
          .toList();
      final digits = {for (var d = 1; d <= n; d++) d};
      expect(cells, hasLength(n * n));
      for (var i = 0; i < n; i++) {
        expect({for (var c = 0; c < n; c++) cells[i * n + c]}, digits, reason: 'row $i');
        expect({for (var r = 0; r < n; r++) cells[r * n + i]}, digits, reason: 'column $i');
      }
      for (var br = 0; br < n; br += h) {
        for (var bc = 0; bc < n; bc += w) {
          expect({
            for (var r = br; r < br + h; r++)
              for (var c = bc; c < bc + w; c++) cells[r * n + c]
          }, digits, reason: 'block at $br,$bc');
        }
      }
      await close(tester);
    });
  }

  testWidgets('the in-game lesson dims the board without hiding it', (tester) async {
    phone(tester);
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      home: RepaintBoundary(
        key: key,
        child: const ColoredBox(color: Colors.white, child: TutorialOverlay(level: 1)),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    final red = await tester.runAsync(() async {
      final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      // A little above the middle, where the board sits and the card does not.
      return data!.getUint8((300 * image.width + image.width ~/ 2) * 4);
    });
    expect(red, greaterThan(80));
    await close(tester);
  });

  testWidgets('a discovered technique is celebrated in candy style', (tester) async {
    phone(tester, const Size(360, 640));
    await tester.pumpWidget(MaterialApp(
        home: CodexUnlockScreen(entry: CodexEntry.registry.first, totalSeen: 1)));
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(CandyPanel), findsOneWidget);
    expect(find.widgetWithText(CandyButton, currentL10n.menuContinuar), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('the end of the tutorial hands out its rewards in candy style', (tester) async {
    SharedPreferences.setMockInitialValues({});
    phone(tester, const Size(360, 640));
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: GradualUnlockScreen())));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CandyBackdrop), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 700));
    }
    expect(find.widgetWithText(CandyButton, currentL10n.onboardingIrAlInicio), findsOneWidget);
    expect(find.text(currentL10n.onboardingT100Gemas), findsOneWidget);
    expect(find.text(currentL10n.onboardingT25Fichas), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
