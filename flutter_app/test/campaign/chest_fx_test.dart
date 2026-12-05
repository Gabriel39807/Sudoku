import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/chest_reward_lines.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/chest_show.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/kawaii_chest.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _wait(WidgetTester tester, [int steps = 25]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('hits charge energy, the burst rains coins and prizes shine', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChestShow(
          type: ChestType.boss,
          lines: const [ChestLine(Icons.diamond, '+3 gemas', Colors.blue)],
          buttonLabel: 'RECOGER',
          onDone: () {},
        ),
      ),
    ));
    await _wait(tester, 8);
    expect(find.byKey(const Key('fx-charge')), findsOneWidget);
    expect(find.byKey(const Key('fx-coins')), findsNothing);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(KawaiiChest));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      if (i < 2) {
        expect(find.byKey(const Key('fx-shockwave')), findsOneWidget);
        await _wait(tester, 4);
      }
    }
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('fx-coins')), findsOneWidget);
    expect(find.byKey(const Key('fx-charge')), findsNothing);

    await _wait(tester);
    expect(find.byKey(const Key('fx-rays')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
