import 'dart:math';
import 'package:flutter/material.dart';
import '../../../shared/widgets/candy.dart';
import '../domain/streak_tier.dart';
import '../../../l10n/l10n.dart';

class StreakButton extends StatefulWidget {
  /// The streak the player really has (the effective one, not the stored number
  /// that is stale after missed days).
  final int streak;
  final bool completedToday;
  final VoidCallback onTap;

  const StreakButton({
    super.key,
    required this.streak,
    required this.completedToday,
    required this.onTap,
  });

  @override
  State<StreakButton> createState() => _StreakButtonState();
}

class _StreakButtonState extends State<StreakButton> with SingleTickerProviderStateMixin {
  late AnimationController _breathCtrl;
  late StreakTier _tier;

  @override
  void initState() {
    super.initState();
    _tier = StreakTier.forStreak(widget.streak);
    _breathCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(StreakButton old) {
    super.didUpdateWidget(old);
    _tier = StreakTier.forStreak(widget.streak);
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    super.dispose();
  }

  bool get _hasLife => widget.streak > 0 || widget.completedToday;

  String get _tooltip {
    if (!_hasLife) return  context.l10n.challengeRachaDiariaGanaHoy;
    final days = context.l10n.challengeDiasN(widget.streak);
    return widget.completedToday
        ? context.l10n.challengeRachaDiariaHoyYa(days)
        :  context.l10n.challengeRachaDiariaGanaHoy2(days);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 66,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_hasLife)
            StreakGlowRing(
              tier: _tier,
              radius: 36,
              active: true,
            ),
          StreakParticles(
            active: _hasLife,
            tier: _tier,
            child: RepaintBoundary(
              child: ScaleTransition(
                scale: Tween(begin: 1.0, end: _hasLife ? 1.07 : 1.0).animate(_breathCtrl),
                child: Tooltip(
                  message: _tooltip,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(33),
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _hasLife
                              ? const [Color(0xFFFFD23F), Color(0xFFFF9F1C), Color(0xFFE8452C)]
                              : const [Color(0xFFB4AEDD), Color(0xFF8C86B8), Color(0xFF4F4980)],
                        ),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: _tier.glowColor.withValues(
                                alpha: _hasLife ? _tier.glowIntensity * 0.45 : 0.05),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: _buildButtonContent(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // A streak that today's win has not extended yet: a dot as a reminder.
          if (_hasLife && !widget.completedToday)
            Positioned(
              right: 1,
              top: 1,
              child: IgnorePointer(
                child: Container(
                  key: const ValueKey('streak-pending-dot'),
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFB300),
                    border: Border.all(color: const Color(0xFF2E2463), width: 1.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButtonContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('\u{1F525}',
            style: TextStyle(
              fontSize: _hasLife ? 20 : 22,
              height: 1.1,
              color: _hasLife ? null : Colors.white54,
            )),
        Text(
          _hasLife ? '${widget.streak}' : context.l10n.challengeRacha,
          style: TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: _hasLife ? 20 : 11,
            height: 1.1,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: candyTextShadow,
          ),
        ),
      ],
    );
  }
}

class StreakParticles extends StatefulWidget {
  final bool active;
  final StreakTier tier;
  final Widget child;

  const StreakParticles({
    super.key,
    required this.active,
    required this.tier,
    required this.child,
  });

  @override
  State<StreakParticles> createState() => _StreakParticlesState();
}

class _StreakParticlesState extends State<StreakParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _particles = List.generate(4, (_) => _ParticleData());

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _resetParticles();
  }

  void _resetParticles() {
    final rng = Random(42);
    for (final p in _particles) {
      p.x = rng.nextDouble();
      p.y = rng.nextDouble();
      p.speed = 0.2 + rng.nextDouble() * 0.6;
      p.size = 1.5 + rng.nextDouble() * 2.0;
      p.delay = rng.nextDouble();
      p.opacity = 0.3 + rng.nextDouble() * 0.5;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ParticlePainter(
        particles: _particles,
        progress: _ctrl,
        color: _hasSparkles ? widget.tier.glowColor : widget.tier.flameColor,
        active: widget.active,
      ),
      child: widget.child,
    );
  }

  bool get _hasSparkles => widget.tier.hasAura;
}

class _ParticleData {
  double x = 0, y = 0, speed = 0.3, size = 2, delay = 0, opacity = 0.5;
}

class _ParticlePainter extends CustomPainter {
  final List<_ParticleData> particles;
  final Animation<double> progress;
  final Color color;
  final bool active;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.color,
    required this.active,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (final p in particles) {
      final t = (progress.value + p.delay) % 1.0;
      final yOffset = -t * size.height * 0.7;
      final drift = sin(t * 4 * pi) * 6;

      final alpha = (1.0 - t) * p.opacity;
      final r = p.size * (1.0 - t * 0.5);

      canvas.drawCircle(
        Offset(cx + drift, cy + yOffset - 8),
        r,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) =>
      old.color != color || old.active != active;
}

class StreakGlowRing extends StatelessWidget {
  final StreakTier tier;
  final double radius;
  final bool active;

  const StreakGlowRing({
    super.key,
    required this.tier,
    this.radius = 30,
    this.active = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();

    return Positioned(
      left: -6,
      top: -6,
      child: CustomPaint(
        size: Size(radius * 2 + 6, radius * 2 + 6),
        painter: _GlowRingPainter(color: tier.accentColor, opacity: 0.22),
      ),
    );
  }
}

class _GlowRingPainter extends CustomPainter {
  final Color color;
  final double opacity;

  _GlowRingPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity * 1.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(size.center(Offset.zero), size.width / 2 - 4, paint);
  }

  @override
  bool shouldRepaint(_GlowRingPainter old) => old.opacity != opacity || old.color != color;
}
