import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import 'wheel_painter.dart';

/// Pointer + candy wheel. Tapping it spins when [canSpin] is true.
///
/// Rim and segments are each painted once; a spin only rotates the cached layer.
class WheelSection extends StatelessWidget {
  final ValueListenable<double> angle;
  final Animation<double> pulse;
  final double wheelSize;
  final bool ready;
  final bool canSpin;
  final VoidCallback onSpin;

  const WheelSection({
    super.key,
    required this.angle,
    required this.pulse,
    required this.wheelSize,
    required this.ready,
    required this.canSpin,
    required this.onSpin,
  });

  static final _segments = WheelPainter(angle: 0);

  @override
  Widget build(BuildContext context) {
    final inner = wheelSize - 34;
    return GestureDetector(
      onTap: canSpin ? onSpin : null,
      child: SizedBox(
        width: wheelSize,
        height: wheelSize + 14,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              width: wheelSize,
              height: wheelSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const RepaintBoundary(
                    child: CustomPaint(size: Size.infinite, painter: _RimPainter()),
                  ),
                  ValueListenableBuilder<double>(
                    valueListenable: angle,
                    builder: (_, value, child) => Transform.rotate(angle: value, child: child),
                    child: RepaintBoundary(
                      child: CustomPaint(size: Size(inner, inner), painter: _segments),
                    ),
                  ),
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: ready ? 1.12 : 1.0).animate(pulse),
                    child: const _Hub(),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: CustomPaint(size: const Size(34, 40), painter: PointerPainter()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hub extends StatelessWidget {
  const _Hub();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(colors: [Color(0xFFFFF3B0), CandyColors.orange]),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [BoxShadow(color: Color(0x66200A52), offset: Offset(0, 4))],
      ),
      child: const Icon(Icons.star_rounded, color: Colors.white, size: 28),
    );
  }
}

/// Pink candy rim with its ring of bulbs.
class _RimPainter extends CustomPainter {
  const _RimPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(center.translate(0, 6), r, Paint()..color = const Color(0x66200A52));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const SweepGradient(colors: [
          CandyColors.pink,
          CandyColors.purple,
          CandyColors.pink,
          CandyColors.purple,
          CandyColors.pink,
        ]).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(center, r - 2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white);
    canvas.drawCircle(center, r - 16, Paint()..color = Colors.white);
    const bulbs = 20;
    for (var i = 0; i < bulbs; i++) {
      final a = i * 2 * math.pi / bulbs;
      final at = center + Offset(math.cos(a), math.sin(a)) * (r - 9.5);
      canvas.drawCircle(at, 4.5, Paint()..color = i.isEven ? CandyColors.gold : Colors.white);
    }
  }

  @override
  bool shouldRepaint(_RimPainter old) => false;
}
