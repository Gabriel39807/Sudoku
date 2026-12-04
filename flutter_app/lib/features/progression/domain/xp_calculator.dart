import 'dart:math' as math;

import '../../economy/domain/economy_config.dart';
import '../../game/domain/game_state.dart';

/// What the XP formula needs to know about a finished game.
///
/// Kept apart from `GameState` so the formula can be tested without building
/// a whole game.
class XpInput {
  final String difficulty;
  final int errors;
  final int hints;
  final bool autoCompleted;
  final int elapsedSeconds;
  final int maxCombo;

  /// A shield or a revive was used.
  final bool assisted;

  /// The clock was frozen at some point.
  final bool timeFrozen;

  const XpInput({
    required this.difficulty,
    required this.errors,
    required this.hints,
    required this.autoCompleted,
    required this.elapsedSeconds,
    required this.maxCombo,
    this.assisted = false,
    this.timeFrozen = false,
  });

  /// A game with no errors, no hints and no autocomplete.
  bool get isClean => errors == 0 && hints == 0 && !autoCompleted && !assisted;
}

enum XpModifierKind {
  clean,
  underTarget,
  fastFinish,
  combo,
  hints,
  errors,
  autoComplete,
}

/// One line of the multiplier: [value] is a fraction (0.30 means +30 %),
/// negative for penalties.
class XpModifier {
  final XpModifierKind kind;
  final double value;

  const XpModifier(this.kind, this.value);

  /// XP this line is worth on top of (or under) the base.
  int amountFor(int base) => (base * value).round();
}

class XpResult {
  final String difficulty;
  final int base;
  final double multiplier;
  final int total;
  final List<XpModifier> modifiers;

  const XpResult({
    required this.difficulty,
    required this.base,
    required this.multiplier,
    required this.total,
    required this.modifiers,
  });

  /// True when the multiplier hit the floor, so the penalties were cut short.
  bool get floored => multiplier == EconomyConfig.xpMinMultiplier;
}

class XpCalculator {
  XpCalculator._();

  /// XP of a finished game, from the game state.
  static XpResult compute(GameState state) {
    return fromStats(XpInput(
      difficulty: state.difficulty,
      errors: state.errors,
      hints: state.usedHints,
      autoCompleted: state.completedWithAutocomplete,
      elapsedSeconds: state.elapsedSeconds,
      maxCombo: state.maxCombo,
      assisted: state.boosterAssisted,
      timeFrozen: state.freezesUsed > 0,
    ));
  }

  /// `XP = round(base * max(0.25, m))`. Pure: same input, same result.
  ///
  /// An unknown difficulty id (for example `daily`, the daily challenge) is
  /// paid like `easy`.
  static XpResult fromStats(XpInput input) {
    final base = EconomyConfig.xpBaseByDifficulty[input.difficulty] ??
        EconomyConfig.xpBaseByDifficulty['easy']!;
    final target = EconomyConfig.xpTargetSeconds[input.difficulty] ??
        EconomyConfig.xpTargetSeconds['easy']!;

    final modifiers = <XpModifier>[];
    if (input.isClean) {
      modifiers.add(const XpModifier(XpModifierKind.clean, EconomyConfig.xpCleanBonus));
    }

    // elapsed < fraction * target; the epsilon absorbs float noise in target * 0.8.
    final fastLimit = target * EconomyConfig.xpFastTargetFraction;
    if (input.timeFrozen) {
      // No speed bonus with a frozen clock.
    } else if (input.elapsedSeconds < fastLimit - 1e-9) {
      modifiers.add(const XpModifier(XpModifierKind.fastFinish, EconomyConfig.xpFastBonus));
    } else if (input.elapsedSeconds < target) {
      modifiers.add(const XpModifier(XpModifierKind.underTarget, EconomyConfig.xpUnderTargetBonus));
    }

    if (input.maxCombo >= EconomyConfig.xpComboTier2Min) {
      modifiers.add(const XpModifier(XpModifierKind.combo, EconomyConfig.xpComboTier2Bonus));
    } else if (input.maxCombo >= EconomyConfig.xpComboTier1Min) {
      modifiers.add(const XpModifier(XpModifierKind.combo, EconomyConfig.xpComboTier1Bonus));
    }

    if (input.hints > 0) {
      final penalty = math.min(
        EconomyConfig.xpHintPenaltyMax,
        EconomyConfig.xpHintPenalty * input.hints,
      );
      modifiers.add(XpModifier(XpModifierKind.hints, -penalty));
    }
    if (input.errors > 0) {
      modifiers.add(const XpModifier(XpModifierKind.errors, -EconomyConfig.xpErrorPenalty));
    }
    if (input.autoCompleted) {
      modifiers.add(const XpModifier(XpModifierKind.autoComplete, -EconomyConfig.xpAutocompletePenalty));
    }

    var m = 1.0;
    for (final modifier in modifiers) {
      m += modifier.value;
    }
    final multiplier = math.max(EconomyConfig.xpMinMultiplier, m);

    return XpResult(
      difficulty: input.difficulty,
      base: base,
      multiplier: multiplier,
      total: _roundHalfToEven(base * multiplier),
      modifiers: List.unmodifiable(modifiers),
    );
  }

  /// Rounds halves to the nearest even number, like the Python `round()` used
  /// by `tools/economy/economy_model.py`, so the game and the model agree on
  /// every value (Dart's own `round()` rounds halves away from zero and would
  /// turn the model's 142 into 143 for a one-error expert game).
  static int _roundHalfToEven(double value) {
    final floor = value.floorToDouble();
    final diff = value - floor;
    final f = floor.toInt();
    if (diff < 0.5) return f;
    if (diff > 0.5) return f + 1;
    return f.isEven ? f : f + 1;
  }
}
