import 'package:flutter/material.dart';
import 'package:flutter_app/features/learning/domain/lesson_category.dart';
import 'package:flutter_app/features/learning/presentation/academy_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpAcademy(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AcademyScreen())),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the title is big and uses the display font', (tester) async {
    await pumpAcademy(tester, const Size(800, 1200));

    final title = tester.widget<Text>(find.text('ACADEMIA'));
    expect(title.style?.fontFamily, CandyFonts.display);
    expect(title.style!.fontSize, greaterThanOrEqualTo(40));
    expect(find.text('SUDOKU'), findsOneWidget);
  });

  testWidgets('each level has its own icon and color', (tester) async {
    await pumpAcademy(tester, const Size(800, 12000));

    expect(LessonCategory.values.map((c) => c.color).toSet().length, 5);
    for (final icon in [
      Icons.stars,
      Icons.auto_awesome,
      Icons.psychology,
      Icons.bolt,
      Icons.military_tech,
    ]) {
      expect(find.byIcon(icon), findsWidgets, reason: '$icon');
    }
  });

  testWidgets('fits a narrow phone without overflow', (tester) async {
    await pumpAcademy(tester, const Size(320, 640));

    expect(tester.takeException(), isNull);
  });
}
