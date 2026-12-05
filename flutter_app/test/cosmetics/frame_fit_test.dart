import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_test/flutter_test.dart';

const _side = 400.0;
const _pad = 60.0;
const _band = _side * GemFrameStyle.inset;

/// Solid pixels further than a third of the band outside the board.
Future<int> _spill(GemFrameStyle style) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(_pad, _pad);
  GemFramePainter(style, const AlwaysStoppedAnimation(0.2)).paint(canvas, const Size(_side, _side));
  const full = _side + _pad * 2;
  final image = await recorder.endRecording().toImage(full.toInt(), full.toInt());
  final bytes = (await image.toByteData())!;
  final allowed = const Rect.fromLTWH(_pad, _pad, _side, _side).inflate(_band / 3);
  var count = 0;
  for (var y = 0; y < full; y++) {
    for (var x = 0; x < full; x++) {
      if (!allowed.contains(Offset(x + .5, y + .5)) && bytes.getUint8((y * full.toInt() + x) * 4 + 3) > 200) count++;
    }
  }
  image.dispose();
  return count;
}

/// The pixels of the top left corner stone at clock [t].
Future<List<int>> _stone(GemFrameStyle style, double t) async {
  final recorder = ui.PictureRecorder();
  GemFramePainter(style, AlwaysStoppedAnimation(t)).paint(Canvas(recorder), const Size(_side, _side));
  final image = await recorder.endRecording().toImage(_side.toInt(), _side.toInt());
  final bytes = (await image.toByteData())!;
  final c = (_band * 0.72).round(), r = (_band * 0.35).round();
  final pixels = [
    for (var y = c - r; y <= c + r; y++)
      for (var x = c - r; x <= c + r; x++) bytes.getUint32((y * _side.toInt() + x) * 4),
  ];
  image.dispose();
  return pixels;
}

void main() {
  // Flames and bursts are meant to leap out of the frame.
  const leaping = {BoardMotif.flames, BoardMotif.lightning, BoardMotif.fireworks, BoardMotif.slime};

  testWidgets('decorations sit on the band instead of hanging off it', (tester) async {
    await tester.runAsync(() async {
      final offenders = <String, int>{};
      for (final style in [...GemFrameStyle.all, ...GemFrameStyle.specials]) {
        if (leaping.contains(style.motif)) continue;
        final spill = await _spill(style);
        if (spill > 40) offenders[style.motif.name] = spill;
      }
      expect(offenders, isEmpty);
    });
  });

  testWidgets('the corner stones of a moving frame glint, a still one rests', (tester) async {
    await tester.runAsync(() async {
      bool stones(GemFrameStyle f) => f.group != BoardFrameGroup.crystal && f.motif.scene == null;
      final moving = GemFrameStyle.all.firstWhere((f) => f.moving && stones(f));
      final still = GemFrameStyle.all.firstWhere((f) => !f.moving && stones(f));
      expect(await _stone(moving, 0.0), isNot(await _stone(moving, 0.12)));
      expect(await _stone(still, 0.0), await _stone(still, 0.12));
    });
  });

  test('pieces shrink away before they slide under a corner stone', () {
    expect(GemFramePainter.cornerFade(0, _band), 0);
    expect(GemFramePainter.cornerFade(_band * 0.6, _band), 0);
    expect(GemFramePainter.cornerFade(_band * 3, _band), 1);
  });
}
