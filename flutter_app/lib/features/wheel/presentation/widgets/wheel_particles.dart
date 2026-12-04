import 'dart:math' as math;
import 'package:flutter/material.dart';

// ── Particle ────────────────────────────────────────────────────────────

class Particle {
  double x, y, vx, vy, life;
  Color color;

  Particle(this.x, this.y, this.vx, this.vy, this.life, this.color);

  factory Particle.random() {
    final rng = math.Random();
    const colors = [Color(0xFFFFD23F), Color(0xFFFF9F1C), Color(0xFFFF4FA3), Color(0xFF2EA8FF)];
    return Particle(
      rng.nextDouble(), rng.nextDouble() * 0.6,
      (rng.nextDouble() - 0.5) * 0.004, -(rng.nextDouble() * 0.004 + 0.001),
      0.5 + rng.nextDouble() * 0.5, colors[rng.nextInt(colors.length)],
    );
  }

  /// Moves one frame forward, starting again at the bottom once it fades.
  void tick() {
    x += vx;
    y += vy;
    life -= 0.005;
    if (life > 0) return;
    final rng = math.Random();
    x = rng.nextDouble();
    y = 0.5 + rng.nextDouble() * 0.5;
    life = 0.5 + rng.nextDouble() * 0.5;
  }
}

/// Full-screen layer of floating confetti behind the wheel. It repaints only
/// itself: nothing else rebuilds while it moves.
class WheelParticleLayer extends StatelessWidget {
  final List<Particle> particles;
  final Animation<double> clock;

  const WheelParticleLayer({super.key, required this.particles, required this.clock});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _ParticlePainter(particles, clock)),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  _ParticlePainter(this.particles, Animation<double> clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      p.tick();
      paint.color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), 3, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.particles != particles;
}
