import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/chest_modal.dart';
import 'package:flutter_app/features/campaign/presentation/world_completion_screen.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/progression/domain/level_up_grant.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

ChestResult result({
  ChestType type = ChestType.boss,
  int hints = 2,
  int hintsAdded = 2,
  GrantedCosmetic? cosmetic,
  GrantedCosmetic? duplicateOf,
  int refund = 0,
  bool pity = false,
}) {
  final chest = WorldChest(id: 'x', level: 275, type: type);
  return ChestResult(
    chest: chest,
    reward: ChestReward(
      tokens: 2,
      gems: 30,
      hints: hints,
      advancedNotes: 1,
      spins: 2,
      isJackpot: type == ChestType.completion,
    ),
    hintsAdded: hintsAdded,
    advancedNotesAdded: 1,
    cosmetic: cosmetic,
    duplicateOf: duplicateOf,
    refundGems: refund,
    pityGuaranteed: pity,
  );
}

const epicAvatar = GrantedCosmetic(
  kind: MilestoneCosmeticKind.avatar,
  id: 'a',
  name: 'Fénix',
  rarity: Rarity.epic,
);

Future<void> show(WidgetTester tester, Widget child, {double width = 400, double height = 900}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 3));
  // Jump to the end of the opening, where everything won is listed.
  await tester.ensureVisible(find.text('Saltar'));
  await tester.tap(find.text('Saltar'));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('ChestOpenModal', () {
    testWidgets('lists what the chest really gave', (tester) async {
      final r = result(cosmetic: epicAvatar);
      await show(tester, ChestOpenModal(chest: r.chest, result: r));
      expect(find.text('+2 fichas'), findsOneWidget);
      expect(find.text('+30 gemas'), findsOneWidget);
      expect(find.text('+2 pistas'), findsOneWidget);
      expect(find.text('+1 notas avanzadas'), findsOneWidget);
      expect(find.text('+2 giros de ruleta'), findsOneWidget);
      expect(find.textContaining('Fénix'), findsOneWidget);
      expect(find.textContaining('ÉPICO'), findsOneWidget);
      expect(find.text('RECOGER'), findsOneWidget);
    });

    testWidgets('says when the inventory was full', (tester) async {
      final r = result(hints: 3, hintsAdded: 1);
      await show(tester, ChestOpenModal(chest: r.chest, result: r));
      expect(find.textContaining('inventario lleno'), findsOneWidget);
    });

    testWidgets('a duplicate cosmetic shows the gems it paid instead', (tester) async {
      final r = result(duplicateOf: epicAvatar, refund: 420);
      await show(tester, ChestOpenModal(chest: r.chest, result: r));
      expect(find.textContaining('Ya tenías'), findsOneWidget);
      expect(find.textContaining('+420 gemas'), findsOneWidget);
    });

    testWidgets('explains a guaranteed Epic', (tester) async {
      final r = result(cosmetic: epicAvatar, pity: true);
      await show(tester, ChestOpenModal(chest: r.chest, result: r));
      expect(find.textContaining('garantizado'), findsOneWidget);
    });

    testWidgets('no cosmetic line when the chest held none', (tester) async {
      final r = result();
      await show(tester, ChestOpenModal(chest: r.chest, result: r));
      expect(find.textContaining('cosmético'), findsNothing);
    });

    testWidgets('fits a small screen', (tester) async {
      final r = result(cosmetic: epicAvatar, pity: true);
      await show(tester, ChestOpenModal(chest: r.chest, result: r), width: 320, height: 568);
      expect(tester.takeException(), isNull);
    });
  });

  group('WorldCompletionScreen', () {
    testWidgets('shows the world cleared with the real rewards of the crown chest', (tester) async {
      final r = result(type: ChestType.completion, cosmetic: epicAvatar);
      await show(
        tester,
        WorldCompletionScreen(biome: BiomeConfig.forStageNum(4), stageNum: 4, result: r),
        height: 1000,
      );
      expect(find.text('MUNDO COMPLETADO'), findsOneWidget);
      expect(find.text('+2 fichas'), findsOneWidget);
      expect(find.text('+30 gemas'), findsOneWidget);
      expect(find.textContaining('Fénix'), findsOneWidget);
      expect(find.text('CONTINUAR'), findsOneWidget);
    });
  });
}
