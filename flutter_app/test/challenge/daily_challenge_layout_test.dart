import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/presentation/daily_challenge_screen.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_area_layout.dart';
import 'package:flutter_app/features/game/presentation/widgets/keypad_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openDaily(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DailyChallengeScreen())),
    );
    for (var i = 0; i < 40 && find.byType(KeypadWidget).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  for (final (name, size) in [
    ('landscape tablet', Size(1138, 711)),
    ('portrait tablet', Size(711, 1138)),
    ('small phone', Size(360, 740)),
  ]) {
    testWidgets('daily board and keypad fit on a $name', (tester) async {
      await openDaily(tester, size);

      expect(find.byType(GameAreaLayout), findsOneWidget);
      expect(tester.takeException(), isNull);
      final keypad = tester.getRect(find.byType(KeypadWidget));
      expect(keypad.bottom, lessThanOrEqualTo(size.height));

      await close(tester);
    });
  }
}
