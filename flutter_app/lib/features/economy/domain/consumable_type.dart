import 'economy_config.dart';
import '../../../l10n/catalog/catalog.dart';

/// Every consumable a player can hold in the wallet.
///
/// [cap] is the maximum stack size. Names are player-visible (Spanish).
enum ConsumableType {
  hint('Pista', 'Pistas', EconomyConfig.maxHints),
  advancedNote('Nota avanzada', 'Notas avanzadas', EconomyConfig.maxAdvancedNotes),
  streakShield('Protector de racha', 'Protectores de racha', EconomyConfig.maxStreakShields),
  errorCheck('Revisar errores', 'Revisiones de errores', EconomyConfig.maxErrorChecks),
  eagleEye('Ojo de águila', 'Ojos de águila', EconomyConfig.maxEagleEyes),
  errorShield('Escudo de error', 'Escudos de error', EconomyConfig.maxErrorShields),
  timeFreeze('Congelar tiempo', 'Congelaciones de tiempo', EconomyConfig.maxTimeFreezes),
  revive('Revivir', 'Revivir', EconomyConfig.maxRevives);

  final String _label;

  String get label => tr(_label);
  final String _pluralLabel;
  String get pluralLabel => tr(_pluralLabel);
  final int cap;

  /// False while the game gives the item no effect: the shop does not offer it.
  bool get isForSale => this != errorCheck && this != eagleEye;

  const ConsumableType(String label, String pluralLabel, this.cap) : _label = label, _pluralLabel = pluralLabel;
}
