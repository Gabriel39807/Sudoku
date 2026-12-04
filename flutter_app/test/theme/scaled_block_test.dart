import 'package:flutter/material.dart';
import 'package:flutter_app/shared/widgets/scaled_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const key = ValueKey('content');

  Future<Size> pump(WidgetTester tester, Size screen) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: ScaledBlock(width: 300, child: SizedBox(key: key, width: 280, height: 400)),
    ));
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byKey(key));
    return rect.size;
  }

  testWidgets('a tablet draws the block bigger, up to 1.6 times', (tester) async {
    expect(await pump(tester, const Size(800, 1200)), const Size(480, 640));
  });

  testWidgets('a phone keeps the design size', (tester) async {
    expect(await pump(tester, const Size(393, 800)), const Size(300, 400));
  });

  testWidgets('a short screen shrinks the block instead of overflowing', (tester) async {
    expect((await pump(tester, const Size(800, 300))).height, 300);
  });
}
