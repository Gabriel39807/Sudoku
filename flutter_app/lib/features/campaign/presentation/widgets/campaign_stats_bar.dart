import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../game/presentation/widgets/game_hud.dart';

import '../../../game/domain/session_stats.dart';
import '../../../../l10n/l10n.dart';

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
      GameStat( context.l10n.campaignCeldas, '${stats.remainingCells}', color: CandyColors.purple),
      GameStat( context.l10n.campaignErrores2, mistakes, color: lastChance ? CandyColors.red : CandyColors.blue),
      if (stats.currentCombo > 1)
        GameStat( context.l10n.campaignCombo, 'x${stats.currentCombo}', color: CandyColors.orange),
      GameStat( context.l10n.campaignPrecision, '${(stats.accuracy * 100).toStringAsFixed(0)}%', color: CandyColors.green),
    ]);
  }
}
