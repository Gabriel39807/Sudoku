import 'audio_events.dart';

/// Lets plain widgets make a sound without knowing about providers. The app
/// plugs the real player in; in tests nobody does, so it stays silent.
abstract final class Sfx {
  static void Function(AudioEvent event)? player;

  static void play(AudioEvent event) => player?.call(event);
}
