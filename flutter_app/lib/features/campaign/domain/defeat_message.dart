import '../../game/domain/defeat_reason.dart';
import 'boss_rules.dart';
import 'campaign_level.dart';

/// The text of the defeat card of a campaign level: a title and a line that
/// says why the level was lost.
class DefeatMessage {
  final String title;
  final String subtitle;

  const DefeatMessage(this.title, this.subtitle);

  static DefeatMessage forLevel(int level, DefeatReason? reason) {
    final stage = CampaignStage.fromLevel(level);
    final bossType = stage.bossTypeForLevel(level);
    if (reason == DefeatReason.timeUp) {
      return DefeatMessage('SE ACABÓ EL TIEMPO', 'Nivel $level · Inténtalo de nuevo, más rápido');
    }
    if (bossType != null) {
      final limit = BossRules.forLevel(level)?.maxMistakes;
      final why = switch (limit) {
        1 => 'Un solo error y caes.',
        final n? => 'Llegaste a $n errores.',
        null => 'Demasiados errores.',
      };
      return DefeatMessage('EL JEFE TE DERROTÓ', 'Nivel $level · $why Reintenta para vencerlo');
    }
    return DefeatMessage('INTÉNTALO DE NUEVO', 'Nivel $level · Demasiados errores, reintenta para avanzar');
  }
}
