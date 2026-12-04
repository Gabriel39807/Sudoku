import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import 'wheel_painter.dart';

// ── Wheel Circle ────────────────────────────────────────────────────────

class WheelCircle extends StatelessWidget {
  final double angle;
  final double wheelSize;
  final double glowIntensity;
  final AppPalette palette;

  const WheelCircle({super.key, required this.angle, required this.wheelSize, required this.glowIntensity, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: wheelSize + 20,
          height: wheelSize + 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              colors: [Color(0xFF8B7355), Color(0xFFD4AF37), Color(0xFF8B7355), Color(0xFFD4AF37), Color(0xFF8B7355)],
              stops: [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
            boxShadow: [BoxShadow(color: palette.wheelAccent.withValues(alpha: glowIntensity * 0.3), blurRadius: 20, spreadRadius: 4)],
          ),
          padding: const EdgeInsets.all(4),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(colors: [Color(0xFF3A3A3A), Color(0xFF5A5A5A), Color(0xFF3A3A3A)]),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF1D1650)),
            ),
          ),
        ),
        CustomPaint(
          size: Size(wheelSize - 8, wheelSize - 8),
          painter: WheelPainter(angle: angle),
        ),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [Color(0xFF5A5A5A), Color(0xFF261D57)]),
            border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.6), width: 2),
            boxShadow: [BoxShadow(color: palette.wheelAccent.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 2)],
          ),
          child: Center(
            child: Container(
              width: 12, height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFD700),
                boxShadow: [BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.5), blurRadius: 6)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
