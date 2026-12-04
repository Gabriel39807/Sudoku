import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Slowly turning rays behind the buttons that must catch the eye. The rays are
/// painted once; only their layer rotates.
class Sunburst extends StatefulWidget {
  final double size;
  final Color color;
  final Widget child;

  const Sunburst({super.key, required this.size, required this.color, required this.child});

  @override
  State<Sunburst> createState() => _SunburstState();
}

class _SunburstState extends State<Sunburst> with SingleTickerProviderStateMixin {
  late final AnimationController _turn =
      AnimationController(vsync: this, duration: const Duration(seconds: 14));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The rays overflow the button on purpose, without taking layout room.
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned(
          left: -widget.size * 0.25,
          right: -widget.size * 0.25,
          top: -widget.size * 0.25,
          bottom: -widget.size * 0.25,
          child: IgnorePointer(
            child: RotationTransition(
              turns: _turn,
              child: RepaintBoundary(
                child: CustomPaint(painter: _RayPainter(widget.color)),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _RayPainter extends CustomPainter {
  final Color color;
  const _RayPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0.45, 1],
      ).createShader(rect);
    const rays = 12;
    for (var i = 0; i < rays; i++) {
      canvas.drawArc(rect, i * 2 * math.pi / rays, math.pi / rays, true, paint);
    }
  }

  @override
  bool shouldRepaint(_RayPainter old) => old.color != color;
}
