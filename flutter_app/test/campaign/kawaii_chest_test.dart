import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/kawaii_chest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(bool still) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Center(child: KawaiiChest(color: Colors.blue)),
        ),
      );

  testWidgets('the chest is alive: it keeps animating on its own', (tester) async {
    await tester.pumpWidget(host(false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with animations off it stands still', (tester) async {
    await tester.pumpWidget(host(true));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
