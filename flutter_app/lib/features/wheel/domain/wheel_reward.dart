import 'dart:math' as dart_math;
import 'dart:ui' show Color;
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../../economy/domain/consumable_type.dart';
import '../../economy/domain/economy_config.dart';
import '../../../l10n/catalog/catalog.dart';

/// Spin types: free (daily), ad (watch), token (buy with tokens), premium (future IAP).
enum SpinType { free, ad, token, premium }

/// Size tier of a wheel prize (how big the win feels), used for the prize
/// popup colors and the jackpot label.
///
/// It is deliberately NOT the shared cosmetic `Rarity` (common..mythic): it
/// has different tiers (medium, jackpot) and describes a prize, not an item.
enum RewardRarity { common, medium, rare, jackpot }

/// What a wheel prize gives the player.
enum WheelPrizeKind {
  tokens,
  gems,
  hints,
  advancedNotes,

  /// The next prize that can be doubled is doubled (see `canBeDoubled`).
  doubleNext,

  /// One extra spin.
  freeSpin,

  /// Nothing this time. Keeps a pending x2 for the next spin.
  tryAgain,
}

class WheelReward {
  final String id;
  final String icon;
  final String _label;
  String get label => tr(_label);

  /// Units given: currency, items or spins. For `x2_reward` it is the
  /// multiplier (2). Zero for the empty prize.
  final int amount;
  final RewardRarity rarity;

  const WheelReward({
    required this.id,
    required this.icon,
    required String label,
    required this.amount,
    required this.rarity,
  }) : _label = label;

  /// Short text drawn on the wheel segment.
  String get displayText => switch (kind) {
        WheelPrizeKind.doubleNext => '$icon x$amount',
        WheelPrizeKind.freeSpin => '$icon +$amount',
        WheelPrizeKind.tryAgain => icon,
        _ => '$icon $amount',
      };

  bool get isCurrency => id.startsWith('gem') || id.startsWith('token');
  bool get isEmpty => id == 'empty';
  bool get isAdvancedNotes => id.startsWith('advanced_notes');
  bool get isHint => id.startsWith('hint');
  bool get isFreeSpin => id == 'free_spin';
  bool get isX2Reward => id == 'x2_reward';

  WheelPrizeKind get kind {
    if (id.startsWith('token')) return WheelPrizeKind.tokens;
    if (id.startsWith('gem')) return WheelPrizeKind.gems;
    if (isHint) return WheelPrizeKind.hints;
    if (isAdvancedNotes) return WheelPrizeKind.advancedNotes;
    if (isX2Reward) return WheelPrizeKind.doubleNext;
    if (isFreeSpin) return WheelPrizeKind.freeSpin;
    return WheelPrizeKind.tryAgain;
  }

  /// The inventory item this prize adds, or null when it is not an item.
  ConsumableType? get consumable => switch (kind) {
        WheelPrizeKind.hints => ConsumableType.hint,
        WheelPrizeKind.advancedNotes => ConsumableType.advancedNote,
        _ => null,
      };

  CurrencyType? get currencyType => switch (kind) {
        WheelPrizeKind.tokens => CurrencyType.tokens,
        WheelPrizeKind.gems => CurrencyType.gems,
        _ => null,
      };

  /// Whether a pending x2 doubles this prize. x2 itself, and the empty prize,
  /// have nothing to double.
  bool get canBeDoubled => switch (kind) {
        WheelPrizeKind.tokens ||
        WheelPrizeKind.gems ||
        WheelPrizeKind.hints ||
        WheelPrizeKind.advancedNotes ||
        WheelPrizeKind.freeSpin =>
          true,
        _ => false,
      };

  /// Units this prize gives when a x[multiplier] is pending.
  int amountWith(int multiplier) => canBeDoubled ? amount * multiplier : amount;
}

class WheelSegment {
  final WheelReward reward;
  final double weight;
  final Color color;

  const WheelSegment({
    required this.reward,
    required this.weight,
    required this.color,
  });
}

// ── Segment table (built from EconomyConfig.wheelPrizes) ─────────────────

typedef _Look = ({String icon, String label, RewardRarity rarity, Color color});

/// Look of each prize: icon, Spanish label, size tier and segment color.
/// Colors are one hue per kind (tokens blue, gems pink, hints green, notes
/// violet, x2 gold, free spin orange, try again grey), darker for bigger prizes.
_Look _look(WheelPrizeSpec s) {
  final tokenIcon = CurrencyAssets.emojiFor(CurrencyType.tokens);
  final gemIcon = CurrencyAssets.emojiFor(CurrencyType.gems);
  return switch (s.id) {
    'token_5' => (icon: tokenIcon, label: 'Tokens', rarity: RewardRarity.common, color: const Color(0xFF64B5F6)),
    'token_10' => (icon: tokenIcon, label: 'Tokens', rarity: RewardRarity.common, color: const Color(0xFF2196F3)),
    'token_20' => (icon: tokenIcon, label: 'Tokens', rarity: RewardRarity.medium, color: const Color(0xFF1976D2)),
    'token_40' => (icon: tokenIcon, label: 'Tokens', rarity: RewardRarity.rare, color: const Color(0xFF0D47A1)),
    'token_75' => (icon: tokenIcon, label: 'Tokens', rarity: RewardRarity.jackpot, color: const Color(0xFF1A237E)),
    'gem_2' => (icon: gemIcon, label: tr('Gemas'), rarity: RewardRarity.common, color: const Color(0xFFF48FB1)),
    'gem_5' => (icon: gemIcon, label: tr('Gemas'), rarity: RewardRarity.common, color: const Color(0xFFEC407A)),
    'gem_10' => (icon: gemIcon, label: tr('Gemas'), rarity: RewardRarity.medium, color: const Color(0xFFD81B60)),
    'gem_15' => (icon: gemIcon, label: tr('Gemas'), rarity: RewardRarity.rare, color: const Color(0xFFAD1457)),
    'hint_1' => (
        icon: '\u{1F4A1}',
        label: ConsumableType.hint.label,
        rarity: RewardRarity.common,
        color: const Color(0xFF66BB6A),
      ),
    'hint_2' => (
        icon: '\u{1F4A1}',
        label: ConsumableType.hint.pluralLabel,
        rarity: RewardRarity.medium,
        color: const Color(0xFF43A047),
      ),
    'hint_3' => (
        icon: '\u{1F4A1}',
        label: ConsumableType.hint.pluralLabel,
        rarity: RewardRarity.rare,
        color: const Color(0xFF2E7D32),
      ),
    'advanced_notes_1' => (
        icon: '\u{270F}\u{FE0F}',
        label: ConsumableType.advancedNote.label,
        rarity: RewardRarity.medium,
        color: const Color(0xFF9575CD),
      ),
    'advanced_notes_2' => (
        icon: '\u{270F}\u{FE0F}',
        label: ConsumableType.advancedNote.pluralLabel,
        rarity: RewardRarity.rare,
        color: const Color(0xFF673AB7),
      ),
    'x2_reward' => (icon: '\u{2728}', label: tr('Premio x2'), rarity: RewardRarity.rare, color: const Color(0xFFFFC107)),
    'free_spin' => (icon: '\u{1F504}', label: tr('Giro gratis'), rarity: RewardRarity.medium, color: const Color(0xFFFF7043)),
    _ => (icon: '\u{274C}', label: tr('Intentar de nuevo'), rarity: RewardRarity.common, color: const Color(0xFF616161)),
  };
}

WheelSegment _segmentFor(WheelPrizeSpec spec) {
  final look = _look(spec);
  return WheelSegment(
    reward: WheelReward(id: spec.id, icon: look.icon, label: look.label, amount: spec.amount, rarity: look.rarity),
    weight: spec.weight.toDouble(),
    color: look.color,
  );
}

final wheelSegments = [for (final spec in EconomyConfig.wheelPrizes) _segmentFor(spec)];

double get totalWeight => wheelSegments.fold<num>(0, (sum, s) => sum + s.weight).toDouble();

/// Picks the index of the winning segment, weighted. Pass a seeded [random]
/// to make the draw reproducible (tests).
int pickWeightedIndex({dart_math.Random? random}) {
  final rng = random ?? dart_math.Random();
  final roll = rng.nextDouble() * totalWeight;
  var cumulative = 0.0;
  for (var i = 0; i < wheelSegments.length; i++) {
    cumulative += wheelSegments[i].weight;
    if (roll < cumulative) return i;
  }
  return wheelSegments.length - 1;
}
