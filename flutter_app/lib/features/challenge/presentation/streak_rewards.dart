import 'package:flutter/material.dart';
import '../domain/streak_tier.dart';

class _StreakReward {
  final int days;
  final String icon;
  final String label;
  final String desc;
  const _StreakReward({
    required this.days,
    required this.icon,
    required this.label,
    required this.desc,
  });
}

const _rewards = [
  _StreakReward(days: 3, icon: '🔥', label: 'Racha activa', desc: 'Desbloquea bonus de GEMS'),
  _StreakReward(days: 7, icon: '⭐', label: '+5% GEMS', desc: 'Multiplicador de recompensas'),
  _StreakReward(days: 14, icon: '💎', label: '+10% XP', desc: 'Ganas más experiencia'),
  _StreakReward(days: 30, icon: '🎡', label: 'Giro extra', desc: 'Un giro de ruleta adicional'),
  _StreakReward(days: 60, icon: '🏆', label: 'Racha élite', desc: 'Cofre especial de recompensas'),
  _StreakReward(days: 100, icon: '👑', label: 'Leyenda', desc: '¡Marco legendario exclusivo!'),
];

class StreakRewards extends StatefulWidget {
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
                'RECOMPENSAS',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ),
            ..._rewards.asMap().entries.map((entry) {
              final i = entry.key;
              final reward = entry.value;
              final unlocked = widget.currentStreak >= reward.days;
              final isCurrent = unlocked &&
                  (i == _rewards.length - 1 || widget.currentStreak < _rewards[i + 1].days);

              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: _RewardCard(
                  reward: reward,
                  unlocked: unlocked,
                  isCurrent: isCurrent,
                  tier: widget.currentTier,
                  pulse: pulse,
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _RewardCard extends StatelessWidget {
  final _StreakReward reward;
  final bool unlocked;
  final bool isCurrent;
  final StreakTier tier;
  final double pulse;

  const _RewardCard({
    required this.reward,
    required this.unlocked,
    required this.isCurrent,
    required this.tier,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: unlocked
            ? tier.flameColor.withValues(alpha: isCurrent ? 0.1 + pulse * 0.05 : 0.06)
            : Colors.white.withValues(alpha: 0.015),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked
              ? tier.accentColor.withValues(
                  alpha: isCurrent ? 0.35 + pulse * 0.2 : 0.15,
                )
              : Colors.white.withValues(alpha: 0.04),
          width: isCurrent ? 1.5 : 1,
        ),
        boxShadow: isCurrent && unlocked
            ? [
                BoxShadow(
                  color: tier.glowColor.withValues(alpha: 0.12 + pulse * 0.08),
                  blurRadius: 8 + pulse * 4,
                  spreadRadius: 0.5 + pulse * 0.5,
                ),
              ]
            : (unlocked
                ? [
                    BoxShadow(
                      color: tier.flameColor.withValues(alpha: 0.04),
                      blurRadius: 4,
                      spreadRadius: 0.5,
                    ),
                  ]
                : null),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked
                  ? tier.flameColor.withValues(
                      alpha: isCurrent ? 0.18 + pulse * 0.08 : 0.12,
                    )
                  : Colors.white.withValues(alpha: 0.03),
              border: Border.all(
                color: unlocked
                    ? tier.accentColor.withValues(
                        alpha: isCurrent ? 0.25 + pulse * 0.15 : 0.15,
                      )
                    : Colors.white.withValues(alpha: 0.05),
              ),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: tier.glowColor.withValues(alpha: 0.15 + pulse * 0.1),
                        blurRadius: 6 + pulse * 3,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                unlocked ? reward.icon : '🔒',
                style: TextStyle(
                  fontSize: unlocked ? 16 : 12,
                  color: unlocked ? null : Colors.white24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: unlocked ? Colors.white : Colors.white38,
                  ),
                ),
                Text(
                  reward.desc,
                  style: TextStyle(
                    fontSize: 10,
                    color: unlocked ? Colors.white54 : Colors.white24,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: unlocked
                  ? tier.flameColor.withValues(alpha: isCurrent ? 0.15 + pulse * 0.05 : 0.10)
                  : Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '${reward.days}d',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: unlocked ? tier.textColor : Colors.white24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
