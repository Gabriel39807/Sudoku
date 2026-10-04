import 'package:flutter/material.dart';
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../domain/streak_milestone_grant.dart';

/// Icon and color of one kind of daily-streak reward.
({IconData icon, Color color}) streakRewardStyle(StreakRewardKind kind) => switch (kind) {
      StreakRewardKind.tokens => (
          icon: CurrencyAssets.iconFor(CurrencyType.tokens),
          color: CurrencyAssets.colorFor(CurrencyType.tokens),
        ),
      StreakRewardKind.gems => (
          icon: CurrencyAssets.iconFor(CurrencyType.gems),
          color: CurrencyAssets.colorFor(CurrencyType.gems),
        ),
      StreakRewardKind.shield => (icon: Icons.shield, color: const Color(0xFFE91E63)),
      StreakRewardKind.wheelSpin => (icon: Icons.casino, color: const Color(0xFFFFB300)),
      StreakRewardKind.chest => (icon: Icons.inventory_2, color: const Color(0xFFB388FF)),
      StreakRewardKind.frame => (icon: Icons.workspace_premium, color: const Color(0xFFFFD700)),
      StreakRewardKind.gemBonus => (icon: Icons.trending_up, color: const Color(0xFF69F0AE)),
      StreakRewardKind.xpBonus => (icon: Icons.trending_up, color: const Color(0xFF69F0AE)),
    };

/// A small rounded chip with the icon and the text of one streak reward.
class StreakRewardPill extends StatelessWidget {
  final StreakRewardItem item;
  final bool dimmed;
  final double fontSize;

  const StreakRewardPill({
    super.key,
    required this.item,
    this.dimmed = false,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    final style = streakRewardStyle(item.kind);
    final color = dimmed ? Colors.white30 : style.color;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.7, vertical: fontSize * 0.35),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dimmed ? 0.05 : 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: dimmed ? 0.08 : 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: fontSize + 3, color: color),
          SizedBox(width: fontSize * 0.4),
          Flexible(
            child: Text(
              item.text,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: dimmed ? Colors.white38 : Colors.white.withValues(alpha: 0.92),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
