import 'package:flutter/material.dart';
import 'package:flutter_app/features/progression/presentation/reward_chips.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpChips(WidgetTester tester, RewardChips chips, {double width = 320}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Center(child: SizedBox(width: width, child: chips))),
  ));
}

void main() {
  testWidgets('shows XP, gems and tokens', (tester) async {
    await pumpChips(tester, const RewardChips(xp: 25, gems: 3, tokens: 8));
    expect(find.text('+25 XP'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('+8'), findsOneWidget);
    expect(find.byIcon(Icons.diamond), findsOneWidget);
    expect(find.byIcon(Icons.water_drop), findsOneWidget);
  });

  testWidgets('hides what pays nothing', (tester) async {
    await pumpChips(tester, const RewardChips(tokens: 5));
    expect(find.textContaining('XP'), findsNothing);
    expect(find.byIcon(Icons.diamond), findsNothing);
    expect(find.text('+5'), findsOneWidget);
  });

  testWidgets('wraps instead of overflowing in a very narrow space', (tester) async {
    await pumpChips(tester, const RewardChips(xp: 120, gems: 25, tokens: 20), width: 90);
    expect(tester.takeException(), isNull);
  });
}
