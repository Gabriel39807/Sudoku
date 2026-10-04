import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../domain/wheel_reward.dart';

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
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0D1117)),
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
            gradient: const RadialGradient(colors: [Color(0xFF5A5A5A), Color(0xFF1A1A1A)]),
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

// ── Wheel Painter ──────────────────────────────────────────────────────

class WheelPainter extends CustomPainter {
  final double angle;
  WheelPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 2;
    if (r <= 0) return;
    final seg = 2 * math.pi / wheelSegments.length;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);

    for (var i = 0; i < wheelSegments.length; i++) {
      final start = i * seg;
      final s = wheelSegments[i];
      final p = Paint()
        ..shader = RadialGradient(
          colors: [s.color, s.color.withValues(alpha: 0.5), s.color.withValues(alpha: 0.7)],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), start, seg, true, p);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r), start, seg, true,
        Paint()..color = Colors.white.withValues(alpha: 0.04)..style = PaintingStyle.stroke..strokeWidth = 1,
      );

      canvas.save();
      canvas.rotate(start + seg / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: s.reward.displayText,
          style: TextStyle(color: Colors.white, fontSize: r > 80 ? 10 : 8, fontWeight: FontWeight.bold, shadows: const [Shadow(color: Colors.black54, blurRadius: 2)]),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(r * 0.50 - tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(WheelPainter o) => o.angle != angle;
}

class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width / 2 - 12, 0)
      ..lineTo(size.width / 2 + 12, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD700)..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.3)..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
