import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/level_complete/stars_row.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every result has its own words and lights its stars one by one', (tester) async {
    const words = {0: '¡CASI!', 1: '¡SUPERADO!', 2: '¡MUY BIEN!', 3: '¡INCREÍBLE!'};
    for (final MapEntry(key: stars, value: word) in words.entries) {
      await tester.pumpWidget(MaterialApp(home: Center(child: StarsRow(key: ValueKey(stars), stars: stars, isPlatinum: false))));
      await tester.pump(const Duration(milliseconds: 2500));
      expect(find.text(word), findsOneWidget);
      final lit = tester.widgetList<CandyStar>(find.byType(CandyStar)).where((s) => s.lit).length;
      expect(lit, stars);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
