import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/chest.dart';

Color chestColorFor(ChestType type) => switch (type) {
      ChestType.mini => CandyColors.blue,
      ChestType.world => CandyColors.orange,
      ChestType.boss => CandyColors.purple,
      ChestType.completion => CandyColors.pink,
    };

/// Eyes of the chest: awake while waiting, squeezed while shaking, happy once
/// open.
enum ChestMood { awake, squeeze, happy }

/// A cute chest with a face, drawn in code. [open] goes from 0 (closed) to 1.
class KawaiiChest extends StatelessWidget {
  final Color color;
  final double size;
  final double open;
  final ChestMood mood;

  const KawaiiChest({
    super.key,
    required this.color,
    this.size = 180,
    this.open = 0,
    this.mood = ChestMood.awake,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _ChestPainter(color, open, mood),
      );
}

class _ChestPainter extends CustomPainter {
  final Color color;
  final double open;
  final ChestMood mood;

  const _ChestPainter(this.color, this.open, this.mood);

  static const _ink = Color(0xFF3B1D4E);

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn on a 200x200 sheet.
    canvas.scale(size.width / 200);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = _ink;

    // Floor shadow.
    canvas.drawOval(const Rect.fromLTWH(18, 174, 164, 22), Paint()..color = const Color(0x4D000000));

    final lifted = open >= 0.5;
    if (lifted) {
      _openLid(canvas, outline);
      _treasureBack(canvas, outline);
    }
    _box(canvas, outline);
    if (!lifted) _closedLid(canvas, outline);
    if (lifted) _treasureFront(canvas, outline);
    _face(canvas, outline);
  }

  Paint _shade(Rect r, Color c, {bool sideways = false}) => Paint()
    ..shader = LinearGradient(
      begin: sideways ? Alignment.centerLeft : Alignment.topCenter,
      end: sideways ? Alignment.centerRight : Alignment.bottomCenter,
      colors: sideways
          ? [CandyColors.darken(c, 0.12), CandyColors.lighten(c), c, CandyColors.darken(c, 0.2)]
          : [CandyColors.lighten(c), c, CandyColors.darken(c, 0.22)],
      stops: sideways ? const [0, 0.25, 0.6, 1] : null,
    ).createShader(r);

  void _solid(Canvas canvas, Path path, Color c, Paint outline, {bool sideways = false}) {
    canvas.drawPath(path, _shade(path.getBounds(), c, sideways: sideways));
    canvas.drawPath(path, outline);
  }

  /// A gold bar with its shine and rivets.
  void _gold(Canvas canvas, Path path, Paint outline, [List<Offset> rivets = const []]) {
    _solid(canvas, path, CandyColors.gold, outline, sideways: true);
    for (final at in rivets) {
      canvas.drawCircle(at, 3.6, Paint()..color = const Color(0xFFB9731E));
      canvas.drawCircle(at + const Offset(-1, -1), 1.6, Paint()..color = const Color(0xFFFFF6C9));
    }
  }

  Path _rounded(Rect r, double radius) => Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)));

  /// The body: slightly narrower at the bottom, with planks, bands and feet.
  void _box(Canvas canvas, Paint outline) {
    for (final x in [36.0, 140.0]) {
      _gold(canvas, _rounded(Rect.fromLTWH(x, 174, 24, 14), 6), outline);
    }
    final body = Path()
      ..moveTo(24, 100)
      ..lineTo(176, 100)
      ..lineTo(168, 168)
      ..quadraticBezierTo(166, 182, 150, 182)
      ..lineTo(50, 182)
      ..quadraticBezierTo(34, 182, 32, 168)
      ..close();
    _solid(canvas, body, color, outline);
    final plank = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = CandyColors.darken(color, 0.28);
    for (final y in [128.0, 154.0]) {
      canvas.drawLine(Offset(34, y), Offset(166, y), plank);
    }
    for (final side in [-1.0, 1.0]) {
      final x = 100 + side * 54;
      _gold(
        canvas,
        Path()
          ..moveTo(x - 10, 100)
          ..lineTo(x + 10, 100)
          ..lineTo(x + 10 - side * 4, 182)
          ..lineTo(x - 10 - side * 4, 182)
          ..close(),
        outline,
        [Offset(x, 118), Offset(x - side * 2, 142), Offset(x - side * 3, 166)],
      );
    }
    _gold(canvas, _rounded(const Rect.fromLTWH(18, 96, 164, 16), 7), outline);
  }

  /// A domed lid that lifts a little before flying back.
  void _closedLid(Canvas canvas, Paint outline) {
    canvas.save();
    canvas.translate(0, -open * 44);
    final dome = Path()
      ..moveTo(22, 100)
      ..lineTo(22, 78)
      ..cubicTo(26, 30, 174, 30, 178, 78)
      ..lineTo(178, 100)
      ..close();
    _solid(canvas, dome, color, outline);
    // Bands that follow the dome.
    canvas.save();
    canvas.clipPath(dome);
    for (final x in [46.0, 154.0]) {
      _gold(canvas, _rounded(Rect.fromLTWH(x - 10, 30, 20, 80), 4), outline, [Offset(x, 64), Offset(x, 82)]);
    }
    canvas.restore();
    canvas.drawPath(dome, outline);
    canvas.drawArc(
      const Rect.fromLTWH(62, 50, 60, 36),
      math.pi * 1.1,
      math.pi * 0.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xB3FFFFFF),
    );
    _gold(canvas, _rounded(const Rect.fromLTWH(18, 92, 164, 14), 7), outline);
    _gem(canvas, const Offset(100, 50), 15, CandyColors.pink, outline);
    canvas.restore();
  }

  /// The lid thrown back: we see its inside.
  void _openLid(Canvas canvas, Paint outline) {
    final outer = Path()
      ..moveTo(26, 90)
      ..lineTo(18, 44)
      ..cubicTo(30, -4, 170, -4, 182, 44)
      ..lineTo(174, 90)
      ..close();
    _gold(canvas, outer, outline);
    final inner = Path()
      ..moveTo(38, 90)
      ..lineTo(31, 48)
      ..cubicTo(46, 12, 154, 12, 169, 48)
      ..lineTo(162, 90)
      ..close();
    _solid(canvas, inner, CandyColors.darken(color, 0.3), outline);
    _gem(canvas, const Offset(100, 20), 11, CandyColors.pink, outline);
  }

  /// The dark mouth of the chest, its light and the heap of treasure.
  void _treasureBack(Canvas canvas, Paint outline) {
    const mouth = Rect.fromLTWH(26, 74, 148, 40);
    canvas.drawOval(mouth, Paint()..color = const Color(0xFF3B1D4E));
    const beam = Rect.fromLTWH(30, 6, 140, 96);
    canvas.drawRect(
      beam,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.bottomCenter,
          radius: 0.9,
          colors: [Color(0xF2FFF6B0), Color(0x66FFD84D), Color(0x00FFD84D)],
        ).createShader(beam),
    );
  }

  void _treasureFront(Canvas canvas, Paint outline) {
    final coin = Paint()..color = CandyColors.gold;
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF8A5300);
    for (final at in const [
      Offset(52, 96), Offset(72, 90), Offset(94, 94), Offset(118, 89), Offset(140, 95),
      Offset(62, 102), Offset(106, 102), Offset(130, 103), Offset(84, 103), Offset(150, 102),
    ]) {
      final r = Rect.fromCenter(center: at, width: 24, height: 15);
      canvas.drawOval(r, coin);
      canvas.drawOval(r, rim);
      canvas.drawOval(r.deflate(4), rim);
    }
    _gem(canvas, const Offset(72, 80), 13, CandyColors.blue, outline);
    _gem(canvas, const Offset(128, 78), 14, CandyColors.green, outline);
    _gem(canvas, const Offset(100, 72), 17, CandyColors.pink, outline);
  }

  /// A cut gem.
  void _gem(Canvas canvas, Offset c, double r, Color tint, Paint outline) {
    final gem = Path()
      ..moveTo(c.dx - r, c.dy - r * 0.25)
      ..lineTo(c.dx - r * 0.5, c.dy - r * 0.85)
      ..lineTo(c.dx + r * 0.5, c.dy - r * 0.85)
      ..lineTo(c.dx + r, c.dy - r * 0.25)
      ..lineTo(c.dx, c.dy + r)
      ..close();
    _solid(canvas, gem, tint, outline);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * 0.5, c.dy - r * 0.85)
        ..lineTo(c.dx - r * 0.15, c.dy - r * 0.25)
        ..lineTo(c.dx - r, c.dy - r * 0.25)
        ..close(),
      Paint()..color = const Color(0x99FFFFFF),
    );
  }

  void _face(Canvas canvas, Paint outline) {
    const left = Offset(82, 136), right = Offset(118, 136);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = _ink;

    switch (mood) {
      case ChestMood.awake:
        for (final eye in [left, right]) {
          canvas.drawOval(Rect.fromCenter(center: eye, width: 18, height: 22), Paint()..color = _ink);
          canvas.drawCircle(eye + const Offset(3, -5), 4.5, Paint()..color = Colors.white);
          canvas.drawCircle(eye + const Offset(-3, 5), 2, Paint()..color = Colors.white);
        }
      case ChestMood.squeeze:
        for (final (eye, dir) in [(left, 1.0), (right, -1.0)]) {
          canvas.drawPath(
            Path()
              ..moveTo(eye.dx - 7 * dir, eye.dy - 7)
              ..lineTo(eye.dx + 6 * dir, eye.dy)
              ..lineTo(eye.dx - 7 * dir, eye.dy + 7),
            line,
          );
        }
      case ChestMood.happy:
        for (final eye in [left, right]) {
          canvas.drawArc(Rect.fromCenter(center: eye + const Offset(0, 4), width: 20, height: 18), math.pi,
              math.pi, false, line);
        }
    }

    for (final cheek in [const Offset(68, 154), const Offset(132, 154)]) {
      canvas.drawOval(Rect.fromCenter(center: cheek, width: 17, height: 10), Paint()..color = const Color(0xAAFF5C8A));
    }

    const mouth = Offset(100, 154);
    if (mood == ChestMood.happy) {
      final smile = Path()
        ..moveTo(89, 150)
        ..quadraticBezierTo(100, 178, 111, 150)
        ..close();
      canvas.drawPath(smile, Paint()..color = const Color(0xFFE23D6D));
      canvas.drawPath(smile, outline);
    } else {
      // A little "w" cat mouth.
      for (final dx in [-6.0, 6.0]) {
        canvas.drawArc(Rect.fromCircle(center: mouth + Offset(dx, 0), radius: 6), 0, math.pi, false, line);
      }
    }
  }

  @override
  bool shouldRepaint(_ChestPainter old) => old.color != color || old.open != open || old.mood != mood;
}
