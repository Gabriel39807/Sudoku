import 'package:flutter/material.dart';
import 'package:flutter_app/features/learning/data/lesson_catalog.dart';
import 'package:flutter_app/features/learning/presentation/lesson_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> open(WidgetTester tester, String id, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/lesson',
      initialExtra: id,
      routes: [
        GoRoute(path: '/lesson', builder: (context, state) =>const LessonScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String label) async {
    final button = find.widgetWithText(CandyButton, label);
    expect(button, findsOneWidget, reason: label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('explanation sits on a solid sheet with a big title', (tester) async {
    await open(tester, 'naked_single', const Size(800, 1200));
    final name = LessonTechniqueRegistry.byId('naked_single')!.name;

    expect(find.byType(CandySheet), findsOneWidget);
    final titles = tester.widgetList<Text>(find.text(name));
    expect(
      titles.any((t) =>
          t.style?.fontFamily == CandyFonts.display && t.style!.fontSize! >= 28),
      isTrue,
    );
  });

  testWidgets('every phase uses candy buttons and fits a narrow phone', (tester) async {
    await open(tester, 'naked_single', const Size(320, 640));
    await press(tester, 'VER DEMOSTRACIÓN');
    final steps = LessonTechniqueRegistry.byId('naked_single')!.demonstration;
    for (var i = 1; i < steps.length; i++) {
      await press(tester, 'SIGUIENTE');
    }
    await press(tester, 'IR A LA PRÁCTICA');

    expect(find.byType(CandySheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the kraken hint does not claim every marked row has two places', () {
    final hint = LessonTechniqueRegistry.byId('kraken_fish')!
        .demonstration
        .first
        .description;

    expect(hint, contains('aleta'));
  });
}
