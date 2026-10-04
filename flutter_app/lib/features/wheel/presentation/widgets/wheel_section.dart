import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import 'wheel_circle.dart';
import 'wheel_painter.dart';

/// Pointer + glowing wheel. Tapping it spins when [canSpin] is true.
class WheelSection extends StatelessWidget {
  final double wheelAngle;
  final double wheelSize;
  final AnimationController pulse;
  final bool ready;
  final bool canSpin;
  final AppPalette palette;
  final VoidCallback onSpin;

  const WheelSection({
    super.key,
    required this.wheelAngle,
    required this.wheelSize,
    required this.pulse,
    required this.ready,
    required this.canSpin,
    required this.palette,
    required this.onSpin,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final scale = ready ? 0.85 + pulse.value * 0.15 : 1.0;
        final glowI = ready ? (0.2 + pulse.value * 0.15) : 0.05;
        final ws = wheelSize * scale;

        return GestureDetector(
          onTap: canSpin ? onSpin : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pointer
              const SizedBox(height: 4),
              CustomPaint(
                size: const Size(28, 16),
                painter: PointerPainter(),
              ),
              // Glow + wheel
              Container(
                width: ws + 20,
                height: ws + 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: p.wheelAccent.withValues(alpha: glowI), blurRadius: 50, spreadRadius: 10),
                    BoxShadow(color: p.glow.withValues(alpha: glowI * 0.5), blurRadius: 70, spreadRadius: 15),
                  ],
                ),
                child: SizedBox(
                  width: ws,
                  height: ws,
                  child: WheelCircle(
                    angle: wheelAngle,
                    wheelSize: ws,
                    glowIntensity: glowI,
                    palette: p,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
