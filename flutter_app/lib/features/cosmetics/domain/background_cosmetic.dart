import '../../../shared/rarity.dart';
import '../../../l10n/catalog/catalog.dart';

/// What stirs on top of a background.
enum BackgroundMotion { twinkle, snow, petals, leaves, bubbles, embers, fireflies, rain, glow, comets }

class BackgroundCosmetic {
  final String id;
  final String _name;
  String get name => tr(_name);
  final String assetPath;
  final int? unlockLevel;
  final Rarity rarity;

  /// Null for a still picture.
  final BackgroundMotion? motion;

  const BackgroundCosmetic({
    required this.id,
    required String name,
    required this.assetPath,
    this.unlockLevel,
    this.rarity = Rarity.common,
    this.motion,
  }) : _name = name;

  bool get isAlwaysUnlocked => unlockLevel == null || unlockLevel! <= 1;
}
