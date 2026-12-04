import 'package:flutter/material.dart';
import 'package:flutter_app/features/difficulty/domain/difficulty_model.dart';
import 'package:flutter_app/features/difficulty/presentation/widgets/difficulty_card.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the menu actions are candy buttons', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_progress': '{"hasSeenIntro":true,"tutorialCompleted":true}',
    });
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: MenuScreen())));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    for (final label in ['JUGAR', 'DESAFÍO DIARIO', 'LUCKY WHEEL']) {
      expect(find.widgetWithText(CandyButton, label), findsOneWidget, reason: label);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a locked difficulty is veiled in purple, never in black', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 300,
          height: 420,
          child: DifficultyCard(
            model: const DifficultyModel(
              id: 'hard',
              name: 'Hard',
              description: '',
              state: DifficultyState.locked,
              unlockRequirement: 'Completa Intermedio',
            ),
            onTap: () {},
          ),
        ),
      ),
    ));

    final black = find.byWidgetPredicate((w) =>
        w is Container && w.color != null && w.color!.r == 0 && w.color!.g == 0 &&
        w.color!.b == 0 && w.color!.a > 0);
    expect(black, findsNothing);
  });
}
