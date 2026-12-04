import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/chest_modal.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/chest_art.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/chest_aura.dart';
import 'package:flutter_app/features/campaign/presentation/world_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'world_map_test.dart' show close, show;

CampaignProgress _done(int levels) => CampaignProgress(
      results: {for (var l = 1; l <= levels; l++) l: const CampaignLevelResult(completed: true)},
    );

void main() {
  test('the next chest is the first one not yet reached', () {
    expect(nextChest(CampaignStage.miniSudoku, _done(7))!.id, 's1_mini');
    expect(nextChest(CampaignStage.miniSudoku, _done(10))!.level, greaterThan(10));
    expect(nextChest(CampaignStage.miniSudoku, _done(50)), isNull);
  });

  test('counts the levels left to reach a chest', () {
    expect(levelsToChest(CampaignStage.miniSudoku, chestById('s1_mini')!, _done(7)), 3);
    expect(levelsToChest(CampaignStage.miniSudoku, chestById('s1_mini')!, _done(12)), 0);
  });

  test('illustrated art is used only when its file exists', () {
    const files = {'assets/chests/mini.png', 'assets/chests/boss.png', 'assets/chests/boss_open.png'};
    expect(chestArtPath(ChestType.mini, opened: false, available: files), 'assets/chests/mini.png');
    expect(chestArtPath(ChestType.mini, opened: true, available: files), 'assets/chests/mini.png');
    expect(chestArtPath(ChestType.boss, opened: true, available: files), 'assets/chests/boss_open.png');
    expect(chestArtPath(ChestType.world, opened: false, available: files), isNull);
  });

  testWidgets('the world announces how close the next chest is', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku), done: 7);
    expect(find.byKey(const Key('next-chest-banner')), findsOneWidget);
    expect(find.text('¡Faltan 3 niveles!'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('chest-s1_mini')), 100);
    expect(find.text('¡FALTAN 3!'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a ready chest shines and the banner says to open it', (tester) async {
    await show(tester, const WorldScreen(stage: CampaignStage.miniSudoku), done: 10);
    expect(find.text('¡Abrí tu cofre!'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('chest-s1_mini')), 100);
    expect(
      find.descendant(of: find.byKey(const Key('chest-s1_mini')), matching: find.byType(ChestAura)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('the chest opening has an aura behind it', (tester) async {
    const chest = WorldChest(id: 'x', level: 10, type: ChestType.boss);
    await tester.pumpWidget(const MaterialApp(
      home: ChestOpenModal(
        chest: chest,
        result: ChestResult(chest: chest, reward: ChestReward(gems: 3), hintsAdded: 0, advancedNotesAdded: 0),
      ),
    ));
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(ChestAura), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
