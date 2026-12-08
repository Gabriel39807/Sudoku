import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/defeat_screen.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the header shows a candy banner, the clock and exit, on a phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var left = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: GameHud(
          eyebrow: 'CAMPAÑA',
          title: 'NIVEL 875',
          caption: 'JEFE · CONTRARRELOJ',
          clock: const GameClock(text: '04:05'),
          onExit: () => left = true,
        ),
      ),
    ));
    expect(find.widgetWithText(CandyBanner, 'NIVEL 875'), findsOneWidget);
    expect(find.text('04:05'), findsOneWidget);
    await tester.tap(find.byTooltip('Salir'));
    expect(left, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('difficulty ids are shown in Spanish', (tester) async {
    expect(difficultyLabel('easy'), 'FÁCIL');
    expect(difficultyLabel('hard'), 'DIFÍCIL');
    expect(difficultyLabel('mythic'), 'MÍTICO');
  });

  testWidgets('the defeat screen uses candy buttons and fits a short screen', (tester) async {
    tester.view.physicalSize = const Size(740, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: DefeatScreen(difficulty: 'hard'))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.widgetWithText(CandyButton, 'REINTENTAR'), findsOneWidget);
    expect(find.widgetWithText(CandyButton, 'MENÚ'), findsOneWidget);
    expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.sad);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
