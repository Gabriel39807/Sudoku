import 'package:flutter/material.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('CandyButton', () {
    testWidgets('runs its action when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(CandyButton(label: 'JUGAR', onPressed: () => taps++)));

      await tester.tap(find.text('JUGAR'));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('without an action it ignores taps and turns grey', (tester) async {
      await tester.pumpWidget(_host(const CandyButton(label: 'JUGAR', onPressed: null)));

      await tester.tap(find.text('JUGAR'));
      await tester.pumpAndSettle();

      final button = tester.widget<CandyButton>(find.byType(CandyButton));
      expect(button.effectiveColor, CandyColors.disabled);
    });

    testWidgets('sinks while pressed', (tester) async {
      await tester.pumpWidget(_host(CandyButton(label: 'JUGAR', onPressed: () {})));
      final up = tester.getTopLeft(find.text('JUGAR'));

      final gesture = await tester.press(find.text('JUGAR'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('JUGAR')).dy, greaterThan(up.dy));

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  testWidgets('CandyPanel and CandyBanner show their content', (tester) async {
    await tester.pumpWidget(_host(const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CandyBanner('PREMIOS'),
        CandyPanel(accent: CandyColors.pink, child: Text('contenido')),
      ],
    )));

    expect(find.text('PREMIOS'), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);
  });
}
