import '../../economy/domain/consumable_type.dart';
import '../../economy/domain/economy_config.dart';
import 'wheel_reward.dart';
import '../../../l10n/catalog/catalog.dart';

/// What actually happened when a wheel prize was claimed.
///
/// A prize can differ from what the segment shows in two ways, and the player
/// must be told about both: a pending x2 doubled it, or the inventory was full
/// and part of it was paid back in tokens.
class WheelClaim {
  final WheelReward reward;

  /// 2 when a pending x2 doubled the prize, otherwise 1.
  final int multiplier;

  /// Units the prize was worth after the multiplier (what the player should get).
  final int desired;

  /// Units really delivered: tokens, gems, items or spins. For hints and notes
  /// it can be lower than [desired] when the inventory is full.
  final int granted;

  /// Tokens paid back for items that did not fit in the inventory.
  final int compensationTokens;

  /// This claim armed a x2 for the next spin.
  final bool armedDouble;

  /// A x2 was already pending and this prize could not use it (try again, or
  /// another x2), so it stays pending.
  final bool keepsDouble;

  const WheelClaim({
    required this.reward,
    required this.multiplier,
    required this.desired,
    required this.granted,
    this.compensationTokens = 0,
    this.armedDouble = false,
    this.keepsDouble = false,
  });

  bool get doubled => multiplier > 1;

  /// A x2 is still pending after this claim.
  bool get doublePendingAfter => armedDouble || keepsDouble;

  /// Tokens paid back for [units] items of [type] that did not fit, at the
  /// token price the shop charges for that item. Zero for items without a
  /// token price (the wheel only gives hints and advanced notes).
  static int compensationTokensFor(ConsumableType type, int units) {
    if (units <= 0) return 0;
    final price = switch (type) {
      ConsumableType.hint => EconomyConfig.hintTokenCost,
      ConsumableType.advancedNote => EconomyConfig.advancedNoteTokenCost,
      _ => 0,
    };
    return units * price;
  }

  /// Spanish text for anything the player might not expect, or null when the
  /// prize was given as shown.
  String? get notice {
    final parts = <String>[];
    if (doubled) parts.add(tr('¡Premio x2 aplicado!'));
    final type = reward.consumable;
    if (type != null && compensationTokens > 0) {
      final name = type.pluralLabel.toLowerCase();
      parts.add(granted == 0
          ? trf('Tu inventario de {name} está lleno.', {'name': name})
          : trf('Solo cupieron {granted} de {desired} {name}.', {'granted': granted, 'desired': desired, 'name': name}));
      parts.add('Recibes +$compensationTokens tokens a cambio.');
    }
    if (armedDouble) parts.add(tr('¡Tu próximo premio se duplicará!'));
    if (keepsDouble) parts.add(tr('Tu premio x2 sigue activo para el próximo giro.'));
    return parts.isEmpty ? null : parts.join(' ');
  }
}
