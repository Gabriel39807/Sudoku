import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/board_theme.dart';
import '../domain/frame_catalog.dart';
import '../domain/frame_skin.dart';
import '../data/cosmetics_storage.dart';

class CosmeticsState {
  final BoardTheme selectedTheme;
  final FrameSkin selectedFrame;
  final List<BoardTheme> availableThemes;
  final List<FrameSkin> availableFrames;
  final bool catalogLoaded;

  CosmeticsState({
    required this.selectedTheme,
    required this.selectedFrame,
    List<BoardTheme>? availableThemes,
    List<FrameSkin>? availableFrames,
    this.catalogLoaded = false,
  })  : availableThemes = availableThemes ?? BoardTheme.defaults,
      availableFrames = availableFrames ?? [FrameCatalog.fallbackDefault];

  CosmeticsState copyWith({
    BoardTheme? selectedTheme,
    FrameSkin? selectedFrame,
    List<BoardTheme>? availableThemes,
    List<FrameSkin>? availableFrames,
    bool? catalogLoaded,
  }) {
    return CosmeticsState(
      selectedTheme: selectedTheme ?? this.selectedTheme,
      selectedFrame: selectedFrame ?? this.selectedFrame,
      availableThemes: availableThemes ?? this.availableThemes,
      availableFrames: availableFrames ?? this.availableFrames,
      catalogLoaded: catalogLoaded ?? this.catalogLoaded,
    );
  }
}

class CosmeticsNotifier extends Notifier<CosmeticsState> {
  final _storage = CosmeticsStorage();

  @override
  CosmeticsState build() {
    _loadCatalog();
    _load();
    return CosmeticsState(
      selectedTheme: BoardTheme.defaults.first,
      selectedFrame: FrameCatalog.fallbackDefault,
    );
  }

  Future<void> _loadCatalog() async {
    final all = await FrameCatalog.loadAll();
    final frameId = await _storage.loadSelectedFrame();

    final frame = _findFrame(all, frameId);
    state = state.copyWith(
      availableFrames: all,
      selectedFrame: frame,
      catalogLoaded: true,
    );
  }

  Future<void> _load() async {
    final themeId = await _storage.loadSelectedTheme();
    final theme = BoardTheme.defaults.firstWhere(
      (t) => t.id == themeId,
      orElse: () => BoardTheme.defaults.first,
    );
    state = state.copyWith(selectedTheme: theme);
  }

  Future<void> selectTheme(String themeId) async {
    final theme = BoardTheme.defaults.firstWhere(
      (t) => t.id == themeId,
      orElse: () => BoardTheme.defaults.first,
    );
    state = state.copyWith(selectedTheme: theme);
    await _storage.saveSelectedTheme(themeId);
  }

  Future<void> selectFrame(String frameId) async {
    final frame = _findFrame(state.availableFrames, frameId);
    state = state.copyWith(selectedFrame: frame);
    await _storage.saveSelectedFrame(frameId);
  }

  FrameSkin _findFrame(List<FrameSkin> frames, String id) {
    for (final f in frames) {
      if (f.id == id) return f;
    }
    return frames.isNotEmpty ? frames.first : FrameCatalog.fallbackDefault;
  }
}

final cosmeticsProvider =
    NotifierProvider<CosmeticsNotifier, CosmeticsState>(CosmeticsNotifier.new);
