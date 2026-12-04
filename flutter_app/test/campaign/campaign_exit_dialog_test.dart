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

  testWidgets('leaving a level offers to save, abandon or keep playing', (tester) async {
    final container = await pumpLevel(tester, 30);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('GUARDAR Y SALIR'), findsOneWidget);
    expect(find.text('ABANDONAR'), findsOneWidget);
    await tester.tap(find.text('SEGUIR JUGANDO'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(gameProvider).session, isNotNull);

    await tester.runAsync(() => finishCampaignGame(container.read(gameProvider.notifier)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
