import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/domain/streak_tier.dart';
import 'package:flutter_app/features/challenge/presentation/streak_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpTimeline(WidgetTester tester, int streak) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: StreakTimeline(currentStreak: streak, currentTier: StreakTier.forStreak(streak)),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('shows the next milestone, the days left and what it pays', (tester) async {
    await pumpTimeline(tester, 5);
    expect(find.text('PRÓXIMO HITO'), findsOneWidget);
    expect(find.text('Faltan 2 días'), findsOneWidget);
    expect(find.text('30 fichas'), findsOneWidget);
    expect(find.text('1 protector de racha'), findsOneWidget);
    expect(find.text('+5 % de gemas por partida'), findsOneWidget);
  });

  testWidgets('the bar runs from the last milestone to the next', (tester) async {
    await pumpTimeline(tester, 5);
    expect(find.text('3 días'), findsOneWidget);
    expect(find.text('7 días'), findsOneWidget);
    final bar = tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox));
    expect(bar.widthFactor, 0.5);
  });

  testWidgets('with no streak it starts from zero toward day 3', (tester) async {
    await pumpTimeline(tester, 0);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('3 días'), findsOneWidget);
    expect(find.text('Faltan 3 días'), findsOneWidget);
    expect(find.text('15 fichas'), findsOneWidget);
  });

  testWidgets('after the last milestone there is nothing left to reach', (tester) async {
    await pumpTimeline(tester, 120);
    expect(find.text('PRÓXIMO HITO'), findsNothing);
    expect(find.text('Completaste todos los hitos de la racha diaria'), findsOneWidget);
  });
}
