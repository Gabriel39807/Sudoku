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
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = _ink;

    Paint candy(Rect r, Color c) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [CandyColors.lighten(c), c, CandyColors.darken(c, 0.18)],
      ).createShader(r);

    void shape(RRect r, Color c) {
      canvas.drawRRect(r, candy(r.outerRect, c));
      canvas.drawRRect(r, outline);
    }

    // Floor shadow.
    canvas.drawOval(const Rect.fromLTWH(30, 178, 140, 18), Paint()..color = const Color(0x40000000));

    // Light coming out of the open chest.
    if (open > 0) {
      const glow = Rect.fromLTWH(24, 40, 152, 90);
      canvas.drawOval(
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: [Color.fromRGBO(255, 244, 170, open), const Color(0x00FFE066)],
          ).createShader(glow),
      );
    }

    final body = RRect.fromRectAndCorners(
      const Rect.fromLTWH(32, 98, 136, 86),
      bottomLeft: const Radius.circular(30),
      bottomRight: const Radius.circular(30),
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
    );
    shape(body, color);
    for (final x in [48.0, 138.0]) {
      shape(RRect.fromRectAndRadius(Rect.fromLTWH(x, 98, 14, 84), const Radius.circular(6)), CandyColors.gold);
    }

    // The lid jumps up and tilts when it opens.
    canvas.save();
    canvas.translate(100, 100 - 46 * open);
    canvas.rotate(-0.22 * open);
    canvas.translate(-100, -100);
    shape(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(26, 52, 148, 50),
        topLeft: const Radius.circular(46),
        topRight: const Radius.circular(46),
        bottomLeft: const Radius.circular(10),
        bottomRight: const Radius.circular(10),
      ),
      color,
    );
    shape(RRect.fromRectAndRadius(const Rect.fromLTWH(26, 88, 148, 14), const Radius.circular(7)), CandyColors.gold);
    // Shine and bow.
    canvas.drawArc(
      const Rect.fromLTWH(42, 60, 60, 40),
      math.pi * 1.05,
      math.pi * 0.35,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xCCFFFFFF),
    );
    for (final side in [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(100, 52)
        ..quadraticBezierTo(100 + side * 40, 20, 100 + side * 34, 50)
        ..quadraticBezierTo(100 + side * 28, 66, 100, 52);
      canvas.drawPath(loop, Paint()..color = CandyColors.pink);
      canvas.drawPath(loop, outline);
    }
    canvas.drawCircle(const Offset(100, 52), 9, Paint()..color = CandyColors.gold);
    canvas.drawCircle(const Offset(100, 52), 9, outline);
    canvas.restore();

    _face(canvas, outline);
  }

  void _face(Canvas canvas, Paint outline) {
    const left = Offset(80, 134), right = Offset(120, 134);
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

    for (final cheek in [const Offset(66, 152), const Offset(134, 152)]) {
      canvas.drawOval(Rect.fromCenter(center: cheek, width: 17, height: 10), Paint()..color = const Color(0xAAFF5C8A));
    }

    const mouth = Offset(100, 150);
    if (mood == ChestMood.happy) {
      final smile = Path()
        ..moveTo(88, 148)
        ..quadraticBezierTo(100, 178, 112, 148)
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
