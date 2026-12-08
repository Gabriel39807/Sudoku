import '../../economy/domain/economy_config.dart';
import 'campaign_level.dart';
import 'campaign_star_rules.dart';
import '../../../l10n/catalog/catalog.dart';

/// The mechanics a boss level adds on top of the rules every campaign level
/// has (see `CampaignLevelRules`). Pure data derived from the boss type and the
/// level, so a restored game gets the same rules again.
///
/// A null limit means "the level decides" (the boss adds nothing).
class BossRules {
  final BossType type;

  /// Countdown in seconds; running out of time is a defeat.
  final int? timeLimitSeconds;

  /// Mistakes after which the game is lost (1 = the first mistake is fatal).
  final int? maxMistakes;

  final bool allowHints;
  final bool allowNotes;
  final bool allowAdvancedNotes;

  /// Hides the values the player placed outside the selected cell's row,
  /// column and block (see `FogRule`).
  final bool fog;

  const BossRules({
    required this.type,
    this.timeLimitSeconds,
    this.maxMistakes,
    this.allowHints = true,
    this.allowNotes = true,
    this.allowAdvancedNotes = true,
    this.fog = false,
  });

  /// The rules of the boss at [level], or null when it is not a boss level.
  static BossRules? forLevel(int level) {
    final type = CampaignStage.fromLevel(level).bossTypeForLevel(level);
    return type == null ? null : forType(type, level: level);
  }

  static BossRules forType(BossType type, {required int level}) {
    final par = CampaignStarRules.parSeconds(level);
    int fractionOfPar(double f) => (par * f).round();
    return switch (type) {
      BossType.perfect => const BossRules(
          type: BossType.perfect,
          maxMistakes: EconomyConfig.bossPerfectMaxMistakes,
        ),
      BossType.timeAttack => BossRules(
          type: BossType.timeAttack,
          timeLimitSeconds: fractionOfPar(EconomyConfig.bossTimeAttackParFraction),
        ),
      BossType.noHelp => const BossRules(
          type: BossType.noHelp,
          allowHints: false,
          allowNotes: false,
          allowAdvancedNotes: false,
        ),
      BossType.fog => const BossRules(type: BossType.fog, fog: true),
      BossType.mixed => BossRules(
          type: BossType.mixed,
          timeLimitSeconds: fractionOfPar(EconomyConfig.bossMixedParFraction),
          maxMistakes: EconomyConfig.bossMixedMaxMistakes,
          allowHints: false,
          allowNotes: false,
          allowAdvancedNotes: false,
          fog: CampaignStage.fromLevel(level).datasetStage >= EconomyConfig.bossFogFromWorld,
        ),
    };
  }

  /// The mechanics in player-visible Spanish, one line each (boss intro).
  List<String> get summaryLines => [
        if (maxMistakes == 1)
          tr('1 error = derrota')
        else if (maxMistakes != null)
          trf('Máximo {count} {unit}: el siguiente es la derrota', {'count': maxMistakes! - 1, 'unit': tr(maxMistakes! - 1 == 1 ? 'error' : 'errores')}),
        if (timeLimitSeconds != null) trf('Tiempo límite: {time}', {'time': _clock(timeLimitSeconds!)}),
        if (!allowHints) tr('Sin pistas'),
        if (!allowNotes) tr('Sin notas ni notas avanzadas'),
        if (fog) tr('Niebla: solo ves tus números en la fila, columna y bloque de la celda elegida'),
      ];

  static String _clock(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
