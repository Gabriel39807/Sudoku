import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_area_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const boardKey = ValueKey('board');
  const controlsKey = ValueKey('controls');

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: GameAreaLayout(
        board: SizedBox.expand(key: boardKey),
        controls: SizedBox.expand(key: controlsKey),
      ),
    ));
  }

  testWidgets('portrait stacks the controls under the board', (tester) async {
    await pump(tester, const Size(700, 1000));

    expect(tester.getRect(find.byKey(controlsKey)).top,
        tester.getRect(find.byKey(boardKey)).bottom);
  });

  testWidgets('on a tall tablet the controls stay compact and the board gets the rest', (tester) async {
    await pump(tester, const Size(700, 1000));

    expect(tester.getSize(find.byKey(controlsKey)).height, 360);
    expect(tester.getSize(find.byKey(boardKey)).height, 640);
  });

  testWidgets('on a short phone the controls keep a usable height', (tester) async {
    await pump(tester, const Size(393, 600));

    expect(tester.getSize(find.byKey(controlsKey)).height, 250);
  });

  testWidgets('landscape puts the controls beside the board', (tester) async {
    await pump(tester, const Size(1137, 590));

    final board = tester.getRect(find.byKey(boardKey));
    final controls = tester.getRect(find.byKey(controlsKey));
    expect(controls.left, board.right);
    expect(board.height, 590);
    expect(controls.height, 590);
    expect(controls.width, lessThanOrEqualTo(420));
  });
}
