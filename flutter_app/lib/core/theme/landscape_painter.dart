import 'package:flutter/material.dart';

/// Sky, stars, sun and clouds, drawn in code. The land is a rendered image on top.
class LandscapePainter extends CustomPainter {
  final Color skyTop;
  final Color horizon;

  const LandscapePainter({required this.skyTop, required this.horizon});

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

    // Clouds sit between the sky and the land.
    for (final (x, y, w) in _clouds) {
      _cloud(canvas, Offset(x * size.width, y * size.height), w * size.shortestSide);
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
