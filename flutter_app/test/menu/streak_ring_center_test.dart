import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/presentation/streak_button.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the ring is centered on the streak button', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(child: StreakButton(streak: 3, completedToday: true, onTap: () {})),
      ),
    ));
    final ring = find.descendant(
        of: find.byType(StreakGlowRing), matching: find.byType(CustomPaint));
    expect(tester.getCenter(ring), tester.getCenter(find.byType(StreakButton)));
    await tester.pumpWidget(const SizedBox());
  });
}
