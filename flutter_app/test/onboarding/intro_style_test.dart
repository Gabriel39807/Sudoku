import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/campaign/presentation/tutorial_screen.dart';
import 'package:flutter_app/features/onboarding/presentation/intro_screen.dart';
import 'package:flutter_app/features/onboarding/presentation/tutorial_overlay.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  void landscape(WidgetTester tester) {
    tester.view.physicalSize = const Size(1219, 762);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the intro speaks the candy style and can be hurried with a tap', (tester) async {
    SharedPreferences.setMockInitialValues({});
    landscape(tester);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: IntroScreen())));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CandyBackdrop), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.tapAt(const Offset(40, 40));
      await tester.pump(const Duration(milliseconds: 700));
    }
    expect(find.widgetWithText(CandyButton, 'COMENZAR'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the rules tutorial fits a landscape tablet', (tester) async {
    landscape(tester);
    var done = false;
    await tester.pumpWidget(MaterialApp(
        home: TutorialScreen(level: 1, variant: SudokuVariant.mini4, onComplete: () => done = true)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CandyBackdrop), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('tutorial_board'))).height, lessThan(420));
    for (final label in ['SIGUIENTE', 'SIGUIENTE', '¡A JUGAR!']) {
      await tester.tap(find.widgetWithText(CandyButton, label));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(done, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the in-game lesson uses a candy panel', (tester) async {
    landscape(tester);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: TutorialOverlay(level: 1))));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CandyPanel), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
