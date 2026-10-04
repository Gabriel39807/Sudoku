import 'dart:math' as math;
import 'package:flutter/material.dart';

// ── Particle ────────────────────────────────────────────────────────────

class Particle {
  double x, y, vx, vy, life;
  Color color;

  Particle(this.x, this.y, this.vx, this.vy, this.life, this.color);

  factory Particle.random() {
    final rng = math.Random();
    const colors = [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFFF6347), Color(0xFFFF4500)];
    return Particle(
      rng.nextDouble(), rng.nextDouble() * 0.6,
      (rng.nextDouble() - 0.5) * 0.01, -(rng.nextDouble() * 0.02 + 0.005),
      0.5 + rng.nextDouble() * 0.5, colors[rng.nextInt(colors.length)],
    );
  }

  void reset() {
    final rng = math.Random();
    x = rng.nextDouble(); y = 0.5 + rng.nextDouble() * 0.3;
    vx = (rng.nextDouble() - 0.5) * 0.01; vy = -(rng.nextDouble() * 0.02 + 0.005);
    life = 0.5 + rng.nextDouble() * 0.5;
  }
}

/// Full-screen layer of floating sparks behind the wheel. Brighter when the
/// wheel is ready to spin, almost invisible otherwise.
class WheelParticleLayer extends StatelessWidget {
  final List<Particle> particles;
  final bool ready;
  final Size screen;

  const WheelParticleLayer({
    super.key,
    required this.particles,
    required this.ready,
    required this.screen,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final pt in particles)
          Positioned(
            left: pt.x * screen.width,
            top: pt.y * screen.height,
            child: Opacity(
              opacity: ready ? pt.life.clamp(0.0, 1.0) : pt.life.clamp(0.0, 1.0) * 0.15,
              child: Container(
                width: ready ? 3 : 2,
                height: ready ? 3 : 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: pt.color,
                  boxShadow: ready ? [BoxShadow(color: pt.color, blurRadius: 4, spreadRadius: 1)] : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
