import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'audio_service.dart';
import 'audio_settings.dart';
import 'music.dart';
import 'sfx.dart';

/// Keeps the game sounding: plugs in the effects and follows the screen, the
/// settings and the app going to the background with the right music.
class AudioHost extends ConsumerStatefulWidget {
  const AudioHost({super.key, required this.router, this.deck});

  final GoRouter router;
  final MusicDeck? deck;

  @override
  ConsumerState<AudioHost> createState() => _AudioHostState();
}

class _AudioHostState extends ConsumerState<AudioHost> with WidgetsBindingObserver {
  late final MusicDeck _deck = widget.deck ?? PlayerMusicDeck();
  late final MusicConductor _conductor = MusicConductor(_deck);
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    final audio = ref.read(audioServiceProvider);
    Sfx.player = (event) => audio.play(event);
    WidgetsBinding.instance.addObserver(this);
    widget.router.routerDelegate.addListener(_sync);
    ref.listenManual(audioSettingsProvider, (_, _) => _sync(), fireImmediately: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    // After the frame: the router may notify while it is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final matches = widget.router.routerDelegate.currentConfiguration;
      if (matches.isEmpty) return;
      _conductor.update(
        location: matches.last.matchedLocation,
        settings: ref.read(audioSettingsProvider),
        foreground: _foreground,
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.router.routerDelegate.removeListener(_sync);
    Sfx.player = null;
    _deck.stop();
    final deck = _deck;
    if (deck is PlayerMusicDeck) deck.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
