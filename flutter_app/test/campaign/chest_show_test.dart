import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/chest_modal.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/kawaii_chest.dart';
import 'package:flutter_app/features/campaign/presentation/world_background.dart';
import 'package:flutter_app/features/campaign/presentation/world_completion_screen.dart';
import 'package:flutter_app/features/campaign/presentation/world_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _result = ChestResult(
  chest: WorldChest(id: 'x', level: 10, type: ChestType.mini),
  reward: ChestReward(tokens: 2, gems: 3, hints: 1),
  hintsAdded: 1,
  advancedNotesAdded: 0,
);

Future<void> _pump(WidgetTester tester, Widget child, {Size size = const Size(400, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> _tapChest(WidgetTester tester) async {
  await tester.tap(find.byType(KawaiiChest));
  await tester.pump(const Duration(milliseconds: 350));
}

/// The animations of the screen loop, so they are advanced by hand.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

KawaiiChest _chest(WidgetTester tester) => tester.widget<KawaiiChest>(find.byType(KawaiiChest));

void main() {
  testWidgets('the player breaks the chest open with three taps', (tester) async {
    await _pump(tester, ChestOpenModal(chest: _result.chest, result: _result));
    await tester.pump(const Duration(seconds: 5));
    expect(_chest(tester).open, 0, reason: 'it waits for the player');
    expect(find.text('¡Tocá 3 veces!'), findsOneWidget);
    await _tapChest(tester);
    expect(find.text('¡Tocá 2 veces más!'), findsOneWidget);
    await _tapChest(tester);
    expect(find.text('¡Una más!'), findsOneWidget);
    await _tapChest(tester);
    await _wait(tester);
    expect(_chest(tester).open, 1);
    expect(find.text('RECOGER'), findsNothing);
    await _close(tester);
  });

  testWidgets('the prizes come out one at a time and then all together', (tester) async {
    await _pump(tester, ChestOpenModal(chest: _result.chest, result: _result));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 3; i++) {
      await _tapChest(tester);
    }
    await _wait(tester);
    for (final prize in ['+2 fichas', '+3 gemas', '+1 pistas']) {
      expect(find.byKey(const Key('reward-card')), findsOneWidget);
      expect(find.text(prize), findsOneWidget);
      await _tapChest(tester);
      await _wait(tester);
    }
    expect(find.byKey(const Key('reward-card')), findsNothing);
    expect(find.text('+3 gemas'), findsOneWidget);
    expect(find.text('RECOGER'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('skipping goes straight to everything won', (tester) async {
    await _pump(tester, ChestOpenModal(chest: _result.chest, result: _result));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Saltar'));
    await _wait(tester);
    expect(_chest(tester).open, 1);
    expect(find.text('+2 fichas'), findsOneWidget);
    expect(find.text('RECOGER'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the world celebration uses the same chest', (tester) async {
    await _pump(
      tester,
      WorldCompletionScreen(biome: BiomeConfig.forStageNum(1), stageNum: 1, result: _result),
    );
    expect(find.byType(KawaiiChest), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Saltar'));
    await _wait(tester);
    expect(find.text('CONTINUAR'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the chest show fits a landscape phone', (tester) async {
    await _pump(tester, ChestOpenModal(chest: _result.chest, result: _result), size: const Size(740, 360));
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Saltar'));
    await tester.tap(find.text('Saltar'));
    await _wait(tester);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('each world has its own moving scenery', (tester) async {
    for (final stage in [1, 2, 3, 4]) {
      await _pump(tester, WorldScenery(stageNum: stage));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isTrue);
      expect(tester.takeException(), isNull);
    }
    await _close(tester);
  });

  testWidgets('a world is drawn over its scenery', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: WorldScreen(stage: CampaignStage.intermediate)),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<WorldScenery>(find.byType(WorldScenery)).stageNum, 2);
    await _close(tester);
  });
}
