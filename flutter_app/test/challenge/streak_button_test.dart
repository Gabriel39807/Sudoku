import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/presentation/streak_button.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpButton(WidgetTester tester, {required int streak, required bool completedToday}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(child: StreakButton(streak: streak, completedToday: completedToday, onTap: () {})),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('a streak that today has not extended yet shows a reminder dot', (tester) async {
    await pumpButton(tester, streak: 5, completedToday: false);
    expect(find.byKey(const ValueKey('streak-pending-dot')), findsOneWidget);
    expect(find.byTooltip('Racha diaria: 5 días. Gana hoy para mantenerla'), findsOneWidget);
  });

  testWidgets('once today is won there is no reminder', (tester) async {
    await pumpButton(tester, streak: 5, completedToday: true);
    expect(find.byKey(const ValueKey('streak-pending-dot')), findsNothing);
    expect(find.byTooltip('Racha diaria: 5 días. Hoy ya sumaste'), findsOneWidget);
  });

  testWidgets('with no streak there is nothing to remind', (tester) async {
    await pumpButton(tester, streak: 0, completedToday: false);
    expect(find.byKey(const ValueKey('streak-pending-dot')), findsNothing);
    expect(find.byTooltip('Racha diaria: gana hoy para empezar'), findsOneWidget);
  });

  testWidgets('one day uses the singular', (tester) async {
    await pumpButton(tester, streak: 1, completedToday: true);
    expect(find.byTooltip('Racha diaria: 1 día. Hoy ya sumaste'), findsOneWidget);
  });

  testWidgets('the ring around the flame has no square outline', (tester) async {
    await pumpButton(tester, streak: 30, completedToday: true);
    final ring = find.descendant(
        of: find.byType(StreakGlowRing), matching: find.byType(CustomPaint));
    expect(ring, paints..circle());
    expect(ring, isNot(paints..rrect()));
  });
}
