import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';

/// What a cover shows.
enum CoverArt { starter, rescue, expert, voidSky, neonCity }

/// Colorful cover drawn in code (no image files to ship or license).
class PackCover extends StatelessWidget {
  final CoverArt art;
  final double radius;

  const PackCover(this.art, {super.key, this.radius = 16});

  static CoverArt forPack(String id) => switch (id) {
        'pack_rescue' => CoverArt.rescue,
        'pack_expert' => CoverArt.expert,
        _ => CoverArt.starter,
      };

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _CoverPainter(art)),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  final CoverArt art;
  const _CoverPainter(this.art);

  static const _white = Colors.white;
  static const _ink = Color(0xFF3B1560);

  @override
  void paint(Canvas canvas, Size size) {
    final colors = switch (art) {
      CoverArt.starter => const [Color(0xFF7BE0FF), Color(0xFF2EA8FF), Color(0xFF3DCB4F)],
      CoverArt.rescue => const [Color(0xFFFF9AD0), Color(0xFFFF4FA3), Color(0xFF8E5BFF)],
      CoverArt.expert => const [Color(0xFFFFE37A), Color(0xFFFF9F1C), Color(0xFFE8452C)],
      CoverArt.voidSky => const [Color(0xFF6C3BD6), Color(0xFF2B1366), Color(0xFF0B0530)],
      CoverArt.neonCity => const [Color(0xFFFF4FA3), Color(0xFF5A1FA8), Color(0xFF12063A)],
    };
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    // One unit is a hundredth of the cover height: drawings scale with it.
    final u = size.height / 100;
    final c = size.center(Offset.zero);

    switch (art) {
      case CoverArt.starter:
        _rays(canvas, size, c);
        _confetti(canvas, size);
        _bulb(canvas, c.translate(-26 * u, 0), u * 1.1);
        _pencil(canvas, c.translate(28 * u, 2 * u), u * 1.1);
        _star(canvas, c.translate(2 * u, -28 * u), 10 * u, CandyColors.gold);
      case CoverArt.rescue:
        _rays(canvas, size, c);
        _confetti(canvas, size);
        _shield(canvas, c, u * 1.15);
        _heart(canvas, c.translate(-52 * u, 6 * u), u * 0.9);
        _snowflake(canvas, c.translate(54 * u, -2 * u), 24 * u);
      case CoverArt.expert:
        _rays(canvas, size, c);
        _confetti(canvas, size);
        _crown(canvas, c.translate(0, 4 * u), u * 1.2);
        _star(canvas, c.translate(-54 * u, -12 * u), 15 * u, _white);
        _star(canvas, c.translate(54 * u, 14 * u), 12 * u, CandyColors.gold);
      case CoverArt.voidSky:
        _stars(canvas, size);
        canvas.drawCircle(c, 26 * u, Paint()..color = const Color(0xFFB794FF));
        canvas.drawCircle(c.translate(-8 * u, -8 * u), 7 * u, Paint()..color = const Color(0xFF8E5BFF));
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 84 * u, height: 20 * u),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4 * u
            ..color = const Color(0xFF7BE0FF),
        );
      case CoverArt.neonCity:
        _stars(canvas, size);
        _city(canvas, size, u);
    }
  }

  void _rays(Canvas canvas, Size size, Offset center) {
    final paint = Paint()..color = _white.withValues(alpha: 0.18);
    final reach = size.longestSide;
    const rays = 12;
    for (var i = 0; i < rays; i++) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: reach), i * 2 * math.pi / rays,
          math.pi / rays, true, paint);
    }
  }

  void _confetti(Canvas canvas, Size size) {
    final rng = math.Random(art.index + 7);
    const colors = [CandyColors.gold, _white, CandyColors.pink, CandyColors.green];
    for (var i = 0; i < 22; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        1.5 + rng.nextDouble() * 2.5,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  void _stars(Canvas canvas, Size size) {
    final rng = math.Random(art.index);
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        0.8 + rng.nextDouble() * 1.4,
        Paint()..color = _white.withValues(alpha: 0.4 + rng.nextDouble() * 0.6),
      );
    }
  }

  /// Fill plus a thick white outline, like a sticker.
  void _sticker(Canvas canvas, Path path, Color color, double u) {
    canvas.drawPath(path.shift(Offset(0, 4 * u)), Paint()..color = _ink.withValues(alpha: 0.35));
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 3 * u
        ..color = _white,
    );
  }

  void _star(Canvas canvas, Offset at, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = at + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * 0.48);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    _sticker(canvas, path..close(), color, r / 14);
  }

  void _bulb(Canvas canvas, Offset at, double u) {
    final glass = Path()..addOval(Rect.fromCircle(center: at.translate(0, -8 * u), radius: 20 * u));
    _sticker(canvas, glass, CandyColors.gold, u);
    final base = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: at.translate(0, 18 * u), width: 18 * u, height: 14 * u),
          Radius.circular(4 * u)));
    _sticker(canvas, base, const Color(0xFF8C86B8), u);
    canvas.drawCircle(at.translate(-7 * u, -15 * u), 5 * u, Paint()..color = _white);
  }

  void _pencil(Canvas canvas, Offset at, double u) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(math.pi / 5);
    final body = Path()..addRect(Rect.fromLTRB(-9 * u, -28 * u, 9 * u, 14 * u));
    _sticker(canvas, body, CandyColors.orange, u);
    final tip = Path()
      ..moveTo(-9 * u, 14 * u)
      ..lineTo(0, 30 * u)
      ..lineTo(9 * u, 14 * u)
      ..close();
    _sticker(canvas, tip, const Color(0xFFFFE0B2), u);
    final rubber = Path()..addRect(Rect.fromLTRB(-9 * u, -38 * u, 9 * u, -28 * u));
    _sticker(canvas, rubber, CandyColors.pink, u);
    canvas.restore();
  }

  void _shield(Canvas canvas, Offset at, double u) {
    final path = Path()
      ..moveTo(at.dx, at.dy - 32 * u)
      ..lineTo(at.dx + 28 * u, at.dy - 20 * u)
      ..quadraticBezierTo(at.dx + 26 * u, at.dy + 18 * u, at.dx, at.dy + 34 * u)
      ..quadraticBezierTo(at.dx - 26 * u, at.dy + 18 * u, at.dx - 28 * u, at.dy - 20 * u)
      ..close();
    _sticker(canvas, path, CandyColors.green, u);
    _star(canvas, at, 14 * u, CandyColors.gold);
  }

  void _heart(Canvas canvas, Offset at, double u) {
    final path = Path()
      ..moveTo(at.dx, at.dy + 22 * u)
      ..cubicTo(at.dx - 40 * u, at.dy - 6 * u, at.dx - 18 * u, at.dy - 34 * u, at.dx, at.dy - 12 * u)
      ..cubicTo(at.dx + 18 * u, at.dy - 34 * u, at.dx + 40 * u, at.dy - 6 * u, at.dx, at.dy + 22 * u)
      ..close();
    _sticker(canvas, path, CandyColors.red, u);
  }

  void _snowflake(Canvas canvas, Offset at, double r) {
    final paint = Paint()
      ..color = _white
      ..strokeWidth = r * 0.13
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      final direction = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(at, at + direction * r, paint);
      final branch = at + direction * (r * 0.6);
      for (final turn in const [0.8, -0.8]) {
        canvas.drawLine(
            branch, branch + Offset(math.cos(a + turn), math.sin(a + turn)) * (r * 0.3), paint);
      }
    }
  }

  void _crown(Canvas canvas, Offset at, double u) {
    final path = Path()
      ..moveTo(at.dx - 34 * u, at.dy + 20 * u)
      ..lineTo(at.dx - 38 * u, at.dy - 20 * u)
      ..lineTo(at.dx - 17 * u, at.dy - 2 * u)
      ..lineTo(at.dx, at.dy - 30 * u)
      ..lineTo(at.dx + 17 * u, at.dy - 2 * u)
      ..lineTo(at.dx + 38 * u, at.dy - 20 * u)
      ..lineTo(at.dx + 34 * u, at.dy + 20 * u)
      ..close();
    _sticker(canvas, path, CandyColors.gold, u);
    for (final (dx, color) in const [(-16.0, CandyColors.blue), (0.0, CandyColors.pink), (16.0, CandyColors.green)]) {
      canvas.drawCircle(at.translate(dx * u, 9 * u), 5.5 * u, Paint()..color = color);
    }
  }

  void _city(Canvas canvas, Size size, double u) {
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.55), 28 * u,
        Paint()..color = CandyColors.gold);
    final rng = math.Random(3);
    var x = 0.0;
    while (x < size.width) {
      final w = (14 + rng.nextInt(12)) * u;
      final h = (22 + rng.nextInt(40)) * u;
      final building = Rect.fromLTWH(x, size.height - h, w, h);
      canvas.drawRect(building, Paint()..color = const Color(0xFF1B0B4B));
      canvas.drawRect(
        building,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * u
          ..color = const Color(0xFF3DF5FF),
      );
      x += w + 2 * u;
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.art != art;
}
