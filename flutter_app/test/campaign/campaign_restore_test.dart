import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/data/campaign_autosave.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_game_screen.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_shell_screen.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // One level of each board size: 4x4, 6x6, 8x8 and 9x9.
  for (final level in [10, 60, 130, 275]) {
    test('a saved game of level $level is restored with its board size', () async {
      final (c, game) = await startCampaignLevel(level);
      final size = CampaignStage.fromLevel(level).variant.config.boardSize;
      final saved = c.read(gameProvider);
      await CampaignAutosave.save(saved, level, CampaignStage.fromLevel(level).variant);

      await game.restoreCampaign();

      final state = c.read(gameProvider);
      expect(state.errorMessage, isNull);
      expect(state.session!.config.boardSize, size);
      expect(state.session!.currentBoard, saved.session!.currentBoard);
      expect(state.board.length, size);
      await finishCampaignGame(game);
    });
  }

  testWidgets('resuming shows the saved level, not level 1', (tester) async {
    late ProviderContainer container;
    await tester.runAsync(() async {
      final (c, game) = await startCampaignLevel(60);
      container = c;
      final saved = c.read(gameProvider);
      // Leaving the game clears the autosave, so it is written afterwards.
      game.abandonGame();
      await pumpEventQueue(times: 40);
      await CampaignAutosave.save(saved, 60, SudokuVariant.mini6);
    });

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: CampaignShellScreen(level: 1, variant: SudokuVariant.mini4, restore: true),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 300));
    }

    final screen = tester.widget<CampaignGameScreen>(find.byType(CampaignGameScreen));
    expect((screen.level, screen.variant), (60, SudokuVariant.mini6));
    container.read(gameProvider.notifier).abandonGame();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
