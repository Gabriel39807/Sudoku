import 'package:flutter_app/core/audio/audio_settings.dart';
import 'package:flutter_app/core/audio/music.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Deck implements MusicDeck {
  final log = <String>[];
  @override
  Future<void> play(MusicTrack track, double volume) async => log.add('play ${track.name} $volume');
  @override
  Future<void> setVolume(double volume) async => log.add('volume $volume');
  @override
  Future<void> stop() async => log.add('stop');
}

void main() {
  test('each place has its music; results are left to their jingle', () {
    expect(trackFor('/'), MusicTrack.menu);
    expect(trackFor('/shop'), MusicTrack.menu);
    expect(trackFor('/game'), MusicTrack.game);
    expect(trackFor('/campaign-game'), MusicTrack.game);
    expect(trackFor('/academy/lesson'), MusicTrack.game);
    expect(trackFor('/victory'), isNull);
    expect(trackFor('/defeat'), isNull);
  });

  test('the conductor changes track only when needed and obeys settings and background', () async {
    final deck = _Deck();
    final conductor = MusicConductor(deck);
    const on = AudioSettings(musicVolume: 0.5);

    await conductor.update(location: '/', settings: on, foreground: true);
    await conductor.update(location: '/shop', settings: on, foreground: true);
    expect(deck.log, ['play menu 0.5']);

    await conductor.update(location: '/game', settings: on, foreground: true);
    await conductor.update(location: '/game', settings: on.copyWith(musicVolume: 0.2), foreground: true);
    await conductor.update(location: '/game', settings: on, foreground: false);
    await conductor.update(location: '/game', settings: on.copyWith(musicOn: false), foreground: true);
    expect(deck.log, ['play menu 0.5', 'play game 0.5', 'volume 0.2', 'stop']);
  });

  test('someone who had silenced the game does not get music by surprise', () async {
    SharedPreferences.setMockInitialValues({'audio_muted': true});
    expect((await loadAudioSettings()).musicOn, isFalse);
    SharedPreferences.setMockInitialValues({});
    expect((await loadAudioSettings()).musicOn, isTrue);
  });
}
