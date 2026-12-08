import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_events.dart';
import '../../../core/audio/audio_service.dart';
import '../domain/streak_milestone_grant.dart';
import '../domain/streak_tier.dart';
import 'streak_reward_pill.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/candy.dart';

/// Full-screen celebration of a daily-streak milestone: the flame, the day and
/// exactly what was paid. The rewards are already in the wallet when this is
/// shown, so the only action is to close it.
class StreakMilestoneCelebration extends ConsumerStatefulWidget {
  final StreakMilestoneGrant grant;
  final VoidCallback onClose;

  const StreakMilestoneCelebration({
    super.key,
    required this.grant,
    required this.onClose,
  });

  @override
  ConsumerState<StreakMilestoneCelebration> createState() => _StreakMilestoneCelebrationState();
}

class _StreakMilestoneCelebrationState extends ConsumerState<StreakMilestoneCelebration>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti;
  late final AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2))..play();
    _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(audioServiceProvider).play(AudioEvent.streakReward));
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grant = widget.grant;
    final tier = StreakTier.forStreak(grant.days);
    final items = grant.items;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Material(
      color: Colors.black.withValues(alpha: 0.78),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 380, maxHeight: maxHeight),
                child: AnimatedBuilder(
                  animation: _glow,
                  builder: (_, child) => DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: tier.glowColor.withValues(alpha: 0.25 + _glow.value * 0.2),
                          blurRadius: 36 + _glow.value * 16,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: child,
                  ),
                  child: CandyPanel(
                    accent: tier.flameColor,
                    radius: 28,
                    padding: EdgeInsets.zero,
                    child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Flame(tier: tier, glow: _glow),
                        const SizedBox(height: 10),
                        Text(context.l10n.challengeHitoDeLaRacha,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            color: CandyColors.gold,
                            shadows: candyTextShadow,
                          ),
                        ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CandyBanner(context.l10n.challengeRachaDeDias(grant.days),
                              color: tier.flameColor, fontSize: 24),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 400.ms)
                            .scale(begin: const Offset(0.6, 0.6), duration: 500.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 12),
                        Text(context.l10n.challengeRecibiste,
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ).animate().fadeIn(delay: 450.ms, duration: 300.ms),
                        const SizedBox(height: 14),
                        for (var i = 0; i < items.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _RewardRow(item: items[i])
                                .animate()
                                .fadeIn(delay: (500 + i * 140).ms, duration: 350.ms)
                                .slideX(begin: 0.15, end: 0, delay: (500 + i * 140).ms, duration: 350.ms, curve: Curves.easeOutCubic),
                          ),
                        const SizedBox(height: 14),
                        CandyButton(
                          label: context.l10n.challengeGenial,
                          expand: true,
                          height: 58,
                          fontSize: 20,
                          onPressed: widget.onClose,
                        ).animate().fadeIn(delay: (600 + items.length * 140).ms, duration: 300.ms),
                      ],
                    ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirection: math.pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 14,
              maxBlastForce: 22,
              minBlastForce: 6,
              gravity: 0.25,
              colors: [tier.flameColor, tier.glowColor, tier.accentColor, Colors.white],
            ),
          ),
        ],
      ),
    );
  }
}

class _Flame extends StatelessWidget {
  final StreakTier tier;
  final Animation<double> glow;

  const _Flame({required this.tier, required this.glow});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: glow,
      builder: (_, _) => SizedBox(
        width: 110,
        height: 110,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: tier.glowColor.withValues(alpha: 0.35 + glow.value * 0.25),
                    blurRadius: 40 + glow.value * 14,
                    spreadRadius: 8,
                  ),
                ],
              ),
            ),
            Transform.scale(
              scale: 1.0 + glow.value * 0.06,
              child: Text('🔥', style: TextStyle(fontSize: 64 * tier.flameScale)),
            ),
          ],
        ),
      ),
    ).animate().scale(begin: const Offset(0.2, 0.2), duration: 650.ms, curve: Curves.elasticOut);
  }
}

class _RewardRow extends StatelessWidget {
  final StreakRewardItem item;

  const _RewardRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final style = streakRewardStyle(item.kind);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [style.color, CandyColors.darken(style.color, 0.4)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Icon(style.icon, size: 18, color: CandyColors.darken(style.color, 0.15)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
