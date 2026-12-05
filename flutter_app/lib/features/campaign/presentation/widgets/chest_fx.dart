import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import 'chest_show.dart' show starPath;

/// Sparks pulled into the chest while it waits. [hits] makes it hungrier and
/// leaks light through the cracks.
class ChargeFx extends StatefulWidget {
  final int hits;
  final Color color;

  const ChargeFx({super.key, required this.hits, required this.color});

  @override
  State<ChargeFx> createState() => _ChargeFxState();
}

class _ChargeFxState extends State<ChargeFx> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(painter: _ChargePainter(_clock, widget.hits, widget.color), size: Size.infinite),
      );
}

class _ChargePainter extends CustomPainter {
  final Animation<double> clock;
  final int hits;
  final Color color;

  _ChargePainter(this.clock, this.hits, this.color) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    final radius = size.height * 0.62;

    // Beams of light escaping, one more pair with every hit.
    for (var i = 0; i < hits * 3; i++) {
      final angle = -math.pi + (i + 0.5) * math.pi / (hits * 3);
      final pulse = 0.5 + 0.5 * math.sin((clock.value * 2 + i * 0.37) * math.pi);
      final tip = center + Offset(math.cos(angle), math.sin(angle)) * radius * (0.7 + 0.3 * pulse);
      final side = Offset(-math.sin(angle), math.cos(angle)) * (6.0 + hits * 3);
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(tip.dx + side.dx, tip.dy + side.dy)
          ..lineTo(tip.dx - side.dx, tip.dy - side.dy)
          ..close(),
        Paint()..color = const Color(0xFFFFF3A8).withValues(alpha: 0.18 + 0.22 * pulse),
      );
    }

    final rng = math.Random(11);
    final count = 14 + hits * 12;
    for (var i = 0; i < count; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final life = (clock.value + rng.nextDouble()) % 1;
      // From far away towards the chest, faster at the end.
      final reach = radius * (0.25 + (1 - life * life) * 0.85);
      final at = center + Offset(math.cos(angle), math.sin(angle)) * reach;
      final r = 2.0 + rng.nextDouble() * 4;
      final paint = Paint()
        ..color = (i % 3 == 0 ? Colors.white : (i.isEven ? CandyColors.gold : color))
            .withValues(alpha: math.sin(life * math.pi));
      canvas.drawLine(
        at,
        center + Offset(math.cos(angle), math.sin(angle)) * (reach + r * 3),
        paint..strokeWidth = r * 0.6,
      );
      canvas.drawCircle(at, r * 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(_ChargePainter old) => old.hits != hits || old.color != color;
}

/// A ring thrown out by a hit or by the burst. [progress] is 0..1.
class ShockwaveFx extends StatelessWidget {
  final double progress;
  final Color color;

  const ShockwaveFx({super.key, required this.progress, required this.color});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ShockwavePainter(progress, color), size: Size.infinite);
}

class _ShockwavePainter extends CustomPainter {
  final double t;
  final Color color;

  const _ShockwavePainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = Offset(size.width / 2, size.height * 0.62);
    for (final (delay, tint) in [(0.0, Colors.white), (0.15, CandyColors.gold), (0.3, color)]) {
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      canvas.drawCircle(
        center,
        Curves.easeOutCubic.transform(p) * size.height * 0.9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18 * (1 - p)
          ..color = tint.withValues(alpha: 1 - p),
      );
    }
  }

  @override
  bool shouldRepaint(_ShockwavePainter old) => old.t != t || old.color != color;
}

/// Coins, gems and stars shooting up like a fountain and raining down.
/// [progress] is 0..1.
class CoinFountain extends StatelessWidget {
  final Animation<double> progress;

  const CoinFountain({super.key, required this.progress});

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CustomPaint(painter: _FountainPainter(progress), size: Size.infinite));
}

class _FountainPainter extends CustomPainter {
  final Animation<double> progress;

  _FountainPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final origin = Offset(size.width / 2, size.height * 0.6);
    final rng = math.Random(23);
    const gems = [CandyColors.pink, CandyColors.blue, CandyColors.green];
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF8A5300);

    for (var i = 0; i < 60; i++) {
      final start = rng.nextDouble() * 0.3;
      final p = (t - start) / (1 - start);
      final vx = (rng.nextDouble() - 0.5) * size.width * 1.3;
      final vy = -size.height * (0.9 + rng.nextDouble() * 1.1);
      final spin = rng.nextDouble() * 14;
      final r = 7 + rng.nextDouble() * 7;
      if (p <= 0) continue;
      final at = origin + Offset(vx * p, vy * p + size.height * 2.3 * p * p);
      final alpha = p < 0.8 ? 1.0 : (1 - p) * 5;

      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(spin * p * 0.4);
      switch (i % 4) {
        case 0 || 1:
          // A coin flipping on itself.
          final coin = Rect.fromCenter(center: Offset.zero, width: r * 2 * math.cos(spin * p).abs() + 3, height: r * 2);
          canvas.drawOval(coin, Paint()..color = CandyColors.gold.withValues(alpha: alpha));
          canvas.drawOval(coin, rim..color = const Color(0xFF8A5300).withValues(alpha: alpha));
        case 2:
          canvas.drawPath(
            Path()
              ..moveTo(0, -r)
              ..lineTo(r, 0)
              ..lineTo(0, r)
              ..lineTo(-r, 0)
              ..close(),
            Paint()..color = gems[i % 3].withValues(alpha: alpha),
          );
        default:
          canvas.drawPath(starPath(r * 1.2), Paint()..color = Colors.white.withValues(alpha: alpha));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FountainPainter old) => false;
}
