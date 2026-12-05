import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioSettings {
  final bool muted;
  final double volume;

  final bool musicOn;
  final double musicVolume;

  const AudioSettings({this.muted = false, this.volume = 1.0, this.musicOn = true, this.musicVolume = 0.5});

  AudioSettings copyWith({bool? muted, double? volume, bool? musicOn, double? musicVolume}) => AudioSettings(
        muted: muted ?? this.muted,
        volume: (volume ?? this.volume).clamp(0.0, 1.0),
        musicOn: musicOn ?? this.musicOn,
        musicVolume: (musicVolume ?? this.musicVolume).clamp(0.0, 1.0),
      );
}

Future<AudioSettings> loadAudioSettings() async {
  final prefs = await SharedPreferences.getInstance();
  final muted = prefs.getBool('audio_muted') ?? false;
  return AudioSettings(
    muted: muted,
    volume: prefs.getDouble('audio_volume') ?? 1.0,
    // Whoever had silenced the game does not get music by surprise.
    musicOn: prefs.getBool('music_on') ?? !muted,
    musicVolume: prefs.getDouble('music_volume') ?? 0.5,
  );
}

class AudioSettingsNotifier extends Notifier<AudioSettings> {
  @override
  AudioSettings build() {
    _load();
    // No music until we know what the player chose.
    return const AudioSettings(musicOn: false);
  }

  Future<void> _load() async {
    final loaded = await loadAudioSettings();
    if (ref.mounted) state = loaded;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_muted', state.muted);
    await prefs.setDouble('audio_volume', state.volume);
    await prefs.setBool('music_on', state.musicOn);
    await prefs.setDouble('music_volume', state.musicVolume);
  }

  Future<void> setMusicOn(bool value) async {
    state = state.copyWith(musicOn: value);
    await _save();
  }

  Future<void> setMusicVolume(double value) async {
    state = state.copyWith(musicVolume: value);
    await _save();
  }

  Future<void> setMuted(bool value) async {
    state = state.copyWith(muted: value);
    await _save();
  }

  Future<void> toggleMute() async {
    state = state.copyWith(muted: !state.muted);
    await _save();
  }

  Future<void> setVolume(double value) async {
    state = state.copyWith(volume: value.clamp(0.0, 1.0));
    await _save();
  }
}

final audioSettingsProvider =
    NotifierProvider<AudioSettingsNotifier, AudioSettings>(
  AudioSettingsNotifier.new,
);
