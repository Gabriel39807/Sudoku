import 'package:audioplayers/audioplayers.dart' hide AudioEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_catalog.dart';
import 'audio_events.dart';
import 'audio_settings.dart';

class AudioService {
  final Ref _ref;
  final _playerPool = <AudioEvent, AudioPlayer>{};
  final _lastPlayed = <AudioEvent, DateTime>{};

  static const _rateLimit = Duration(milliseconds: 80);

  AudioService(this._ref);

  AudioPlayer _player(AudioEvent event) {
    if (_playerPool.containsKey(event)) return _playerPool[event]!;
    final p = AudioPlayer();
    // An effect never takes the audio focus away, or it would cut the music.
    p.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build()).ignore();
    p.setReleaseMode(ReleaseMode.stop).ignore();
    _playerPool[event] = p;
    return p;
  }

  Future<void> play(AudioEvent event) async {
    final settings = _ref.read(audioSettingsProvider);
    if (settings.muted) return;
    if (settings.volume <= 0) return;

    final now = DateTime.now();
    if (_lastPlayed.containsKey(event) &&
        now.difference(_lastPlayed[event]!) < _rateLimit) {
      return;
    }
    _lastPlayed[event] = now;

    final path = audioCatalog[event];
    if (path == null) return;

    try {
      final player = _player(event);
      await player.setVolume(settings.volume);
      await player.stop();
      await player.play(AssetSource(path.replaceFirst('assets/', '')));
    } catch (_) {}
  }

  void dispose() {
    for (final p in _playerPool.values) {
      p.dispose();
    }
    _playerPool.clear();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) => AudioService(ref));
