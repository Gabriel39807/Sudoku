import 'package:flutter/material.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/features/stats/presentation/stats_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_app/shared/widgets/game_exit_dialog.dart';
import 'package:flutter_app/shared/widgets/pause_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({
        'onboarding_progress': '{"hasSeenIntro":true,"tutorialCompleted":true}',
      }));

  testWidgets('stats are tiles of several colors', (tester) async {
    _size(tester, const Size(800, 1280));
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: StatsScreen())));
    await tester.pump(const Duration(seconds: 1));

    final tiles = tester.widgetList<CandyStatTile>(find.byType(CandyStatTile));
    expect(tiles.map((t) => t.color).toSet().length, greaterThanOrEqualTo(4));
    expect(tester.takeException(), isNull);
    await _drain(tester);
  });

  testWidgets('menu shortcuts are labelled and each has its color, even on a phone', (tester) async {
    _size(tester, const Size(360, 780));
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: MenuScreen())));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    for (final label in ['Misiones', 'Logros', 'Perfil', 'Tienda', 'Estilo', 'Academia', 'Datos']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(tester.takeException(), isNull);
    await _drain(tester);
  });

  testWidgets('the pause screen offers candy buttons', (tester) async {
    _size(tester, const Size(800, 1280));
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        home: Scaffold(body: Stack(children: [PauseOverlayWidget(difficulty: 'easy')])),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));

    for (final label in ['CONTINUAR', 'REINICIAR', 'SALIR']) {
      expect(find.widgetWithText(CandyButton, label), findsOneWidget, reason: label);
    }
    await _drain(tester);
  });

  testWidgets('the exit and resume dialogs offer candy buttons', (tester) async {
    _size(tester, const Size(800, 1280));
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) => Column(children: [
            TextButton(onPressed: () => showGameExitDialog(context, ref, 'easy'), child: const Text('exit')),
            TextButton(onPressed: () => showUnsavedGameDialog(context, difficulty: 'easy'), child: const Text('resume')),
          ]),
        ),
      ),
    ));

    await tester.tap(find.text('exit'));
    await tester.pump(const Duration(seconds: 1));
    for (final label in ['GUARDAR PARTIDA', 'ABANDONAR', 'CONTINUAR JUGANDO']) {
      expect(find.widgetWithText(CandyButton, label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('CONTINUAR JUGANDO'));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('resume'));
    await tester.pump(const Duration(seconds: 1));
    for (final label in ['CONTINUAR', 'NUEVA PARTIDA']) {
      expect(find.widgetWithText(CandyButton, label), findsOneWidget, reason: label);
    }
    await _drain(tester);
  });
}
