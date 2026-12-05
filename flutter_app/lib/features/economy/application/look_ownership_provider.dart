import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/theme_palette.dart';
import '../../cosmetics/data/cosmetics_storage.dart';
import '../../customization/data/customization_storage.dart';
import '../../customization/domain/game_background_theme.dart';
import '../../progression/application/progression_provider.dart';
import '../domain/look_unlocks.dart';
import 'wallet_provider.dart';

/// Which board frames, skies and palettes the player may wear.
class LookOwnership {
  final int level;
  final Set<String> bought;

  /// Worn before these pieces had a price: never taken away.
  final Set<String> kept;

  const LookOwnership({required this.level, this.bought = const {}, this.kept = const {}});

  bool owns(LookKind kind, String id) {
    final rule = LookUnlocks.of(kind, id);
    final key = LookUnlocks.key(kind, id);
    return rule.free || (rule.level != null && level >= rule.level!) || bought.contains(key) || kept.contains(key);
  }
}

class KeptLooksNotifier extends Notifier<Set<String>> {
  static const _key = 'kept_looks';

  late Future<void> _ready;
  Future<void> get ready => _ready;

  @override
  Set<String> build() {
    _ready = _load();
    return const {};
  }

  Future<void> keep(String key) async {
    await _ready;
    state = {...state, key};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state.toList());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    var saved = prefs.getStringList(_key);
    if (saved == null) {
      // First run with prices: keep whatever is being worn.
      final frame = await CosmeticsStorage().loadSelectedFrame();
      final custom = await CustomizationStorage.load();
      final sky = custom['background'] as GameBackgroundTheme?;
      final palette = custom['palette'] as AppPalette?;
      saved = [
        LookUnlocks.key(LookKind.boardFrame, frame),
        if (sky != null) LookUnlocks.key(LookKind.sky, sky.id),
        if (palette != null) LookUnlocks.key(LookKind.palette, '${AppPalette.indexOf(palette)}'),
      ];
      await prefs.setStringList(_key, saved);
    }
    state = saved.toSet();
  }
}

final keptLooksProvider = NotifierProvider<KeptLooksNotifier, Set<String>>(KeptLooksNotifier.new);

final lookOwnershipProvider = Provider<LookOwnership>((ref) => LookOwnership(
      level: ref.watch(playerLevelProvider).level,
      bought: ref.watch(walletProvider).ownedPremiumCosmetics.toSet(),
      kept: ref.watch(keptLooksProvider),
    ));
