import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/cosmetic_inventory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final all = [...BackgroundCatalog.all, ...BackgroundCatalog.specials];

  test('there is a wide choice, much of it free from the start', () {
    expect(all.length, greaterThanOrEqualTo(28));
    expect(all.map((b) => b.id).toSet().length, all.length);
    expect(all.map((b) => b.name).toSet().length, all.length);
    final free = BackgroundCatalog.all.where((b) => b.unlockLevel == null).map((b) => b.id).toList();
    expect(free.length, greaterThanOrEqualTo(17));
    expect(CosmeticInventory.defaultUnlockedIds, free);
  });

  test('the old pictures are gone', () {
    for (final file in ['rare/default_board.webp', 'legendary/night_board.webp', 'common/crystal_board.webp']) {
      expect(File('assets/cosmetics/backgrounds/$file').existsSync(), isFalse, reason: file);
    }
    final files = Directory('assets/cosmetics/backgrounds').listSync(recursive: true).whereType<File>();
    expect(files.length, all.length);
  });

  testWidgets('every background is a square picture, dark enough for white digits', (tester) async {
    await tester.runAsync(() async {
      for (final background in all) {
        final codec = await ui.instantiateImageCodec(File(background.assetPath).readAsBytesSync());
        final image = (await codec.getNextFrame()).image;
        expect(image.width, image.height, reason: background.id);
        final data = (await image.toByteData())!;
        var light = 0.0;
        var count = 0;
        for (var i = 0; i < data.lengthInBytes; i += 4 * 97) {
          light += (0.2126 * data.getUint8(i) + 0.7152 * data.getUint8(i + 1) + 0.0722 * data.getUint8(i + 2)) / 255;
          count++;
        }
        expect(light / count, lessThan(0.34), reason: background.id);
        image.dispose();
      }
    });
  });
}
