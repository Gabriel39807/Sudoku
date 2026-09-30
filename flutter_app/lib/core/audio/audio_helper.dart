import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_service.dart';
import 'audio_events.dart';

/// Static helper for triggering audio from any context.
class Audio {
  static void play(WidgetRef ref, AudioEvent event) {
    ref.read(audioServiceProvider).play(event);
  }

  static void click(WidgetRef ref) => play(ref, AudioEvent.uiClick);
  static void back(WidgetRef ref) => play(ref, AudioEvent.uiBack);
}
