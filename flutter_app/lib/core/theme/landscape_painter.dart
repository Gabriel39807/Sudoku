import 'package:flutter/material.dart';

/// Sky, sun and three mountain ridges, drawn in code (no image assets).
class LandscapePainter extends CustomPainter {
  final Color skyTop;
  final Color horizon;

  const LandscapePainter({required this.skyTop, required this.horizon});

  /// Ridge outlines as (x, height) fractions, from the farthest to the nearest.
  static const _ridges = [
    (
      base: 0.74,
      shade: 0.28,
      peaks: [(0.0, 0.03), (0.16, 0.11), (0.30, 0.04), (0.50, 0.14), (0.68, 0.05), (0.84, 0.12), (1.0, 0.04)],
    ),
    (
      base: 0.84,
      shade: 0.52,
      peaks: [(0.0, 0.08), (0.22, 0.02), (0.40, 0.10), (0.58, 0.03), (0.78, 0.11), (1.0, 0.05)],
    ),
    (
      base: 0.93,
      shade: 0.74,
      peaks: [(0.0, 0.02), (0.20, 0.07), (0.46, 0.01), (0.70, 0.08), (1.0, 0.02)],
    ),
  ];

  /// Stars as (x, y, radius) in the upper sky.
  static const _stars = [
    (0.08, 0.07, 1.6), (0.19, 0.19, 1.1), (0.31, 0.05, 1.3), (0.47, 0.13, 1.0),
    (0.62, 0.04, 1.5), (0.73, 0.17, 1.1), (0.88, 0.09, 1.7), (0.95, 0.24, 1.0),
    (0.05, 0.30, 1.0), (0.40, 0.26, 0.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, Color.lerp(skyTop, horizon, 0.35)!, horizon],
          stops: const [0.0, 0.45, 0.75],
        ).createShader(rect),
    );

    // Light falls from the top: a wide, soft glow behind the title.
    final top = Offset(size.width * 0.5, size.height * 0.3);
    final reach = size.longestSide * 0.5;
    canvas.drawCircle(
      top,
      reach,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromCircle(center: top, radius: reach)),
    );

    final star = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), r, star);
    }

    final sun = Offset(size.width * 0.76, size.height * 0.64);
    final radius = size.shortestSide * 0.09;
    canvas.drawCircle(
      sun,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0x66FFF3C4), const Color(0x00FFF3C4)],
        ).createShader(Rect.fromCircle(center: sun, radius: radius * 2.4)),
    );
    canvas.drawCircle(sun, radius, Paint()..color = const Color(0xFFFFF0C2));

    // Clouds sit between the sky and the mountains.
    for (final (x, y, w) in _clouds) {
      _cloud(canvas, Offset(x * size.width, y * size.height), w * size.shortestSide);
    }

    for (final ridge in _ridges) {
      final base = ridge.base * size.height;
      final path = Path()..moveTo(0, size.height);
      for (final (x, height) in ridge.peaks) {
        path.lineTo(x * size.width, base - height * size.height);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      final color = Color.lerp(horizon, const Color(0xFF0B1020), ridge.shade)!;
      final slope = Rect.fromLTRB(0, base - size.height * 0.14, size.width, size.height);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, Colors.white, 0.18)!, color, Color.lerp(color, const Color(0xFF0B1020), 0.3)!],
            stops: const [0.0, 0.35, 1.0],
          ).createShader(slope),
      );
      // A lit edge separates each ridge from the one behind it.
      final edge = Path()..moveTo(0, base - ridge.peaks.first.$2 * size.height);
      for (final (x, height) in ridge.peaks.skip(1)) {
        edge.lineTo(x * size.width, base - height * size.height);
      }
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.22),
      );
    }
  }

  static const _clouds = [(0.12, 0.40, 0.16), (0.86, 0.30, 0.13), (0.66, 0.50, 0.09)];

  void _cloud(Canvas canvas, Offset at, double w) {
    final puffs = Path()
      ..addOval(Rect.fromCircle(center: at, radius: w * 0.28))
      ..addOval(Rect.fromCircle(center: at + Offset(-w * 0.32, w * 0.08), radius: w * 0.19))
      ..addOval(Rect.fromCircle(center: at + Offset(w * 0.33, w * 0.07), radius: w * 0.21))
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTRB(at.dx - w * 0.5, at.dy + w * 0.08, at.dx + w * 0.53, at.dy + w * 0.28), Radius.circular(w * 0.1)));
    final bounds = puffs.getBounds();
    // Overlapping ovals are merged by painting the group once.
    canvas.saveLayer(bounds, Paint()..color = const Color(0x59FFFFFF));
    canvas.drawPath(
      puffs,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFD9C8FF)],
        ).createShader(bounds),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandscapePainter old) =>
      old.skyTop != skyTop || old.horizon != horizon;
}
