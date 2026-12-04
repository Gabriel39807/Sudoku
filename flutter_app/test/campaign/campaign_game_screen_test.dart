import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_game_screen.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> pumpLevel(WidgetTester tester, int level) async {
    SharedPreferences.setMockInitialValues({'progression_level': 8});
    final container = ProviderContainer(
      overrides: [audioServiceProvider.overrideWith(SilentAudio.new)],
    );
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: CampaignGameScreen(
          level: level,
          variant: CampaignStage.fromLevel(level).variant,
        ),
      ),
    ));
    // The board loads from the assets: let the real async work finish.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 600));
    return container;
  }

  testWidgets('a boss level shows its intro before the clock runs', (tester) async {
    final container = await pumpLevel(tester, 275);
    expect(find.text('COMENZAR'), findsOneWidget);
    expect(find.text('EL MAESTRO DEL TIEMPO'), findsNothing); // title is not upper-cased
    expect(find.text('El Maestro del Tiempo'), findsOneWidget);
    // The clock waits: nothing has been played yet.
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(gameProvider).elapsedSeconds, 0);

    await tester.tap(find.text('COMENZAR'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('COMENZAR'), findsNothing);
    expect(find.textContaining('JEFE · CONTRARRELOJ'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    await tester.runAsync(() => finishCampaignGame(container.read(gameProvider.notifier)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a normal level has no intro and shows the mistake limit', (tester) async {
    final container = await pumpLevel(tester, 30);
    expect(find.text('COMENZAR'), findsNothing);
    expect(find.text('✕ 0/3'), findsOneWidget);
    await tester.runAsync(() => finishCampaignGame(container.read(gameProvider.notifier)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('losing a perfect boss shows the boss defeat and a retry button', (tester) async {
    final container = await pumpLevel(tester, 250);
    await tester.tap(find.text('COMENZAR'));
    await tester.pump(const Duration(milliseconds: 300));

    final notifier = container.read(gameProvider.notifier);
    final session = container.read(gameProvider).session!;
    final idx = emptyCells(container).first;
    notifier.selectCell(idx ~/ 9, idx % 9);
    notifier.inputNumber(session.solution[idx] % 9 + 1);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(seconds: 3));

    // The defeat first offers a revive.
    await tester.tap(find.text('NO, GRACIAS'));
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('EL JEFE TE DERROTÓ'), findsOneWidget);
    expect(find.text('REINTENTAR'), findsOneWidget);
    await tester.runAsync(() => finishCampaignGame(notifier));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
