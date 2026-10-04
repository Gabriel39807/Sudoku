import 'package:flutter/material.dart';

enum ParticleType { fire, sparkle, confetti }

class CardParticle {
  final double x;
  final double y;
  final double size;
  final int delay;
  final ParticleType type;
  CardParticle({required this.x, required this.y, required this.size, required this.delay, required this.type});
}


/// The glowing dot drawn for a [CardParticle] (confetti is drawn by the card).
Widget buildCardParticle(CardParticle p) {
  return switch (p.type) {
    ParticleType.fire => Container(
      width: p.size, height: p.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.amber.withValues(alpha: 0.5),
        boxShadow: [BoxShadow(color: Colors.amber, blurRadius: p.size * 2)],
      ),
    ),
    ParticleType.sparkle => Container(
      width: p.size, height: p.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFD700).withValues(alpha: 0.6),
        boxShadow: [BoxShadow(color: const Color(0xFFFFD700), blurRadius: p.size * 3)],
      ),
    ),
    ParticleType.confetti => const SizedBox.shrink(),
  };
}
