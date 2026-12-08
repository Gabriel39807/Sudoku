import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/presentation/victory_screen.dart';
import 'package:flutter_app/features/game/presentation/widgets/reward_summary_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the victory screen shows the gems, tokens and XP the game paid', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final (container, notifier) = await tester.runAsync(() async {
      final (container, notifier) = await startGame(blanks: 1);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      await done;
      return (container, notifier);
    }) as (ProviderContainer, GameNotifier);

    final reward = notifier.lastReward!;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: VictoryScreen(difficulty: 'hard')),
    ));
    await tester.pump(const Duration(seconds: 3));

    expect(find.byType(RewardSummaryCard), findsOneWidget);
    expect(find.byType(CandyButton), findsWidgets);
    expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.cheer);
    expect(find.text('RECOMPENSAS'), findsOneWidget);
    expect(find.text('+${reward.gems}'), findsOneWidget);
    expect(find.text('+${reward.tokens}'), findsOneWidget);
    expect(find.text('GEMAS'), findsOneWidget);
    expect(find.text('FICHAS'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.runAsync(() async {
      await finish(notifier);
    });
  });
}
