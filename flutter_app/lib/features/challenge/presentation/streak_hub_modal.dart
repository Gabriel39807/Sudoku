import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/streak_provider.dart';
import '../domain/streak_milestone_grant.dart';
import '../domain/streak_progress.dart';
import '../domain/streak_tier.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import 'streak_rewards.dart';
import 'streak_timeline.dart';

void showStreakHub(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => const _StreakPremiumModal(),
    useSafeArea: false,
  );
}

class _StreakPremiumModal extends ConsumerStatefulWidget {
  const _StreakPremiumModal();

  @override
  ConsumerState<_StreakPremiumModal> createState() => _StreakPremiumModalState();
}

class _StreakPremiumModalState extends ConsumerState<_StreakPremiumModal>
    with TickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late AnimationController _borderPulseCtrl;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _borderPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _borderPulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streak = ref.watch(streakProvider);
    // The stored number is only refreshed by a win: after missed days the player
    // really has the effective streak (0 once it is lost).
    final currentStreak = ref.watch(effectiveDailyStreakProvider);
    final bestStreak = streak.bestStreak;
    final today = ref.watch(streakClockProvider)();
    final completedToday = streak.completedOn(today);
    final progress = StreakProgress.of(currentStreak);
    final tier = StreakTier.forStreak(currentStreak);
    final nextTier = tier.next;
    final shields = ref.watch(walletProvider).streakShields;
    final cosmetics = ref.watch(cosmeticInventoryProvider);
    final bgPath = cosmetics.equippedAssetPath;

    final hasLife = currentStreak > 0;
    final isLost = !hasLife;
    final status = _StatusText.of(
      completedToday: completedToday,
      hasLife: hasLife,
      hadRun: streak.currentStreak > 0 && streak.lastDailyDate != null,
      missedDays: streak.missedDays(today),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: _PremiumCard(
        entryCtrl: _entryCtrl,
        borderPulseCtrl: _borderPulseCtrl,
        tier: tier,
        bgPath: bgPath,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildHeader(),
              _buildHeroSection(tier, currentStreak, hasLife, isLost, completedToday),
              const SizedBox(height: 6),
              _buildStreakNumber(tier, currentStreak, hasLife),
              const SizedBox(height: 6),
              _TierBadge(tier: tier, hasLife: hasLife),
              const SizedBox(height: 8),
              _AnimatedSection(
                entryCtrl: _entryCtrl,
                threshold: 0.30,
                child: _StatusLine(status: status),
              ),
              const SizedBox(height: 12),
              _StatsRow(
                currentStreak: currentStreak,
                bestStreak: bestStreak,
                tier: tier,
                nextTier: nextTier,
                shields: shields,
                entryCtrl: _entryCtrl,
              ),
              const SizedBox(height: 6),
              _ShieldRow(shields: shields, entryCtrl: _entryCtrl),
              const SizedBox(height: 12),
              _AnimatedSection(
                entryCtrl: _entryCtrl,
                threshold: 0.35,
                child: _ActiveBonuses(progress: progress),
              ),
              const SizedBox(height: 10),
              _AnimatedSection(
                entryCtrl: _entryCtrl,
                threshold: 0.40,
                child: StreakTimeline(
                  currentStreak: currentStreak,
                  currentTier: tier,
                ),
              ),
              const SizedBox(height: 10),
              _AnimatedSection(
                entryCtrl: _entryCtrl,
                threshold: 0.50,
                child: StreakRewards(
                  currentStreak: currentStreak,
                  currentTier: tier,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _entryCtrl,
      builder: (_, _) {
        final delay = (_entryCtrl.value - 0.10).clamp(0.0, 0.90) / 0.90;
        return Opacity(
          opacity: delay,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'RACHA DIARIA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 22, color: Colors.white54),
                  onPressed: () => Navigator.pop(context),
                  splashRadius: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroSection(StreakTier tier, int streak, bool hasLife, bool isLost, bool completedToday) {
    return AnimatedBuilder(
      animation: _entryCtrl,
      builder: (_, _) {
        final flameD = (_entryCtrl.value - 0.12).clamp(0.0, 0.88) / 0.88;
        return Opacity(
          opacity: flameD,
          child: Transform.scale(
            scale: 0.5 + flameD * 0.5,
            child: isLost
                ? SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.03),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                          ),
                        ),
                        const Text('🔥', style: TextStyle(fontSize: 28, color: Colors.white38)),
                      ],
                    ),
                  )
                : _HeroFlame(tier: tier, streak: streak, completedToday: completedToday),
          ),
        );
      },
    );
  }

  Widget _buildStreakNumber(StreakTier tier, int streak, bool hasLife) {
    return AnimatedBuilder(
      animation: _entryCtrl,
      builder: (_, _) {
        final delay = (_entryCtrl.value - 0.20).clamp(0.0, 0.80) / 0.80;
        return Opacity(
          opacity: delay,
          child: Transform.scale(
            scale: 0.3 + delay * 0.7,
            child: Column(
              children: [
                Text(
                  'DÍA $streak',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: hasLife ? tier.textColor : Colors.white24,
                    letterSpacing: -2,
                    height: 1.1,
                    shadows: hasLife
                        ? [
                            Shadow(color: tier.glowColor.withValues(alpha: 0.4), blurRadius: 25),
                            Shadow(color: tier.flameColor.withValues(alpha: 0.2), blurRadius: 50),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$streak día${streak == 1 ? '' : 's'} consecutivo${streak == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Premium Card ───────────────────────────────────────────────────────

class _PremiumCard extends StatelessWidget {
  final AnimationController entryCtrl;
  final AnimationController borderPulseCtrl;
  final StreakTier tier;
  final String? bgPath;
  final Widget child;

  const _PremiumCard({
    required this.entryCtrl,
    required this.borderPulseCtrl,
    required this.tier,
    required this.bgPath,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([entryCtrl, borderPulseCtrl]),
      builder: (_, _) {
        final entry = entryCtrl.value;
        final pulse = borderPulseCtrl.value;

        return Opacity(
          opacity: entry,
          child: Transform.scale(
            scale: 0.92 + entry * 0.08,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: tier.glowColor.withValues(alpha: 0.2 + pulse * 0.15),
                    blurRadius: 30 + pulse * 15,
                    spreadRadius: 2 + pulse * 3,
                  ),
                  BoxShadow(
                    color: tier.flameColor.withValues(alpha: 0.1 + pulse * 0.1),
                    blurRadius: 50 + pulse * 20,
                    spreadRadius: 4,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    _buildBackground(),
                    _buildBorderOverlay(pulse),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3D1A00),
            const Color(0xFF1A1A1A),
            const Color(0xFF2A0A0A),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.03),
              Colors.transparent,
              Colors.white.withValues(alpha: 0.015),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBorderOverlay(double pulse) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: tier.flameColor
                  .withValues(alpha: 0.3 + pulse * 0.2),
              width: 1.5,
            ),
          ),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: tier.glowColor
                    .withValues(alpha: 0.15 + pulse * 0.15),
                width: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Hero Flame ─────────────────────────────────────────────────────────

class _HeroFlame extends StatefulWidget {
  final StreakTier tier;
  final int streak;
  final bool completedToday;

  const _HeroFlame({
    required this.tier,
    required this.streak,
    this.completedToday = false,
  });

  @override
  State<_HeroFlame> createState() => _HeroFlameState();
}

class _HeroFlameState extends State<_HeroFlame>
    with TickerProviderStateMixin {
  late AnimationController _breathCtrl;
  late AnimationController _flickerCtrl;
  late AnimationController _auraCtrl;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _flickerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _auraCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    _flickerCtrl.dispose();
    _auraCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showGlow = widget.tier.min > 0 || widget.completedToday;

    return AnimatedBuilder(
      animation: Listenable.merge([_breathCtrl, _flickerCtrl, _auraCtrl]),
      builder: (_, _) {
        final breath = _breathCtrl.value;
        final flicker = _flickerCtrl.value;
        final aura = _auraCtrl.value;
        final glowOpacity = showGlow
            ? widget.tier.glowIntensity * (0.65 + breath * 0.35)
            : 0.0;

        return SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Rotating aura ring
              if (widget.tier.hasAura && showGlow)
                Positioned.fill(
                  child: Center(
                    child: Transform.rotate(
                      angle: aura * 2 * math.pi + flicker * 0.1,
                      child: Container(
                        width: 110 + breath * 8,
                        height: 110 + breath * 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.tier.accentColor.withValues(
                              alpha: 0.12 + 0.08 * math.sin(aura * 2 * math.pi),
                            ),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.tier.glowColor.withValues(
                                alpha: 0.08 * (0.5 + breath * 0.5),
                              ),
                              blurRadius: 40,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              // Glow layers
              if (showGlow)
                ..._buildGlow(glowOpacity, breath, flicker),
              // Flame + count
              Transform.scale(
                scale: 1.0 + breath * widget.tier.pulseSpeed * 0.025,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🔥', style: TextStyle(fontSize: 48 * widget.tier.flameScale)),
                  ],
                ),
              ),
              // Sparkles
              if (widget.tier.hasSparkles && showGlow)
                ..._buildSparkles(breath, flicker),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildGlow(double opacity, double breath, double flicker) {
    return [
      Positioned.fill(
        child: Center(
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.tier.glowColor.withValues(alpha: opacity * 0.12),
                  blurRadius: 50 + breath * 10,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: widget.tier.flameColor.withValues(alpha: opacity * 0.18),
                  blurRadius: 30 + breath * 8 + flicker * 4,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: widget.tier.glowColor.withValues(alpha: opacity * 0.25),
                  blurRadius: 16 + breath * 5,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildSparkles(double breath, double flicker) {
    final rng = math.Random(widget.streak);
    return List.generate(5, (i) {
      final angle = rng.nextDouble() * 2 * math.pi + flicker * 0.3;
      final dist = 44 + rng.nextDouble() * 20 + breath * 6;
      final dx = math.cos(angle) * dist;
      final dy = math.sin(angle) * dist;
      final sparkleOpacity = (0.25 + rng.nextDouble() * 0.45) * (0.5 + breath * 0.5);
      final size = 2.0 + rng.nextDouble() * 2.5;

      return Positioned(
        left: 60 + dx,
        top: 60 + dy,
        child: Opacity(
          opacity: sparkleOpacity.clamp(0.0, 1.0),
          child: Container(
            width: size,
            height: size * 1.4,
            decoration: BoxDecoration(
              color: widget.tier.accentColor,
              borderRadius: BorderRadius.circular(1),
              boxShadow: [
                BoxShadow(
                  color: widget.tier.accentColor.withValues(alpha: 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ── Tier Badge ─────────────────────────────────────────────────────────

class _TierBadge extends StatelessWidget {
  final StreakTier tier;
  final bool hasLife;

  const _TierBadge({required this.tier, required this.hasLife});

  @override
  Widget build(BuildContext context) {
    final flameCount = math.max(tier.index - 1, 1);

    if (!hasLife) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [tier.flameColor, tier.glowColor]),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: tier.glowColor.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🔥' * flameCount, style: const TextStyle(fontSize: 9)),
          const SizedBox(width: 5),
          Text(
            tier.label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.5,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ──────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;
  final StreakTier tier;
  final StreakTier? nextTier;
  final int shields;
  final AnimationController entryCtrl;

  const _StatsRow({
    required this.currentStreak,
    required this.bestStreak,
    required this.tier,
    required this.nextTier,
    required this.shields,
    required this.entryCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: entryCtrl,
      builder: (_, _) {
        final delay = (entryCtrl.value - 0.25).clamp(0.0, 0.75) / 0.75;
        return Opacity(
          opacity: delay,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - delay)),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _StatChip(
                  icon: Icons.emoji_events,
                  label: 'Mejor racha: $bestStreak',
                  color: Colors.amber,
                ),
                _StatChip(
                  icon: Icons.local_fire_department,
                  label: tier.label,
                  color: tier.textColor,
                ),
                if (nextTier != null)
                  _StatChip(
                    icon: Icons.arrow_upward,
                    label: '${nextTier!.min - currentStreak} para ${nextTier!.label}',
                    color: nextTier!.textColor,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shield Row ─────────────────────────────────────────────────────────

class _ShieldRow extends StatelessWidget {
  final int shields;
  final AnimationController entryCtrl;

  const _ShieldRow({
    required this.shields,
    required this.entryCtrl,
  });

  @override
  Widget build(BuildContext context) {
    const cap = EconomyConfig.maxStreakShields;
    return AnimatedBuilder(
      animation: entryCtrl,
      builder: (_, _) {
        final delay = (entryCtrl.value - 0.25).clamp(0.0, 0.75) / 0.75;
        return Opacity(
          opacity: delay,
          child: Tooltip(
            message: 'Cada protector cubre 1 día sin jugar y se usa solo',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'PROTECTORES',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  for (var i = 0; i < cap; i++)
                    Padding(
                      key: ValueKey('shield-slot-$i'),
                      padding: const EdgeInsets.only(right: 3),
                      child: Icon(
                        Icons.shield,
                        size: 16,
                        color: i < shields ? const Color(0xFFE91E63) : Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  const SizedBox(width: 3),
                  Text(
                    '$shields/$cap',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Today status ───────────────────────────────────────────────────────

enum _Tone { good, warn, info, bad, neutral }

class _StatusText {
  final String text;
  final _Tone tone;
  const _StatusText(this.text, this.tone);

  static _StatusText of({
    required bool completedToday,
    required bool hasLife,
    required bool hadRun,
    required int missedDays,
  }) {
    if (completedToday) return const _StatusText('Hoy ya sumaste tu día', _Tone.good);
    if (hasLife && missedDays > 0) {
      return _StatusText(
        'Faltaste $missedDays ${missedDays == 1 ? 'día' : 'días'}: tus protectores los cubrirán al ganar hoy',
        _Tone.info,
      );
    }
    if (hasLife) {
      return const _StatusText('Gana hoy un desafío diario o un nivel de campaña para seguir con tu racha', _Tone.warn);
    }
    if (hadRun) {
      return const _StatusText('Perdiste tu racha. ¡Gana hoy para empezar otra!', _Tone.bad);
    }
    return const _StatusText('Gana hoy un desafío diario o un nivel de campaña para empezar tu racha', _Tone.neutral);
  }
}

class _StatusLine extends StatelessWidget {
  final _StatusText status;

  const _StatusLine({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status.tone) {
      _Tone.good => const Color(0xFF69F0AE),
      _Tone.warn => const Color(0xFFFFB74D),
      _Tone.info => const Color(0xFF64B5F6),
      _Tone.bad => const Color(0xFFFF5252),
      _Tone.neutral => Colors.white54,
    };
    final icon = switch (status.tone) {
      _Tone.good => Icons.check_circle,
      _Tone.warn => Icons.local_fire_department,
      _Tone.info => Icons.shield,
      _Tone.bad => Icons.heart_broken,
      _Tone.neutral => Icons.play_circle_outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              status.text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Active passive bonuses ─────────────────────────────────────────────

class _ActiveBonuses extends StatelessWidget {
  final StreakProgress progress;

  const _ActiveBonuses({required this.progress});

  @override
  Widget build(BuildContext context) {
    final gem = progress.gemBonus;
    final xp = progress.xpBonus;
    if (gem <= 0 && xp <= 0) {
      final aim = progress.nextBonusMilestone;
      if (aim == null) return const SizedBox.shrink();
      final what = aim.bonusItems.map((i) => i.text).join(' y ');
      return Text(
        'Sin bonus activos: llega a ${aim.days} días para ganar $what',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.45)),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'BONUS ACTIVOS',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            if (gem > 0) _BonusChip(label: 'Gemas +${(gem * 100).round()} %', color: const Color(0xFFE91E63)),
            if (xp > 0) _BonusChip(label: 'XP +${(xp * 100).round()} %', color: const Color(0xFF69F0AE)),
          ],
        ),
      ],
    );
  }
}

class _BonusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BonusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.08)]),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 8)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.trending_up, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white)),
        ],
      ),
    );
  }
}

// ── Animated Section Wrapper ───────────────────────────────────────────

class _AnimatedSection extends StatelessWidget {
  final AnimationController entryCtrl;
  final double threshold;
  final Widget child;

  const _AnimatedSection({
    required this.entryCtrl,
    required this.threshold,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: entryCtrl,
      builder: (_, _) {
        final delay = (entryCtrl.value - threshold).clamp(0.0, 1.0 - threshold) / (1.0 - threshold);
        return Opacity(
          opacity: delay,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - delay)),
            child: child,
          ),
        );
      },
    );
  }
}
