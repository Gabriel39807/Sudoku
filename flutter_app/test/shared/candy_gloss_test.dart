import 'package:flutter/material.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _glossIn(Type host) => find.descendant(
      of: find.byType(host),
      matching: find.byWidgetPredicate((w) => w is CustomPaint && w.foregroundPainter is CandyGlossPainter),
    );

void main() {
  testWidgets('buttons, panels and banners shine like candy', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          CandyButton(label: 'OK', onPressed: () {}),
          const CandyPanel(child: Text('panel')),
          const CandyBanner('TITLE'),
        ]),
      ),
    ));
    expect(_glossIn(CandyButton), findsOneWidget);
    expect(_glossIn(CandyPanel), findsOneWidget);
    expect(_glossIn(CandyBanner), findsOneWidget);
  });

  testWidgets('the shine never swallows a tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Center(child: CandyButton(label: 'OK', onPressed: () => taps++))),
    ));
    await tester.tapAt(tester.getTopLeft(find.byType(CandyButton)) + const Offset(16, 10));
    expect(taps, 1);
  });
}
