import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../game/presentation/widgets/game_hud.dart';

import '../../../game/domain/session_stats.dart';

/// Pills under the header of a campaign level: cells left, mistakes against the
/// limit of the level, combo and accuracy.
class CampaignStatsBar extends StatelessWidget {
  final SessionStats stats;

  /// Mistakes after which the level is lost; null when the level has no limit.
  final int? maxMistakes;

  const CampaignStatsBar({super.key, required this.stats, required this.maxMistakes});

  @override
  Widget build(BuildContext context) {
    final limit = maxMistakes;
    final mistakes = limit == null ? '✕ ${stats.errors}' : '✕ ${stats.errors}/$limit';
    // The last mistake is the defeat: warn when only that one is left.
    final lastChance = limit != null && stats.errors >= limit - 1;
    return GameStatsRow([
      GameStat('CELDAS', '${stats.remainingCells}', color: CandyColors.purple),
      GameStat('ERRORES', mistakes, color: lastChance ? CandyColors.red : CandyColors.blue),
      if (stats.currentCombo > 1)
        GameStat('COMBO', 'x${stats.currentCombo}', color: CandyColors.orange),
      GameStat('PRECISIÓN', '${(stats.accuracy * 100).toStringAsFixed(0)}%', color: CandyColors.green),
    ]);
  }
}
