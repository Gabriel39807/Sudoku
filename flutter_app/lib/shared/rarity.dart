import 'dart:ui' show Color;
import '../l10n/catalog/catalog.dart';

/// Single rarity scale shared by avatars, avatar frames and backgrounds.
///
/// Not to be confused with `RewardRarity` (wheel), which classifies how big a
/// wheel prize is, not how rare a cosmetic is.
enum Rarity {
  common,
  rare,
  epic,
  legendary,
  mythic;

  /// Player-visible name (Spanish).
  String get label => switch (this) {
        Rarity.common => tr('COMÚN'),
        Rarity.rare => tr('RARO'),
        Rarity.epic => tr('ÉPICO'),
        Rarity.legendary => tr('LEGENDARIO'),
        Rarity.mythic => tr('MÍTICO'),
      };

  String get labelShort => switch (this) {
        Rarity.common => 'C',
        Rarity.rare => 'R',
        Rarity.epic => 'E',
        Rarity.legendary => 'L',
        Rarity.mythic => 'M',
      };

  Color get color => switch (this) {
        Rarity.common => const Color(0xFF9E9E9E),
        Rarity.rare => const Color(0xFF2196F3),
        Rarity.epic => const Color(0xFF9C27B0),
        Rarity.legendary => const Color(0xFFFFB300),
        Rarity.mythic => const Color(0xFFE53935),
      };

  Color get glowColor =>
      this == Rarity.common ? const Color(0x1FFFFFFF) : color;

  /// Folder under `assets/cosmetics/avatars` and `assets/cosmetics/avatar_frames`.
  /// Mythic assets live in the folder named `premium`.
  /// Backgrounds build their folder from [name] instead.
  String get assetDirectory => this == Rarity.mythic ? 'premium' : name;

  /// Parses an English id or a Spanish name, ignoring case.
  /// Unknown names fall back to [Rarity.common].
  static Rarity fromName(String name) {
    switch (name.toLowerCase()) {
      case 'rare':
      case 'raro':
        return Rarity.rare;
      case 'epic':
      case 'épico':
      case 'epico':
        return Rarity.epic;
      case 'legendary':
      case 'legendario':
        return Rarity.legendary;
      case 'mythic':
      case 'mítico':
      case 'mitico':
        return Rarity.mythic;
      default:
        return Rarity.common;
    }
  }
}
