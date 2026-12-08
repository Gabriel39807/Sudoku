import 'package:flutter/material.dart';
import '../domain/streak_milestone_grant.dart';
import '../domain/streak_progress.dart';
import '../domain/streak_tier.dart';
import 'streak_reward_pill.dart';
import '../../../l10n/l10n.dart';

/// Progress toward the next milestone of the daily streak: the bar from the
/// last milestone reached to the next one, the days left and what it pays.
class StreakTimeline extends StatelessWidget {
  /// The streak the player really has (not the stale stored number).
  final int currentStreak;
  final StreakTier currentTier;

  const StreakTimeline({
    super.key,
    required this.currentStreak,
    required this.currentTier,
  });

  @override
  Widget build(BuildContext context) {
    final progress = StreakProgress.of(currentStreak);
    final next = progress.next;
    if (next == null) return _AllDone(tier: currentTier);

    final nextTier = StreakTier.forStreak(next.days);
    final items = [...next.rewardItems, ...next.bonusItems];
    final left = progress.daysToNext;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0x80200A52),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: nextTier.accentColor.withValues(alpha: 0.22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.challengeProximoHito,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
              const Spacer(),
              Text(
                left == 1 ? context.l10n.challengeFalta1Dia : context.l10n.challengeFaltanDias2(left),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: nextTier.textColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ProgressBar(progress: progress.fraction, tier: currentTier),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progress.previousDays > 0 ? context.l10n.challengeDias3(progress.previousDays) : context.l10n.challengeInicio,
                style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.92)),
              ),
              Text(context.l10n.challengeDias(next.days),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: nextTier.textColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final item in items) StreakRewardPill(item: item)],
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final StreakTier tier;

  const _ProgressBar({required this.progress, required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: Colors.white.withValues(alpha: 0.07),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (_, value, _) => FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(colors: [tier.flameColor, tier.glowColor, tier.accentColor]),
              boxShadow: [BoxShadow(color: tier.glowColor.withValues(alpha: 0.5), blurRadius: 6)],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllDone extends StatelessWidget {
  final StreakTier tier;

  const _AllDone({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: tier.flameColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tier.accentColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Text('👑', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(context.l10n.challengeCompletasteTodosLosHitos,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tier.textColor),
            ),
          ),
        ],
      ),
    );
  }
}
