import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioSettings {
  final bool muted;
  final double volume;

  const AudioSettings({this.muted = false, this.volume = 1.0});

  AudioSettings copyWith({bool? muted, double? volume}) => AudioSettings(
        muted: muted ?? this.muted,
        volume: (volume ?? this.volume).clamp(0.0, 1.0),
      );
}

class AudioSettingsNotifier extends Notifier<AudioSettings> {
  @override
  AudioSettings build() {
    _load();
    return const AudioSettings();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AudioSettings(
      muted: prefs.getBool('audio_muted') ?? false,
      volume: prefs.getDouble('audio_volume') ?? 1.0,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_muted', state.muted);
    await prefs.setDouble('audio_volume', state.volume);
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
