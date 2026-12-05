import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/scene_art.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('there are twenty different scenes', () {
    expect(SceneKind.values.length, greaterThanOrEqualTo(20));
  });

  test('every scene dresses both a board and an avatar, and moves', () {
    for (final scene in SceneKind.values) {
      final board = GemFrameStyle.all.where((f) => f.motif.scene == scene);
      final avatar = AvatarFrameCatalog.all.where((f) => f.style.scene == scene);
      expect(board, isNotEmpty, reason: 'board ${scene.name}');
      expect(avatar, isNotEmpty, reason: 'avatar ${scene.name}');
      expect(board.every((f) => f.moving), isTrue, reason: scene.name);
      expect(avatar.every((f) => f.isAnimated), isTrue, reason: scene.name);
    }
  });

  test('every scene paints on both shapes all along its loop', () {
    final shapes = [
      (Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 8, 344, 344), const Radius.circular(20))), 15.0),
      (Path()..addOval(Rect.fromCircle(center: const Offset(75, 75), radius: 54)), 10.0),
    ];
    for (final scene in SceneKind.values) {
      for (final (path, u) in shapes) {
        for (final t in [0.0, 0.31, 0.77, 0.999]) {
          final recorder = PictureRecorderProbe();
          SceneArt(recorder.canvas, path, u, t).draw(scene);
          recorder.finish();
        }
      }
    }
  });
}

class PictureRecorderProbe {
  final _recorder = PictureRecorder();
  late final canvas = Canvas(_recorder);
  void finish() => _recorder.endRecording().dispose();
}
