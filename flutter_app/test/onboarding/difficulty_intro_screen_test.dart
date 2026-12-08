import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/game/presentation/game_screen.dart';
import 'package:flutter_app/features/onboarding/presentation/difficulty_unlock_dialog.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var played = 0, back = 0;

  Future<void> open(WidgetTester tester, String difficulty, [Size size = const Size(360, 640)]) async {
    played = 0;
    back = 0;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    showDialog<void>(
      context: tester.element(find.byType(Scaffold).first),
      builder: (_) => DifficultyUnlockDialog(difficulty: difficulty, onPlay: () => played++, onBack: () => back++),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  final names = {
    'easy': () => currentL10n.gameFacil,
    'intermediate': () => currentL10n.gameIntermedio,
    'hard': () => currentL10n.gameDificil,
    'expert': () => currentL10n.gameExperto,
    'evil': () => currentL10n.gameMalvado,
    'mythic': () => currentL10n.statsMitico,
  };

  for (final MapEntry(key: id, value: name) in names.entries) {
    for (final size in const [Size(360, 640), Size(1219, 762)]) {
      testWidgets('$id introduces its character at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        await open(tester, id, size);
        expect(find.text(name()), findsOneWidget);
        expect(
          find.byWidgetPredicate((w) =>
              w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/ui/difficulties/$id.webp'),
          findsOneWidget,
        );
        expect(find.byType(CandyBackdrop), findsOneWidget);
        // The play button is on screen without scrolling.
        final play = tester.getRect(find.widgetWithText(CandyButton, currentL10n.campaignJugar));
        expect(play.bottom, lessThanOrEqualTo(size.height));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('$id promises only what a win really pays', (tester) async {
      await open(tester, id);
      final gems = EconomyConfig.gameGemRanges[id]!;
      expect(find.text(currentL10n.onboardingPorCadaVictoria), findsOneWidget);
      expect(find.text('${gems.min}–${gems.max}'), findsOneWidget);
      expect(find.text('${EconomyConfig.gameTokensByDifficulty[id]}'), findsOneWidget);
    });
  }

  testWidgets('play, back and close each leave the intro', (tester) async {
    await open(tester, 'hard');
    await tester.tap(find.widgetWithText(CandyButton, currentL10n.campaignJugar));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect((played, back), (1, 0));
    expect(find.byType(DifficultyUnlockDialog), findsNothing);

    await open(tester, 'hard');
    await tester.ensureVisible(find.widgetWithText(CandyButton, currentL10n.onboardingVolver));
    await tester.pump();
    await tester.tap(find.widgetWithText(CandyButton, currentL10n.onboardingVolver));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect((played, back), (0, 1));
    expect(find.byType(DifficultyUnlockDialog), findsNothing);

    await open(tester, 'hard');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect((played, back), (0, 1));
    expect(find.byType(DifficultyUnlockDialog), findsNothing);
  });

  testWidgets('going back returns to the difficulty list, not further', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('menu'))),
      GoRoute(path: '/difficulty', builder: (_, _) => const Scaffold(body: Text('lista'))),
      GoRoute(path: '/game', builder: (_, _) => const GameScreen(difficulty: 'hard')),
    ]);
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: router)));
    router.push('/difficulty');
    await tester.pump(const Duration(seconds: 1));
    router.push('/game');
    for (var i = 0; i < 20 && find.byType(DifficultyUnlockDialog).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.widgetWithText(CandyButton, currentL10n.onboardingVolver));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('lista'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });
}
