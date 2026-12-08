import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../domain/adventure_content.dart';
import '../../domain/boss_rules.dart';
import '../../domain/campaign_level.dart';
import '../../domain/campaign_reward_calculator.dart';
import '../../../../l10n/l10n.dart';

/// Full-screen introduction shown before a boss level: who the boss is, what
/// its mechanic changes and what winning pays. The clock does not run until the
/// player taps COMENZAR.
class BossIntro extends StatelessWidget {
  final int level;
  final BossRules rules;
  final BossType type;
  final double multiplier;
  final VoidCallback onStart;

  const BossIntro({
    super.key,
    required this.level,
    required this.rules,
    required this.type,
    required this.multiplier,
    required this.onStart,
  });

  /// `x2` for whole multipliers, `x1.5` otherwise.
  static String multiplierLabel(double m) => m == m.roundToDouble() ? 'x${m.round()}' : 'x$m';

  @override
  Widget build(BuildContext context) {
    final identity = BossIdentity.forBossType(type);
    final reward = CampaignRewardCalculator.maxFor(level);
    return Material(
      color: Colors.black.withValues(alpha: 0.92),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2A0A0A), Color(0xFF1A0A2E)],
                  ),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.4), width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.deepOrange.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: 4),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.whatshot, size: 48, color: Colors.orange.shade400)
                        .animate()
                        .shake(duration: 700.ms)
                        .scale(begin: const Offset(0.4, 0.4), curve: Curves.easeOutBack),
                    const SizedBox(height: 8),
                    Text(context.l10n.campaignJefeNivel(level),
                        style: const TextStyle(fontSize: 11, letterSpacing: 3, color: Colors.white54)),
                    const SizedBox(height: 6),
                    Text(identity.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.amber))
                        .animate()
                        .fade(delay: 200.ms, duration: 400.ms),
                    const SizedBox(height: 4),
                    _TypeChip(label: type.label),
                    const SizedBox(height: 14),
                    Text(identity.introQuote,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.white70))
                        .animate()
                        .fade(delay: 400.ms, duration: 500.ms),
                    const SizedBox(height: 18),
                    Text(context.l10n.campaignReglasDelCombate,
                        style: TextStyle(
                            fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.white38)),
                    const SizedBox(height: 8),
                    for (final line in rules.summaryLines) _RuleRow(text: line),
                    const SizedBox(height: 16),
                    _RewardRow(multiplier: multiplier, xp: reward.xp, tokens: reward.tokens, gems: reward.gems),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onStart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(context.l10n.campaignComenzar,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ),
                    ).animate().fade(delay: 600.ms, duration: 400.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  const _TypeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.deepOrange.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.deepOrange.withValues(alpha: 0.5)),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.orangeAccent)),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String text;
  const _RuleRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orangeAccent),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: Colors.white))),
        ],
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  final double multiplier;
  final int xp;
  final int tokens;
  final int gems;
  const _RewardRow({required this.multiplier, required this.xp, required this.tokens, required this.gems});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(context.l10n.campaignRecompensa(BossIntro.multiplierLabel(multiplier)),
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.amber)),
          const SizedBox(height: 4),
          Text(context.l10n.campaignHastaXpFichasGemas(xp, tokens, gems),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }
}
