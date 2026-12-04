import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_area_layout.dart';
import 'package:flutter_app/features/game/presentation/widgets/game_controls.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(
    home: Scaffold(
      body: GameAreaLayout(
        header: SizedBox(height: 100, width: double.infinity),
        board: SizedBox.expand(),
        controls: GameControls(
          actions: SizedBox(key: Key('actions'), height: 80, width: double.infinity),
          extra: SizedBox(key: Key('extra'), height: 40, width: 200),
          keypad: SizedBox.expand(key: Key('keypad')),
        ),
      ),
    ),
  ));
}

Rect _rect(WidgetTester tester, String key) => tester.getRect(find.byKey(Key(key)));

void main() {
  testWidgets('wide: numbers first, the helps under them, same width', (tester) async {
    await _show(tester, const Size(1138, 640));
    final keypad = _rect(tester, 'keypad');
    final actions = _rect(tester, 'actions');
    expect(actions.top, greaterThanOrEqualTo(keypad.bottom));
    expect(actions.left, keypad.left);
    expect(actions.right, keypad.right);
    // The extra button sits between them instead of covering one.
    expect(_rect(tester, 'extra').top, greaterThanOrEqualTo(keypad.bottom));
    expect(_rect(tester, 'extra').bottom, lessThanOrEqualTo(actions.top));
  });

  testWidgets('tall: the helps stay above the numbers', (tester) async {
    await _show(tester, const Size(700, 1100));
    expect(_rect(tester, 'actions').bottom, lessThanOrEqualTo(_rect(tester, 'keypad').top));
  });
}
