import 'dart:io';

import 'package:flutter_app/core/audio/audio_catalog.dart';
import 'package:flutter_app/core/audio/audio_events.dart';
import 'package:flutter_app/core/audio/music.dart';
import 'package:flutter_test/flutter_test.dart';

String _head(String path) => String.fromCharCodes(File(path).readAsBytesSync().take(4));

void main() {
  test('every event has a real WAV, not a renamed MP3', () {
    for (final event in AudioEvent.values) {
      final path = audioCatalog[event];
      expect(path, isNotNull, reason: event.name);
      expect(_head(path!), 'RIFF', reason: path);
    }
  });

  test('every music track is a loopable OGG', () {
    for (final track in MusicTrack.values) {
      expect(_head('assets/${track.asset}'), 'OggS', reason: track.name);
    }
  });

  test('a streak of right numbers climbs the scale and stays at the top', () {
    final climb = [for (var streak = 1; streak <= 8; streak++) placedSound(streak)];
    expect(climb.toSet(), hasLength(8));
    expect(climb.first, AudioEvent.numberPlaced);
    expect(placedSound(30), climb.last);
    expect(placedSound(0), AudioEvent.numberPlaced);
  });
}
