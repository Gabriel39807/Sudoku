import 'package:flutter/material.dart';
import '../../economy/domain/economy_config.dart';
import '../domain/streak_milestone_grant.dart';
import '../domain/streak_progress.dart';
import '../domain/streak_tier.dart';
import 'streak_reward_pill.dart';
import '../../../l10n/l10n.dart';

/// The six milestones of the daily streak, exactly as they are paid
/// ([EconomyConfig.dailyStreakMilestones]): reached ones are marked as claimed,
/// the next one shows how many days are left.
class StreakRewards extends StatelessWidget {
  /// The streak the player really has (not the stale stored number).
  final int currentStreak;
  final StreakTier currentTier;

  const StreakRewards({
    super.key,
    required this.currentStreak,
    required this.currentTier,
  });

  @override
  Widget build(BuildContext context) {
    final progress = StreakProgress.of(currentStreak);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(context.l10n.challengeRecompensasDeLaRacha,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ),
        for (final milestone in EconomyConfig.dailyStreakMilestones)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _MilestoneCard(
              milestone: milestone,
              status: progress.statusOf(milestone),
              daysLeft: milestone.days - currentStreak,
            ),
          ),
      ],
    );
  }
}

/// Makes the badge of the next milestone beat. Only scales a cached layer.
class _Beat extends StatefulWidget {
  final Widget child;
  const _Beat({required this.child});

  @override
  State<_Beat> createState() => _BeatState();
}

class _BeatState extends State<_Beat> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.08).animate(_ctrl),
          child: widget.child,
        ),
      );
}

class _MilestoneCard extends StatelessWidget {
  final DailyStreakMilestone milestone;
  final MilestoneStatus status;
  final int daysLeft;

  const _MilestoneCard({
    required this.milestone,
    required this.status,
    required this.daysLeft,
  });

  bool get _claimed => status == MilestoneStatus.claimed;
  bool get _next => status == MilestoneStatus.next;

  @override
  Widget build(BuildContext context) {
    // The color of the flame the player has when reaching this milestone.
    final tier = StreakTier.forStreak(milestone.days);
    final accent = tier.accentColor;
    final glow = tier.glowColor;
    final items = [...milestone.rewardItems, ...milestone.bonusItems];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(
        color: _claimed
            ? Color.alphaBlend(accent.withValues(alpha: 0.3), const Color(0x99200A52))
            : _next
                ? Color.alphaBlend(accent.withValues(alpha: 0.25), const Color(0x99200A52))
                : const Color(0x80200A52),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _claimed
              ? accent.withValues(alpha: 0.25)
              : _next
                  ? accent.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.05),
          width: _next ? 1.5 : 1,
        ),
        boxShadow: _next
            ? [
                BoxShadow(
                  color: glow.withValues(alpha: 0.2),
                  blurRadius: 12,
                  spreadRadius: 0.5,
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_next)
            _Beat(child: _Badge(claimed: _claimed, next: _next, accent: accent, glow: glow))
          else
            _Badge(claimed: _claimed, next: _next, accent: accent, glow: glow),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.challengeDias(milestone.days),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: _claimed || _next ? accent : Colors.white70,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final item in items)
                      StreakRewardPill(item: item, dimmed: !_claimed && !_next, fontSize: 13),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusTag(claimed: _claimed, next: _next, daysLeft: daysLeft, accent: accent),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final bool claimed;
  final bool next;
  final Color accent;
  final Color glow;

  const _Badge({
    required this.claimed,
    required this.next,
    required this.accent,
    required this.glow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: claimed
            ? accent.withValues(alpha: 0.2)
            : next
                ? accent.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.03),
        border: Border.all(
          color: claimed || next ? accent.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.06),
        ),
        boxShadow: claimed || next
            ? [BoxShadow(color: glow.withValues(alpha: next ? 0.3 : 0.2), blurRadius: 8)]
            : null,
      ),
      child: Center(
        child: claimed
            ? Icon(Icons.check_rounded, size: 20, color: accent)
            : next
                ? const Text('🔥', style: TextStyle(fontSize: 16))
                : const Icon(Icons.lock_rounded, size: 15, color: Colors.white70),
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  final bool claimed;
  final bool next;
  final int daysLeft;
  final Color accent;

  const _StatusTag({
    required this.claimed,
    required this.next,
    required this.daysLeft,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    if (claimed) {
      return _tag( context.l10n.challengeReclamado, accent, filled: true);
    }
    if (next) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _tag( context.l10n.campaignProximo, accent, filled: false),
          const SizedBox(height: 3),
          Text(
            daysLeft == 1 ? context.l10n.challengeFalta1Dia : context.l10n.challengeFaltanDias(daysLeft),
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.92)),
          ),
        ],
      );
    }
    return Text(context.l10n.challengeEnD(daysLeft),
      style: const TextStyle(fontSize: 12, color: Colors.white70),
    );
  }

  Widget _tag(String label, Color color, {required bool filled}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: filled ? 0.16 : 0.0),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: filled ? 0.35 : 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1, color: color),
      ),
    );
  }
}
