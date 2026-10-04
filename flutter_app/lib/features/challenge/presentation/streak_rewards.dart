import 'package:flutter/material.dart';
import '../../economy/domain/economy_config.dart';
import '../domain/streak_milestone_grant.dart';
import '../domain/streak_progress.dart';
import '../domain/streak_tier.dart';
import 'streak_reward_pill.dart';

/// The six milestones of the daily streak, exactly as they are paid
/// ([EconomyConfig.dailyStreakMilestones]): reached ones are marked as claimed,
/// the next one shows how many days are left.
class StreakRewards extends StatefulWidget {
  /// The streak the player really has (not the stale stored number).
  final int currentStreak;
  final StreakTier currentTier;

  const StreakRewards({
    super.key,
    required this.currentStreak,
    required this.currentTier,
  });

  @override
  State<StreakRewards> createState() => _StreakRewardsState();
}

class _StreakRewardsState extends State<StreakRewards>
    with SingleTickerProviderStateMixin {
  late AnimationController _highlightCtrl;

  @override
  void initState() {
    super.initState();
    _highlightCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _highlightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = StreakProgress.of(widget.currentStreak);
    return AnimatedBuilder(
      animation: _highlightCtrl,
      builder: (_, _) {
        final pulse = _highlightCtrl.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 6),
              child: Text(
                'RECOMPENSAS DE LA RACHA DIARIA',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ),
            for (final milestone in EconomyConfig.dailyStreakMilestones)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _MilestoneCard(
                  milestone: milestone,
                  status: progress.statusOf(milestone),
                  daysLeft: milestone.days - widget.currentStreak,
                  pulse: pulse,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final DailyStreakMilestone milestone;
  final MilestoneStatus status;
  final int daysLeft;
  final double pulse;

  const _MilestoneCard({
    required this.milestone,
    required this.status,
    required this.daysLeft,
    required this.pulse,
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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(
        color: _claimed
            ? accent.withValues(alpha: 0.07)
            : _next
                ? accent.withValues(alpha: 0.10 + pulse * 0.05)
                : Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _claimed
              ? accent.withValues(alpha: 0.25)
              : _next
                  ? accent.withValues(alpha: 0.45 + pulse * 0.25)
                  : Colors.white.withValues(alpha: 0.05),
          width: _next ? 1.5 : 1,
        ),
        boxShadow: _next
            ? [
                BoxShadow(
                  color: glow.withValues(alpha: 0.14 + pulse * 0.10),
                  blurRadius: 10 + pulse * 5,
                  spreadRadius: 0.5,
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Badge(claimed: _claimed, next: _next, accent: accent, glow: glow, pulse: pulse),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${milestone.days} días',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: _claimed || _next ? accent : Colors.white38,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final item in items)
                      StreakRewardPill(item: item, dimmed: !_claimed && !_next, fontSize: 10.5),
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
  final double pulse;

  const _Badge({
    required this.claimed,
    required this.next,
    required this.accent,
    required this.glow,
    required this.pulse,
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
                ? accent.withValues(alpha: 0.14 + pulse * 0.06)
                : Colors.white.withValues(alpha: 0.03),
        border: Border.all(
          color: claimed || next ? accent.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.06),
        ),
        boxShadow: claimed || next
            ? [BoxShadow(color: glow.withValues(alpha: 0.2 + (next ? pulse * 0.12 : 0)), blurRadius: 8)]
            : null,
      ),
      child: Center(
        child: claimed
            ? Icon(Icons.check_rounded, size: 20, color: accent)
            : next
                ? const Text('🔥', style: TextStyle(fontSize: 16))
                : const Icon(Icons.lock_rounded, size: 15, color: Colors.white24),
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
      return _tag('RECLAMADO', accent, filled: true);
    }
    if (next) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _tag('PRÓXIMO', accent, filled: false),
          const SizedBox(height: 3),
          Text(
            daysLeft == 1 ? 'Falta 1 día' : 'Faltan $daysLeft días',
            style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.55)),
          ),
        ],
      );
    }
    return Text(
      'En $daysLeft d',
      style: const TextStyle(fontSize: 9, color: Colors.white24),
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
        style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 1, color: color),
      ),
    );
  }
}
