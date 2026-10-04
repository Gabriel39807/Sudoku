import '../../../shared/rarity.dart';

class BackgroundCosmetic {
  final String id;
  final String name;
  final String assetPath;
  final int? unlockLevel;
  final Rarity rarity;

  const BackgroundCosmetic({
    required this.id,
    required this.name,
    required this.assetPath,
    this.unlockLevel,
    this.rarity = Rarity.common,
  });

  bool get isAlwaysUnlocked => unlockLevel == null || unlockLevel! <= 1;
}
