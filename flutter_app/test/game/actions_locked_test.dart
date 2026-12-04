import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/actions_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> pumpActions(WidgetTester tester, int level) async {
    final (container, _) = (await tester.runAsync(() => startCampaignLevel(level)))!;
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: ActionsWidget())),
    ));
    await tester.pump();
    return container;
  }

  testWidgets('a no help boss locks notes, advanced notes and hints with a clear label', (tester) async {
    await pumpActions(tester, 300);
    expect(find.text('SIN NOTAS'), findsNWidgets(2));
    expect(find.text('SIN PISTAS'), findsOneWidget);
    expect(find.text('LÁPIZ'), findsNothing);
    expect(find.text('NOTAS+'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
  });

  testWidgets('tapping a locked button explains why', (tester) async {
    await pumpActions(tester, 300);
    await tester.tap(find.text('SIN NOTAS').first);
    await tester.pump();
    expect(find.textContaining('SIN AYUDA'), findsOneWidget);
  });

  testWidgets('a normal level keeps its note buttons', (tester) async {
    await pumpActions(tester, 30);
    expect(find.text('LÁPIZ'), findsOneWidget);
    expect(find.text('NOTAS+'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('a perfect boss keeps the notes', (tester) async {
    await pumpActions(tester, 250);
    expect(find.text('LÁPIZ'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });
}
