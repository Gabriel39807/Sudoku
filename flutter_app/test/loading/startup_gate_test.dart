import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/loading/presentation/startup_gate.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_app/shared/widgets/sugar_board_art.dart';
import 'package:flutter_test/flutter_test.dart';

const _game = Text('el juego', textDirection: TextDirection.ltr);
const _minimum = Duration(milliseconds: 1800);

Future<void> _open(
  WidgetTester tester, {
  required Future<void> Function() load,
  Size size = const Size(1138, 711),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(StartupGate(load: load, child: _game));
}

SugarBoardPainter _board(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(StartupGate.boardKey)).painter! as SugarBoardPainter;

/// Lets the gate open and finishes the fade.
Future<void> _settle(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('shows the name and the candy board, and holds the game back', (tester) async {
    await _open(tester, load: () async {});
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('SUGARDOKU'), findsOneWidget);
    expect(find.text('SUDOKU DULCE'), findsOneWidget);
    expect(find.byKey(StartupGate.boardKey), findsOneWidget);
    expect(find.text('el juego'), findsNothing);
    await _settle(tester, _minimum);
  });

  testWidgets('Gomi dozes while the game loads and wakes up when it is ready', (tester) async {
    final loaded = Completer<void>();
    await _open(tester, load: () => loaded.future);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.sleepy);

    loaded.complete();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.happy);
    await _settle(tester, const Duration(milliseconds: 400));
  });

  testWidgets('the tiles light up one after the other, then the game opens', (tester) async {
    await _open(tester, load: () async {});
    final seen = <int>[];
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      seen.add(_board(tester).lit);
    }
    expect(seen.first, lessThan(3));
    expect(seen.last, greaterThan(5));
    expect(seen, [...seen]..sort());
    expect(find.text('el juego'), findsNothing);

    await _settle(tester, const Duration(milliseconds: 400));
    expect(find.text('el juego'), findsOneWidget);
    expect(find.text('SUGARDOKU'), findsNothing);
  });

  testWidgets('waits for a slow load without showing the board as full', (tester) async {
    final loaded = Completer<void>();
    await _open(tester, load: () => loaded.future);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('el juego'), findsNothing);
    expect(_board(tester).lit, lessThan(8));

    loaded.complete();
    await _settle(tester, const Duration(milliseconds: 100));
    expect(find.text('el juego'), findsOneWidget);
  });

  testWidgets('a failed load never locks the player out', (tester) async {
    await _open(tester, load: () async => throw StateError('no storage'));
    await _settle(tester, _minimum);
    expect(find.text('el juego'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nor does a load that never ends', (tester) async {
    await _open(tester, load: () => Completer<void>().future);
    await _settle(tester, const Duration(seconds: 6));
    expect(find.text('el juego'), findsOneWidget);
  });

  testWidgets('the golden tile jumps', (tester) async {
    await _open(tester, load: () async {});
    final heights = <double>{};
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 130));
      heights.add(_board(tester).heroLift);
    }
    expect(heights.length, greaterThan(2));
    await _settle(tester, _minimum);
  });

  testWidgets('and stays still when animations are off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, load: () async {});
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 130));
      expect(_board(tester).heroLift, 0);
    }
    expect(find.text('el juego'), findsNothing);
    await _settle(tester, _minimum);
    expect(find.text('el juego'), findsOneWidget);
  });

  for (final size in [const Size(360, 640), const Size(740, 360), const Size(711, 1138)]) {
    testWidgets('fits ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await _open(tester, load: () async {}, size: size);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      for (final finder in [find.byKey(StartupGate.boardKey), find.text('SUGARDOKU'), find.text('SUDOKU DULCE')]) {
        final rect = tester.getRect(finder);
        expect(rect.left >= 0 && rect.top >= 0, isTrue);
        expect(rect.right <= size.width && rect.bottom <= size.height, isTrue);
      }
      await _settle(tester, _minimum);
    });
  }

  test('the app starts behind the gate', () {
    expect(File('lib/main.dart').readAsStringSync(), contains('StartupGate('));
  });
}
