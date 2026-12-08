import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/presentation/world_background.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ScrollController> _open(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final scroll = ScrollController();
  await tester.pumpWidget(MaterialApp(
    home: Stack(fit: StackFit.expand, children: [
      WorldScenery(stageNum: 2, scroll: scroll),
      ListView(controller: scroll, children: const [SizedBox(height: 8000)]),
    ]),
  ));
  await tester.pump();
  return scroll;
}

Rect _tile(WidgetTester tester, int i) => tester.getRect(find.byKey(Key('scenery-tile-$i')));

void main() {
  test('each world has its own illustration', () {
    expect(worldArt(1), 'assets/worlds/world_1.jpg');
    expect(worldArt(4), 'assets/worlds/world_4.jpg');
  });

  test('all ten worlds ship their illustration', () {
    for (var stage = 1; stage <= 10; stage++) {
      expect(File(worldArt(stage)).existsSync(), isTrue, reason: worldArt(stage));
    }
  });

  test('no two worlds share a sky', () {
    final skies = {for (var stage = 1; stage <= 10; stage++) worldSky(stage).join()};
    expect(skies, hasLength(10));
  });

  for (final size in [const Size(400, 850), const Size(1280, 800)]) {
    testWidgets('the art scrolls with the levels and covers ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      final scroll = await _open(tester, size);
      expect(_tile(tester, 0).width, size.width);
      expect(_tile(tester, 0).height, size.width * 1.5);
      expect(_tile(tester, 0).top, 0);

      scroll.jumpTo(300);
      await tester.pump();
      expect(_tile(tester, 0).top, -300);
      expect(_tile(tester, 0).bottom >= size.height || find.byKey(const Key('scenery-tile-1')).evaluate().isNotEmpty,
          isTrue);

      // Far down the path there is still art on the whole screen.
      scroll.jumpTo(5000);
      await tester.pump();
      final first = (5000 / (size.width * 1.5)).floor();
      expect(_tile(tester, first).top, lessThanOrEqualTo(0));
      var bottom = _tile(tester, first).bottom;
      for (var i = first + 1; find.byKey(Key('scenery-tile-$i')).evaluate().isNotEmpty; i++) {
        bottom = _tile(tester, i).bottom;
      }
      expect(bottom, greaterThanOrEqualTo(size.height));
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('seamless worlds repeat upright, painted ones mirror to hide the join', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<bool> mirrored(int stage) async {
      await tester.pumpWidget(MaterialApp(home: WorldScenery(stageNum: stage, animate: false)));
      final flip = tester.widget<Transform>(
          find.descendant(of: find.byKey(const Key('scenery-tile-1')), matching: find.byType(Transform)).first);
      return flip.transform.entry(1, 1) < 0;
    }

    for (var stage = 1; stage <= 10; stage++) {
      expect(await mirrored(stage), stage <= 4, reason: 'world $stage');
    }
  });
}
