// The picture of the game: a sudoku box made of candy, with a happy golden tile
// in the middle. The app icon (tool/bake_icon_test.dart) and the loading screen
// are drawn from here, so they always look the same.
import 'package:flutter/material.dart';

class SugarBoardArt {
  SugarBoardArt._();

  /// Everything is laid out on the 108 dp canvas of an Android adaptive icon.
  static const canvas = 108.0;

  /// The tiles around the golden one, in the order they light up (clockwise).
  static const lightingOrder = [0, 1, 2, 5, 8, 7, 6, 3];

  static const _tile = 15.1;
  static const _gap = 1.9;
  static const _grid = _tile * 3 + _gap * 2;
  static const _corner = 4.6;
  static const _hero = 4;
  static const _ink = Color(0xFF4A1F7A);

  /// Row by row. Null is the tile with the face, 0 a tile without a number.
  static const _cells = [5, 0, 3, 0, null, 0, 7, 0, 9];
  static const _colors = [
    Color(0xFFFF4FA3), Color(0xFFFFF4FB), Color(0xFF2EA8FF), //
    Color(0xFFFFF4FB), Color(0xFFFFD23F), Color(0xFFFFF4FB), //
    Color(0xFF3DCB4F), Color(0xFFFFF4FB), Color(0xFFFF9F1C),
  ];

  static const backgroundColors = [Color(0xFFA46BFF), Color(0xFF6A35D9), Color(0xFF3F1C98)];

  static Rect _cell(int index) {
    const origin = (canvas - _grid) / 2;
    return Rect.fromLTWH(
        origin + (index % 3) * (_tile + _gap), origin + (index ~/ 3) * (_tile + _gap), _tile, _tile);
  }

  /// The purple behind the icon, with soft rays and a halo.
  static void paintBackground(Canvas c) {
    const area = Rect.fromLTWH(0, 0, canvas, canvas);
    c.drawRect(
        area,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: backgroundColors,
          ).createShader(area));
    final ray = Paint()..color = const Color(0x14FFFFFF);
    const centre = Offset(canvas / 2, canvas / 2);
    for (var i = 0; i < 12; i++) {
      final path = Path()
        ..moveTo(centre.dx, centre.dy)
        ..arcTo(Rect.fromCircle(center: centre, radius: canvas), i * 0.5236, 0.2618, false)
        ..close();
      c.drawPath(path, ray);
    }
    c.drawCircle(
        centre,
        canvas * 0.48,
        Paint()
          ..shader = const RadialGradient(colors: [Color(0x88FFD6F5), Color(0x00FFD6F5)])
              .createShader(Rect.fromCircle(center: centre, radius: canvas * 0.48)));
  }

  /// The board. [lit] tiles around the golden one are in colour, the rest wait
  /// as empty slots; [heroLift] raises the golden tile when it jumps.
  static void paintBoard(Canvas c, {int lit = 8, double heroLift = 0}) {
    final on = lightingOrder.take(lit).toSet();

    void tile(int i) {
      final rect = _cell(i);
      if (i == _hero) {
        c.save();
        c.translate(0, -heroLift);
        _enlarged(c, rect, () {
          _candy(c, rect, _colors[i]);
          _face(c, rect);
        });
        c.restore();
      } else if (!on.contains(i)) {
        c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(_corner)),
            Paint()..color = const Color(0x2EFFFFFF));
      } else {
        _candy(c, rect, _colors[i]);
        if (_cells[i] != 0) {
          _digit(c, rect, _cells[i]!, color: Colors.white, shadow: const Color(0x99300A60));
        }
      }
    }

    for (var i = 0; i < _cells.length; i++) {
      if (i != _hero || heroLift == 0) tile(i);
    }
    if (on.contains(1)) _sparkle(c, _cell(1).center, 4.2);
    if (on.contains(7)) _sparkle(c, _cell(7).center + const Offset(2, -1), 2.8);
    // In the air the golden tile passes over its neighbours.
    if (heroLift != 0) tile(_hero);
  }

  /// The themed icon of Android 13: one flat colour, the shape tells the story.
  static void paintMonochrome(Canvas c) {
    final white = Paint()..color = Colors.white;
    final hole = Paint()..blendMode = BlendMode.dstOut;
    c.saveLayer(const Rect.fromLTWH(0, 0, canvas, canvas), Paint());
    for (var i = 0; i < _cells.length; i++) {
      final rect = _cell(i);
      final value = _cells[i];
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(_corner));
      if (value == 0) {
        c.drawRRect(
            shape.deflate(0.8),
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
        continue;
      }
      void solid(void Function() cut) {
        c.drawRRect(shape, white);
        c.saveLayer(rect, hole);
        cut();
        c.restore();
      }

      if (value == null) {
        _enlarged(c, rect, () => solid(() => _face(c, rect)));
      } else {
        solid(() => _digit(c, rect, value, color: Colors.black));
      }
    }
    c.restore();
  }

  /// A glossy jelly tile: a darker lip below, a lit face and a shine on top.
  static void _candy(Canvas c, Rect rect, Color color) {
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(_corner));
    c.drawRRect(shape.shift(const Offset(0, 1.3)), Paint()..color = const Color(0x55200A52));
    c.drawRRect(shape, Paint()..color = Color.lerp(color, const Color(0xFF3A0F6B), 0.28)!);
    final face = RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left, rect.top, rect.right, rect.bottom - 1.5), const Radius.circular(_corner));
    c.drawRRect(
        face,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, Colors.white, 0.35)!, color],
          ).createShader(rect));
    c.drawOval(Rect.fromLTWH(rect.left + 2, rect.top + 1.1, _tile * 0.46, _tile * 0.19),
        Paint()..color = const Color(0xA6FFFFFF));
  }

  static void _digit(Canvas c, Rect rect, int value, {required Color color, Color? shadow}) {
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '$value',
        style: TextStyle(
          fontFamily: 'Baloo2',
          fontSize: 13.2,
          height: 1,
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation('wght', 800)],
          color: color,
          shadows: shadow == null ? null : [Shadow(color: shadow, offset: const Offset(0, 0.9))],
        ),
      ),
    )..layout();
    text.paint(c, rect.center - Offset(text.width / 2, text.height / 2 + 0.2));
    text.dispose();
  }

  static void _face(Canvas c, Rect rect) {
    final o = rect.center + const Offset(0, -0.4);
    final eye = Paint()..color = _ink;
    for (final side in [-1.0, 1.0]) {
      final at = o + Offset(side * 3.1, -0.9);
      c.drawOval(Rect.fromCenter(center: at, width: 2.7, height: 3.4), eye);
      c.drawCircle(at + const Offset(0.45, -0.75), 0.6, Paint()..color = Colors.white);
      c.drawOval(Rect.fromCenter(center: o + Offset(side * 5.0, 2.2), width: 2.8, height: 1.7),
          Paint()..color = const Color(0xCCFF5E9C));
    }
    final mouth = Path()
      ..moveTo(o.dx - 2.1, o.dy + 1.9)
      ..quadraticBezierTo(o.dx, o.dy + 6.2, o.dx + 2.1, o.dy + 1.9)
      ..close();
    c.drawPath(mouth, eye);
  }

  /// The golden tile is the hero: a bit bigger than the rest, face and all.
  static void _enlarged(Canvas c, Rect rect, void Function() draw) {
    c.save();
    c.translate(rect.center.dx, rect.center.dy);
    c.scale(1.14);
    c.translate(-rect.center.dx, -rect.center.dy);
    draw();
    c.restore();
  }

  static void _sparkle(Canvas c, Offset at, double r) {
    final path = Path()
      ..moveTo(at.dx, at.dy - r)
      ..quadraticBezierTo(at.dx, at.dy, at.dx + r, at.dy)
      ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + r)
      ..quadraticBezierTo(at.dx, at.dy, at.dx - r, at.dy)
      ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - r);
    c.drawPath(path, Paint()..color = const Color(0xFFFFC02E));
  }
}

/// The board on its own, filling the widget, with room for the jump.
class SugarBoardPainter extends CustomPainter {
  const SugarBoardPainter({this.lit = 8, this.heroLift = 0});

  final int lit;
  final double heroLift;

  static const _window = 60.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / _window);
    const margin = (SugarBoardArt.canvas - _window) / 2;
    canvas.translate(-margin, -margin);
    SugarBoardArt.paintBoard(canvas, lit: lit, heroLift: heroLift);
  }

  @override
  bool shouldRepaint(SugarBoardPainter old) => old.lit != lit || old.heroLift != heroLift;
}
