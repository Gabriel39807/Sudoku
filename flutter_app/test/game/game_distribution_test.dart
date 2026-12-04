import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_area_layout.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(
    home: Scaffold(
      body: GameAreaLayout(
        header: SizedBox(key: Key('header'), height: 120, width: double.infinity),
        board: SizedBox.expand(key: Key('board')),
        controls: SizedBox.expand(key: Key('controls')),
      ),
    ),
  ));
}

Rect _rect(WidgetTester tester, String key) => tester.getRect(find.byKey(Key(key)));

void main() {
  testWidgets('wide: the scoreboard heads the control column, beside the board', (tester) async {
    await _show(tester, const Size(1138, 640));
    final header = _rect(tester, 'header');
    final controls = _rect(tester, 'controls');
    expect(header.left, greaterThanOrEqualTo(_rect(tester, 'board').right));
    expect(header.center.dx, controls.center.dx);
    expect(controls.top, greaterThanOrEqualTo(header.bottom));
    // Breathing room at the screen edge.
    expect(controls.right, lessThanOrEqualTo(1138 - 12));
  });

  testWidgets('tall: the scoreboard sits on top of the board', (tester) async {
    await _show(tester, const Size(700, 1100));
    expect(_rect(tester, 'header').bottom, lessThanOrEqualTo(_rect(tester, 'board').top));
    expect(_rect(tester, 'board').bottom, lessThanOrEqualTo(_rect(tester, 'controls').top));
  });

  testWidgets('the figures share the width in equal tiles with names', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 400,
            child: GameStatsRow([
              GameStat('CELDAS', '18'),
              GameStat('ERRORES', '✕ 0/3'),
              GameStat('PRECISIÓN', '100%'),
            ]),
          ),
        ),
      ),
    ));
    expect(find.text('PRECISIÓN'), findsOneWidget);
    final x = ['CELDAS', 'ERRORES', 'PRECISIÓN'].map((l) => tester.getCenter(find.text(l)).dx).toList();
    expect(x[1] - x[0], moreOrLessEquals(x[2] - x[1], epsilon: 1));
    expect(x[1], moreOrLessEquals(400, epsilon: 1));
    expect(tester.takeException(), isNull);
  });
}
