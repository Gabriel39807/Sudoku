import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../ui/currency/currency_assets.dart';
import '../../../../../ui/currency/currency_type.dart';
import '../../../../progression/domain/player_level.dart';
import '../../../../../l10n/l10n.dart';

class RewardCards extends StatelessWidget {
  final int gems;
  final int tokens;
  final int xp;
  const RewardCards({super.key, required this.gems, required this.tokens, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: RewardCard(
          icon: CurrencyAssets.iconFor(CurrencyType.gems),
          amount: gems,
          label: context.l10n.campaignGemas,
          color: CurrencyAssets.colorFor(CurrencyType.gems),
          delay: 200,
        )),
        const SizedBox(width: 8),
        Expanded(child: RewardCard(
          icon: CurrencyAssets.iconFor(CurrencyType.tokens),
          amount: tokens,
          label: context.l10n.campaignFichas,
          color: CurrencyAssets.colorFor(CurrencyType.tokens),
          delay: 300,
        )),
        const SizedBox(width: 8),
        Expanded(child: RewardCard(
          icon: Icons.auto_awesome,
          amount: xp,
          label: context.l10n.campaignXp,
          color: Colors.amber,
          delay: 400,
        )),
      ],
    );
  }
}

class RewardCard extends StatelessWidget {
  final IconData icon;
  final int amount;
  final String label;
  final Color color;
  final int delay;

  const RewardCard({super.key, 
    required this.icon,
    required this.amount,
    required this.label,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('+$amount',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    ).animate().fade(delay: delay.ms, duration: 400.ms).slideY(begin: 0.3, delay: delay.ms, duration: 400.ms, curve: Curves.easeOutCubic);
  }
}

// ── XP BAR ───────────────────────────────────────────────────────────────────

class XpBar extends StatelessWidget {
  final PlayerLevel playerLevel;
  final int xpEarned;
  const XpBar({super.key, required this.playerLevel, required this.xpEarned});

  @override
  Widget build(BuildContext context) {
    if (xpEarned <= 0) return const SizedBox.shrink();
    final pct = (playerLevel.progress * 100).round();
    final remaining = playerLevel.xpForNext - playerLevel.currentXp;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(context.l10n.campaignNivel(playerLevel.level),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
              const Spacer(),
              Text(context.l10n.campaignXp2(xpEarned),
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: playerLevel.progress),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 12,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
              ),
            ),
          ),
          if (remaining > 0) ...[
            const SizedBox(height: 6),
            Text(context.l10n.campaignXpParaNivel(pct, remaining, playerLevel.level + 1),
                style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85))),
          ],
        ],
      ),
    ).animate().fade(delay: 500.ms, duration: 400.ms).slideY(begin: 0.2, delay: 500.ms, duration: 400.ms);
  }
}
