import 'consumable_type.dart';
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
  final int errorCheckConsumables;
  final int eagleEyeConsumables;
  final int errorShieldConsumables;
  final int timeFreezeConsumables;
  final int reviveConsumables;
  final List<String> ownedPremiumCosmetics;

  const Wallet({
    this.gems = 0,
    this.tokens = 0,
    this.hintConsumables = 0,
    this.advancedNoteConsumables = 0,
    this.streakShields = 0,
    this.errorCheckConsumables = 0,
    this.eagleEyeConsumables = 0,
    this.errorShieldConsumables = 0,
    this.timeFreezeConsumables = 0,
    this.reviveConsumables = 0,
    this.ownedPremiumCosmetics = const [],
  });

  /// How many units of [type] the player holds.
  int countOf(ConsumableType type) => switch (type) {
        ConsumableType.hint => hintConsumables,
        ConsumableType.advancedNote => advancedNoteConsumables,
        ConsumableType.streakShield => streakShields,
        ConsumableType.errorCheck => errorCheckConsumables,
        ConsumableType.eagleEye => eagleEyeConsumables,
        ConsumableType.errorShield => errorShieldConsumables,
        ConsumableType.timeFreeze => timeFreezeConsumables,
        ConsumableType.revive => reviveConsumables,
      };

  /// Copy of this wallet holding exactly [count] units of [type].
  /// Does not apply the cap: callers decide how to clamp.
  Wallet withConsumable(ConsumableType type, int count) => switch (type) {
        ConsumableType.hint => copyWith(hintConsumables: count),
        ConsumableType.advancedNote => copyWith(advancedNoteConsumables: count),
        ConsumableType.streakShield => copyWith(streakShields: count),
        ConsumableType.errorCheck => copyWith(errorCheckConsumables: count),
        ConsumableType.eagleEye => copyWith(eagleEyeConsumables: count),
        ConsumableType.errorShield => copyWith(errorShieldConsumables: count),
        ConsumableType.timeFreeze => copyWith(timeFreezeConsumables: count),
        ConsumableType.revive => copyWith(reviveConsumables: count),
      };

  Wallet copyWith({
    int? gems,
    int? tokens,
    int? hintConsumables,
    int? advancedNoteConsumables,
    int? streakShields,
    int? errorCheckConsumables,
    int? eagleEyeConsumables,
    int? errorShieldConsumables,
    int? timeFreezeConsumables,
    int? reviveConsumables,
    List<String>? ownedPremiumCosmetics,
  }) =>
      Wallet(
        gems: gems ?? this.gems,
        tokens: tokens ?? this.tokens,
        hintConsumables: hintConsumables ?? this.hintConsumables,
        advancedNoteConsumables: advancedNoteConsumables ?? this.advancedNoteConsumables,
        streakShields: streakShields ?? this.streakShields,
        errorCheckConsumables: errorCheckConsumables ?? this.errorCheckConsumables,
        eagleEyeConsumables: eagleEyeConsumables ?? this.eagleEyeConsumables,
        errorShieldConsumables: errorShieldConsumables ?? this.errorShieldConsumables,
        timeFreezeConsumables: timeFreezeConsumables ?? this.timeFreezeConsumables,
        reviveConsumables: reviveConsumables ?? this.reviveConsumables,
        ownedPremiumCosmetics: ownedPremiumCosmetics ?? this.ownedPremiumCosmetics,
      );

  Map<String, dynamic> toJson() => {
        'gems': gems,
        'tokens': tokens,
        'hintConsumables': hintConsumables,
        'advancedNoteConsumables': advancedNoteConsumables,
        'streakShields': streakShields,
        'errorCheckConsumables': errorCheckConsumables,
        'eagleEyeConsumables': eagleEyeConsumables,
        'errorShieldConsumables': errorShieldConsumables,
        'timeFreezeConsumables': timeFreezeConsumables,
        'reviveConsumables': reviveConsumables,
        'ownedPremiumCosmetics': ownedPremiumCosmetics,
      };

  /// Reads a saved wallet. Fields missing from older versions default to 0 and
  /// the legacy `souls` key is still read as gems.
  factory Wallet.fromJson(Map<String, dynamic> json) {
    int count(String key) {
      final value = json[key] as int? ?? 0;
      return value < 0 ? 0 : value;
    }

    return Wallet(
      gems: json['gems'] as int? ?? json['souls'] as int? ?? 0,
      tokens: json['tokens'] as int? ?? 0,
      hintConsumables: count('hintConsumables'),
      advancedNoteConsumables: count('advancedNoteConsumables'),
      streakShields: count('streakShields'),
      errorCheckConsumables: count('errorCheckConsumables'),
      eagleEyeConsumables: count('eagleEyeConsumables'),
      errorShieldConsumables: count('errorShieldConsumables'),
      timeFreezeConsumables: count('timeFreezeConsumables'),
      reviveConsumables: count('reviveConsumables'),
      ownedPremiumCosmetics: (json['ownedPremiumCosmetics'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
