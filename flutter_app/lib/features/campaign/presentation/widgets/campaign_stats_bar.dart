import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _pill('◻ ${stats.remainingCells}'),
          _pill(mistakes, color: lastChance ? Colors.redAccent : null),
          if (stats.currentCombo > 1) _pill('🔥 x${stats.currentCombo}', color: Colors.orangeAccent),
          _pill('🎯 ${(stats.accuracy * 100).toStringAsFixed(0)}%'),
        ].map((w) => w.animate().fade(duration: 300.ms)).toList(),
      ),
    );
  }

  Widget _pill(String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.white).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color ?? Colors.white70)),
    );
  }
}
