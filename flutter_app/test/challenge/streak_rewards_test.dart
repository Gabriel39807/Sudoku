import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/domain/streak_tier.dart';
import 'package:flutter_app/features/challenge/presentation/streak_rewards.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpRewards(WidgetTester tester, int streak) async {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: StreakRewards(currentStreak: streak, currentTier: StreakTier.forStreak(streak)),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('lists exactly the six milestones of the spec', (tester) async {
    await pumpRewards(tester, 0);
    for (final days in [3, 7, 14, 30, 60, 100]) {
      expect(find.text('$days días'), findsOneWidget, reason: 'day $days');
    }
    // 3 days
    expect(find.text('15 fichas'), findsOneWidget);
    // 7 days
    expect(find.text('30 fichas'), findsOneWidget);
    expect(find.text('1 protector de racha'), findsOneWidget);
    expect(find.text('+5 % de gemas por partida'), findsOneWidget);
    // 14 days
    expect(find.text('50 fichas'), findsOneWidget);
    expect(find.text('25 gemas'), findsOneWidget);
    expect(find.text('+10 % de XP por partida'), findsOneWidget);
    // 30 days
    expect(find.text('100 fichas'), findsOneWidget);
    expect(find.text('60 gemas'), findsOneWidget);
    expect(find.text('1 giro de ruleta'), findsOneWidget);
    expect(find.text('+10 % de gemas por partida'), findsOneWidget);
    // 60 days
    expect(find.text('200 fichas'), findsOneWidget);
    expect(find.text('120 gemas'), findsOneWidget);
    expect(find.text('Cofre con cosmético Raro o mejor'), findsOneWidget);
    // 100 days
    expect(find.text('300 fichas'), findsOneWidget);
    expect(find.text('200 gemas'), findsOneWidget);
    expect(find.text('Marco Legendario'), findsOneWidget);
  });

  testWidgets('no longer promises rewards that are not paid', (tester) async {
    await pumpRewards(tester, 0);
    for (final old in ['Racha activa', 'Racha élite', 'Leyenda', 'Giro extra', 'Desbloquea bonus de GEMS']) {
      expect(find.text(old), findsNothing, reason: old);
    }
  });

  testWidgets('says "Racha diaria" and not just "Racha"', (tester) async {
    await pumpRewards(tester, 0);
    expect(find.text('RECOMPENSAS DE LA RACHA DIARIA'), findsOneWidget);
  });

  testWidgets('marks the reached milestones as claimed and the next one as next', (tester) async {
    await pumpRewards(tester, 8);
    expect(find.text('RECLAMADO'), findsNWidgets(2)); // 3 and 7
    expect(find.text('PRÓXIMO'), findsOneWidget); // 14
    expect(find.text('Faltan 6 días'), findsOneWidget);
  });

  testWidgets('with no streak nothing is claimed and the first milestone is next', (tester) async {
    await pumpRewards(tester, 0);
    expect(find.text('RECLAMADO'), findsNothing);
    expect(find.text('PRÓXIMO'), findsOneWidget);
    expect(find.text('Faltan 3 días'), findsOneWidget);
  });

  testWidgets('with the full run everything is claimed and there is no next', (tester) async {
    await pumpRewards(tester, 100);
    expect(find.text('RECLAMADO'), findsNWidgets(6));
    expect(find.text('PRÓXIMO'), findsNothing);
  });

  testWidgets('singular "día" when only one day is left', (tester) async {
    await pumpRewards(tester, 2);
    expect(find.text('Falta 1 día'), findsOneWidget);
  });
}
