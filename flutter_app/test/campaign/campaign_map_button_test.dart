import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_shell_screen.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MAPA on the level card opens the world map of that level', (tester) async {
    SharedPreferences.setMockInitialValues({'progression_level': 8});
    final container = ProviderContainer(
      overrides: [audioServiceProvider.overrideWith(SilentAudio.new)],
    );
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(initialLocation: '/game', routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('menu')),
      GoRoute(path: '/campaign', builder: (_, _) => const Text('worlds')),
      GoRoute(path: '/campaign/world', builder: (_, state) => Text('world ${state.extra}')),
      GoRoute(
        path: '/game',
        builder: (_, _) => const CampaignShellScreen(level: 3, variant: SudokuVariant.mini4),
      ),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 600));

    final notifier = container.read(gameProvider.notifier);
    // The notifier lives in the test zone: type the solution without awaiting it.
    final session = container.read(gameProvider).session!;
    final size = session.config.boardSize;
    for (final index in emptyCells(container)) {
      notifier.selectCell(index ~/ size, index % size);
      notifier.inputNumber(session.solution[index]);
    }
    for (var i = 0; i < 12 && find.text('MAPA').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.ensureVisible(find.text('MAPA'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('MAPA'));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 600));
      }
    }

    await settle();
    // The first win has rewards to show before leaving.
    if (find.textContaining('DESBLOQUEOS').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('CONTINUAR').last);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('CONTINUAR').last);
      await settle();
    }

    expect(find.text('menu'), findsNothing, reason: 'MAPA went to the menu');
    expect(find.text('world 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
