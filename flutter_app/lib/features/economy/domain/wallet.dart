import 'economy_config.dart';

class Wallet {
  static const maxHints = EconomyConfig.maxHints;
  static const maxAdvancedNotes = EconomyConfig.maxAdvancedNotes;
  static const maxStreakShields = EconomyConfig.maxStreakShields;

  final int gems;
  final int tokens;
  final int hintConsumables;
  final int advancedNoteConsumables;
  final int streakShields;
  final List<String> ownedPremiumCosmetics;

  const Wallet({
    this.gems = 0,
    this.tokens = 0,
    this.hintConsumables = 0,
    this.advancedNoteConsumables = 0,
    this.streakShields = 0,
    this.ownedPremiumCosmetics = const [],
  });

  Wallet copyWith({
    int? gems,
    int? tokens,
    int? hintConsumables,
    int? advancedNoteConsumables,
    int? streakShields,
    List<String>? ownedPremiumCosmetics,
  }) =>
      Wallet(
        gems: gems ?? this.gems,
        tokens: tokens ?? this.tokens,
        hintConsumables: hintConsumables ?? this.hintConsumables,
        advancedNoteConsumables: advancedNoteConsumables ?? this.advancedNoteConsumables,
        streakShields: streakShields ?? this.streakShields,
        ownedPremiumCosmetics: ownedPremiumCosmetics ?? this.ownedPremiumCosmetics,
      );

  Map<String, dynamic> toJson() => {
        'gems': gems,
        'tokens': tokens,
        'hintConsumables': hintConsumables,
        'advancedNoteConsumables': advancedNoteConsumables,
        'streakShields': streakShields,
        'ownedPremiumCosmetics': ownedPremiumCosmetics,
      };

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        gems: json['gems'] as int? ?? json['souls'] as int? ?? 0,
        tokens: json['tokens'] as int? ?? 0,
        hintConsumables: json['hintConsumables'] as int? ?? 0,
        advancedNoteConsumables: json['advancedNoteConsumables'] as int? ?? 0,
        streakShields: json['streakShields'] as int? ?? 0,
        ownedPremiumCosmetics: (json['ownedPremiumCosmetics'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}
