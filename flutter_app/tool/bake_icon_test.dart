// Draws the app icon and writes every size the stores and launchers need.
//
//   flutter test tool/bake_icon_test.dart
//
// The drawing lives in lib/shared/widgets/sugar_board_art.dart, which the
// loading screen uses too. It is drawn in code, so it is ours.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/shared/widgets/sugar_board_art.dart';
import 'package:flutter_test/flutter_test.dart';

const _res = 'android/app/src/main/res';
const _densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

Future<void> _save(String path, int side, void Function(Canvas canvas, double side) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder, Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble())), side.toDouble());
  final image = await recorder.endRecording().toImage(side, side);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// One adaptive layer, the full 108 dp.
void Function(Canvas, double) _layer(void Function(Canvas) draw) => (c, side) {
      c.scale(side / SugarBoardArt.canvas);
      draw(c);
    };

/// The whole icon cropped to its central [visible] dp, for places without layers.
void Function(Canvas, double) _flat(double visible, {double round = 0}) => (c, side) {
      if (round > 0) {
        c.clipRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, side, side), Radius.circular(side * round)));
      }
      c.scale(side / visible);
      c.translate(-(SugarBoardArt.canvas - visible) / 2, -(SugarBoardArt.canvas - visible) / 2);
      SugarBoardArt.paintBackground(c);
      SugarBoardArt.paintBoard(c);
    };

void main() {
  testWidgets('bake the icon', (tester) async {
    await tester.runAsync(() async {
      final font = File('assets/fonts/Baloo2.ttf').readAsBytesSync();
      await (FontLoader('Baloo2')..addFont(Future.value(ByteData.sublistView(font)))).load();

      for (final MapEntry(key: density, value: scale) in _densities.entries) {
        final folder = '$_res/mipmap-$density';
        final layer = (SugarBoardArt.canvas * scale).round();
        await _save('$folder/ic_launcher.png', (48 * scale).round(), _flat(66, round: 0.22));
        await _save('$folder/ic_launcher_background.png', layer, _layer(SugarBoardArt.paintBackground));
        await _save('$folder/ic_launcher_foreground.png', layer, _layer(SugarBoardArt.paintBoard));
        await _save('$folder/ic_launcher_monochrome.png', layer, _layer(SugarBoardArt.paintMonochrome));
      }
      // Play rounds the corners itself.
      await _save('docs/store/icon-512.png', 512, _flat(68));
    });
  });
}
