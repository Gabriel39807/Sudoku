import 'package:audioplayers/audioplayers.dart';

import 'audio_settings.dart';

export 'audio_catalog.dart' show placedSound;

enum MusicTrack {
  menu('audio/music/menu.ogg'),
  game('audio/music/game.ogg');

  const MusicTrack(this.asset);
  final String asset;
}

/// The music of each place; null where the jingle of a result must be heard.
MusicTrack? trackFor(String location) => switch (location) {
      '/game' || '/campaign-game' || '/academy/lesson' => MusicTrack.game,
      '/victory' || '/defeat' => null,
      _ => MusicTrack.menu,
    };

abstract class MusicDeck {
  Future<void> play(MusicTrack track, double volume);
  Future<void> setVolume(double volume);
  Future<void> stop();
}

class PlayerMusicDeck implements MusicDeck {
  AudioPlayer? _player;

  @override
  Future<void> play(MusicTrack track, double volume) => _safely(() async {
        final player = _player ??= AudioPlayer();
        await player.stop();
        await player.setReleaseMode(ReleaseMode.loop);
        await player.play(AssetSource(track.asset), volume: volume);
      });

  @override
  Future<void> setVolume(double volume) => _safely(() async => _player?.setVolume(volume));

  @override
  Future<void> stop() => _safely(() async => _player?.stop());

  void dispose() => _player?.dispose();

  /// Music is a nicety: a device that cannot play it must not break the game.
  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}

/// Decides what should be sounding and only touches the deck when it changes.
class MusicConductor {
  MusicConductor(this._deck);

  final MusicDeck _deck;
  MusicTrack? _playing;
  double _volume = 0;

  Future<void> update({required String location, required AudioSettings settings, required bool foreground}) async {
    final wanted =
        foreground && settings.musicOn && settings.musicVolume > 0 ? trackFor(location) : null;
    final volume = settings.musicVolume;
    if (wanted != _playing) {
      _playing = wanted;
      _volume = volume;
      await (wanted == null ? _deck.stop() : _deck.play(wanted, volume));
    } else if (wanted != null && volume != _volume) {
      _volume = volume;
      await _deck.setVolume(volume);
    }
  }
}
