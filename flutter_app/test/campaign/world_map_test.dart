import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_screen.dart';
import 'package:flutter_app/features/campaign/presentation/chest_modal.dart';
import 'package:flutter_app/features/campaign/presentation/world_completion_screen.dart';
import 'package:flutter_app/features/campaign/presentation/world_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved progress with levels 1..[done] completed.
Map<String, Object> saved(int done) => {
      'campaign_progress': jsonEncode(CampaignProgress(
        currentLevel: done + 1,
        results: {for (var l = 1; l <= done; l++) l: const CampaignLevelResult(completed: true, stars: 2)},
      ).toJson()),
    };

Future<void> show(WidgetTester tester, Widget screen, {int done = 0, Size size = const Size(400, 800)}) async {
  SharedPreferences.setMockInitialValues(saved(done));
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
  await settle(tester);
}

/// The screens loop animations, so they never "settle".
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 55; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Jumps to the end of a chest opening.
Future<void> skipShow(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Saltar'));
  await tester.tap(find.text('Saltar'));
  await settle(tester);
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  test('a chest is ready once its level was completed', () {
    final chest = chestById('s1_mini')!;
    expect(chestReady(chest, const CampaignProgress()), isFalse);
    expect(
      chestReady(chest, CampaignProgress(results: {chest.level: const CampaignLevelResult(completed: true)})),
      isTrue,
    );
  });

  test('only the last level of a world finishes it', () {
    expect(worldFinishedBy(50), CampaignStage.miniSudoku);
    expect(worldFinishedBy(125), CampaignStage.intermediate);
    expect(worldFinishedBy(49), isNull);
    expect(worldFinishedBy(51), isNull);
  });

  for (final size in [const Size(360, 740), const Size(1280, 800)]) {
    testWidgets('the map lists worlds instead of every level at ${size.width.toInt()} px', (tester) async {
      await show(tester, const CampaignScreen(), size: size);
      expect(find.byKey(const Key('world-1')), findsOneWidget);
      expect(find.text('Bosque Inicial'), findsOneWidget);
      expect(find.byKey(const Key('level-1')), findsNothing);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('a world shows its levels and chests', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku));
    expect(find.byKey(const Key('level-1')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('chest-s1_mini')), 200);
    expect(find.byKey(const Key('chest-s1_mini')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('tapping a level shows its details and a play button', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku));
    await tester.tap(find.byKey(const Key('level-1')));
    await settle(tester);
    expect(find.text('NIVEL 1'), findsOneWidget);
    expect(find.text('JUGAR'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a ready chest opens once', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku), done: 10);
    await tester.scrollUntilVisible(find.byKey(const Key('chest-s1_mini')), 100);
    await tester.tap(find.byKey(const Key('chest-s1_mini')));
    await settle(tester);
    expect(find.byType(ChestOpenModal), findsOneWidget);
    await skipShow(tester);
    await tester.tap(find.text('RECOGER'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('chest-s1_mini')));
    await settle(tester);
    expect(find.byType(ChestOpenModal), findsNothing);
    await close(tester);
  });

  testWidgets('a finished world celebrates and pays its chest', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku), done: 50);
    expect(find.byType(WorldCompletionScreen), findsOneWidget);
    expect(find.text('MUNDO COMPLETADO'), findsOneWidget);
    await skipShow(tester);
    await tester.tap(find.text('CONTINUAR'));
    await settle(tester);
    expect(find.byType(WorldCompletionScreen), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('adventure_chests'), contains('s1_complete'));
    await close(tester);
  });
}
