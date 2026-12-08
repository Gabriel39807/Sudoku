import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../application/campaign_provider.dart';
import '../../../../../l10n/l10n.dart';

/// Shown on a replay: the best result the level has and, when this play paid
/// nothing, why the reward cards are empty.
class ReplayNote extends StatelessWidget {
  final CampaignResult result;

  const ReplayNote({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final showBest = result.bestStars > result.stars;
    final nothingPaid = result.paid.isEmpty;
    if (!showBest && !nothingPaid) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBest)
          Text(context.l10n.campaignMejor('★' * result.bestStars, '☆' * (3 - result.bestStars)),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amber),
          ),
        if (nothingPaid)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(context.l10n.campaignSinRecompensaNuevaSolo,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5)),
            ),
          ),
      ],
    ).animate().fade(delay: 450.ms, duration: 400.ms);
  }
}
