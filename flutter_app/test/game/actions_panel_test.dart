import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/actions_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the action buttons sit on a dark panel, readable over any landscape', (tester) async {
    final (container, notifier) = (await tester.runAsync(() => startGame(blanks: 2)))!;
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: ActionsWidget())),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    final panel = tester.widget<Container>(find.byKey(ActionsWidget.panelKey));
    final color = (panel.decoration! as BoxDecoration).color!;
    expect(color.a, greaterThanOrEqualTo(0.5));
    expect(color.computeLuminance(), lessThan(0.05));

    // On a tablet-sized screen the row grows beyond its phone size.
    expect(tester.getRect(find.byKey(ActionsWidget.panelKey)).height,
        greaterThan(tester.getSize(find.byKey(ActionsWidget.panelKey)).height));

    await tester.runAsync(() => finish(notifier));
  });
}
