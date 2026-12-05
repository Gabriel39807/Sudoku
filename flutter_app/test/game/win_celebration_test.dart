import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/win_celebration.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<bool>> _start(WidgetTester tester, {Size size = const Size(360, 740)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final done = <bool>[];
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () => celebrateWin(context).then((_) => done.add(true)),
        child: const Text('ganar'),
      ),
    ),
  ));
  await tester.tap(find.text('ganar'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
  return done;
}

Future<void> _wait(WidgetTester tester, int tenths) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final size in [const Size(360, 740), const Size(740, 360), const Size(1280, 800)]) {
    testWidgets('congratulates over the whole screen and then moves on at $size', (tester) async {
      final done = await _start(tester, size: size);
      expect(tester.getSize(find.byType(WinCelebration)), size);
      expect(find.bySemanticsLabel('¡FELICIDADES!'), findsOneWidget);
      expect(done, isEmpty);
      expect(tester.takeException(), isNull);
      await _wait(tester, 35);
      expect(find.byType(WinCelebration), findsNothing);
      expect(done, [true]);
    });
  }

  testWidgets('a tap skips it, once', (tester) async {
    final done = await _start(tester);
    await tester.tap(find.byType(WinCelebration));
    await tester.tap(find.byType(WinCelebration), warnIfMissed: false);
    await _wait(tester, 10);
    expect(find.byType(WinCelebration), findsNothing);
    expect(find.text('ganar'), findsOneWidget);
    expect(done, [true]);
  });
}
