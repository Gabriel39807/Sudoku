import '../../../shared/rarity.dart';

/// What stirs on top of a background.
enum BackgroundMotion { twinkle, snow, petals, leaves, bubbles, embers, fireflies, rain, glow, comets }

class BackgroundCosmetic {
  final String id;
  final String name;
  final String assetPath;
  final int? unlockLevel;
  final Rarity rarity;

  /// Null for a still picture.
  final BackgroundMotion? motion;

  const BackgroundCosmetic({
    required this.id,
    required this.name,
    required this.assetPath,
    this.unlockLevel,
    this.rarity = Rarity.common,
    this.motion,
  });

  bool get isAlwaysUnlocked => unlockLevel == null || unlockLevel! <= 1;
}
