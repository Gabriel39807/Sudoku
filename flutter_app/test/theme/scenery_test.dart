import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/game_background_wrapper.dart';
import 'package:flutter_app/core/theme/scenery.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every sky has a rendered scenery and all eight are used', () {
    final used = {for (final sky in GameBackgroundTheme.values) sceneryArt(sky)};
    expect(used, hasLength(8));
    for (final art in used) {
      expect(File(art).existsSync(), isTrue, reason: art);
    }
  });

  for (final size in [const Size(400, 850), const Size(1280, 800)]) {
    testWidgets('the land sits at the bottom of a ${size.width.toInt()}x${size.height.toInt()} screen, behind the page',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: GameBackgroundWrapper(child: SizedBox.expand(key: Key('page')))),
      ));

      final land = tester.getRect(find.byKey(const Key('scenery-land')));
      expect(land.bottom, size.height);
      expect(land.width, size.width);
      expect(land.top, greaterThan(size.height * 0.4), reason: 'the board area stays open');
      expect(tester.getSize(find.byKey(const Key('page'))), size);
      final image = tester.widget<Image>(
          find.descendant(of: find.byKey(const Key('scenery-land')), matching: find.byType(Image)));
      expect((image.image as AssetImage).assetName, sceneryArt(GameBackgroundTheme.defaultBackground));
    });
  }
}
