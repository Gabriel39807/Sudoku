import 'dart:math';
import 'package:flutter/material.dart';
import '../domain/streak_tier.dart';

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

class _StreakButtonState extends State<StreakButton> with TickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late AnimationController _breathCtrl;
  late StreakTier _tier;

  @override
  void initState() {
    super.initState();
    _tier = StreakTier.forStreak(widget.streak);
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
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
    _glowCtrl.dispose();
    _breathCtrl.dispose();
    super.dispose();
  }

  bool get _hasLife => widget.streak > 0 || widget.completedToday;

  String get _tooltip {
    if (!_hasLife) return 'Racha diaria: gana hoy para empezar';
    final days = '${widget.streak} día${widget.streak == 1 ? '' : 's'}';
    return widget.completedToday
        ? 'Racha diaria: $days. Hoy ya sumaste'
        : 'Racha diaria: $days. Gana hoy para mantenerla';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_hasLife)
            StreakGlowRing(
              tier: _tier,
              radius: 28,
              active: true,
            ),
          StreakParticles(
            active: _hasLife,
            tier: _tier,
            child: AnimatedBuilder(
              animation: Listenable.merge([_glowCtrl, _breathCtrl]),
              builder: (context, _) {
                final glow = _glowCtrl.value;
                final breath = _breathCtrl.value;

                final glowOpacity = _hasLife
                    ? _tier.glowIntensity * (0.5 + glow * 0.5)
                    : 0.05 + glow * 0.05;

                return Tooltip(
                  message: _tooltip,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(26),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _hasLife
                            ? const Color(0xFF1A1A2E).withValues(alpha: 0.85)
                            : const Color(0xFF121212).withValues(alpha: 0.85),
                        border: Border.all(
                          color: _hasLife
                              ? _tier.accentColor.withValues(alpha: 0.3 + glow * 0.2)
                              : Colors.white.withValues(alpha: 0.06),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _tier.glowColor.withValues(alpha: glowOpacity * 0.6),
                            blurRadius: 10 + breath * 5,
                            spreadRadius: 1.5 + glow * 2,
                          ),
                          BoxShadow(
                            color: _tier.flameColor.withValues(alpha: glowOpacity * 0.3),
                            blurRadius: 20 + breath * 4,
                            spreadRadius: 0.5,
                          ),
                        ],
                      ),
                      child: _buildButtonContent(breath),
                    ),
                  ),
                );
              },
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
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFB300),
                    border: Border.all(color: const Color(0xFF1A1A2E), width: 1.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButtonContent(double breath) {
    if (!_hasLife) {
      return const Center(
        child: Text('\u{1F525}', style: TextStyle(fontSize: 18, color: Colors.white24)),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 20,
          child: Center(
            child: Text('\u{1F525}', style: TextStyle(
              fontSize: 14 * _tier.flameScale,
            )),
          ),
        ),
        Text(
          '${widget.streak}',
          style: TextStyle(
            fontSize: _tier.label == 'M\u00edtico' ? 12 : 11,
            fontWeight: FontWeight.w900,
            color: _tier.textColor,
            letterSpacing: -0.5,
            shadows: [
              Shadow(
                color: _tier.glowColor.withValues(alpha: 0.3 + breath * 0.2),
                blurRadius: 4 + breath * 2,
              ),
            ],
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
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            progress: _ctrl.value,
            color: _hasSparkles
                ? widget.tier.glowColor
                : widget.tier.flameColor,
            active: widget.active,
          ),
          child: child,
        );
      },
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
  final double progress;
  final Color color;
  final bool active;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.color,
    required this.active,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (final p in particles) {
      final t = (progress + p.delay) % 1.0;
      final yOffset = -t * size.height * 0.7;
      final drift = sin(t * 4 * pi) * 6;

      final alpha = (1.0 - t) * p.opacity;
      final r = p.size * (1.0 - t * 0.5);

      canvas.drawCircle(
        Offset(cx + drift, cy + yOffset - 8),
        r,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) =>
      old.progress != progress || old.active != active;
}

class StreakGlowRing extends StatefulWidget {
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
  State<StreakGlowRing> createState() => _StreakGlowRingState();
}

class _StreakGlowRingState extends State<StreakGlowRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final rot = _ctrl.value * 2 * pi;
        final opacity = 0.15 + 0.12 * sin(_ctrl.value * 2 * pi);

        return Positioned(
          left: -3,
          top: -3,
          child: Transform.rotate(
            angle: rot,
            child: CustomPaint(
              size: Size(widget.radius * 2 + 6, widget.radius * 2 + 6),
              painter: _GlowRingPainter(
                color: widget.tier.accentColor,
                opacity: opacity,
              ),
            ),
          ),
        );
      },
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
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: size.center(Offset.zero), width: size.width - 4, height: size.height - 4),
      const Radius.circular(2),
    );
    canvas.drawRRect(rect, paint);

    final dashPaint = Paint()
      ..color = color.withValues(alpha: opacity * 1.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawCircle(size.center(Offset.zero), size.width / 2 - 4, dashPaint);
  }

  @override
  bool shouldRepaint(_GlowRingPainter old) => old.opacity != opacity || old.color != color;
}
