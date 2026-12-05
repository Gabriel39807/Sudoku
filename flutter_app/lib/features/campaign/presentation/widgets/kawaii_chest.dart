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

/// A cute, glossy chest with a face, drawn in code. It breathes, blinks, shines
/// and sparkles on its own. [open] goes from 0 (closed) to 1.
class KawaiiChest extends StatefulWidget {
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
  State<KawaiiChest> createState() => _KawaiiChestState();
}

class _KawaiiChestState extends State<KawaiiChest> with SingleTickerProviderStateMixin {
  late final AnimationController _life = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _life.stop();
      _life.value = 0.1;
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _ChestPainter(widget.color, widget.open, widget.mood, _life),
        ),
      );
}

class _ChestPainter extends CustomPainter {
  final Color color;
  final double open;
  final ChestMood mood;
  final Animation<double> life;

  _ChestPainter(this.color, this.open, this.mood, this.life) : super(repaint: life);

  static const _ink = Color(0xFF3B1D4E);
  static const _tau = math.pi * 2;

  double get _t => life.value;

  Paint get _outline => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = _ink;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn on a 200x200 sheet.
    canvas.scale(size.width / 200);
    final lifted = open >= 0.5;
    final breath = math.sin(_t * _tau * 2);

    _aura(canvas);
    // The shadow shrinks as the chest rises.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 186), width: 150 - breath * 8, height: 18),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.save();
    // Squash and stretch from the floor.
    canvas.translate(100, 182);
    canvas.scale(1 - breath * 0.018, 1 + breath * 0.025);
    canvas.translate(-100, -182);

    _feet(canvas);
    if (lifted) {
      _openLid(canvas);
      _mouthOfTheChest(canvas);
    }
    _body(canvas);
    if (!lifted) {
      _closedLid(canvas);
    } else {
      _treasure(canvas);
    }
    _face(canvas);
    canvas.restore();

    _sparkles(canvas);
  }

  /// A soft glow and slow rays behind the chest.
  void _aura(Canvas canvas) {
    const centre = Offset(100, 108);
    final strength = open >= 0.5 ? 1.0 : 0.55;
    final rays = Paint()..color = const Color(0xFFFFF3A8).withValues(alpha: 0.13 * strength);
    for (var i = 0; i < 10; i++) {
      final a = (i + _t * 2) * _tau / 10;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(centre.dx + math.cos(a - 0.13) * 104, centre.dy + math.sin(a - 0.13) * 104)
          ..lineTo(centre.dx + math.cos(a + 0.13) * 104, centre.dy + math.sin(a + 0.13) * 104)
          ..close(),
        rays,
      );
    }
    final halo = Rect.fromCircle(center: centre, radius: 100);
    canvas.drawCircle(
      centre,
      100,
      Paint()
        ..shader = RadialGradient(colors: [
          CandyColors.lighten(color, 0.3).withValues(alpha: 0.55 * strength),
          color.withValues(alpha: 0),
        ]).createShader(halo),
    );
  }

  /// A rounded, glossy volume: lit from the top left, darker on its edges.
  void _jelly(Canvas canvas, Path path, Color tint) {
    final r = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.45, -0.65),
          radius: 1.25,
          colors: [CandyColors.lighten(tint, 0.28), tint, CandyColors.darken(tint, 0.3)],
          stops: const [0, 0.5, 1],
        ).createShader(r),
    );
    canvas.save();
    canvas.clipPath(path);
    // Inner shade at the bottom and a bright rim at the top.
    canvas.drawPath(
      path.shift(const Offset(0, -7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.restore();
    canvas.drawPath(path, _outline);
  }

  /// Polished gold.
  void _gold(Canvas canvas, Path path) {
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFBD0), Color(0xFFFFD23F), Color(0xFFE08A12), Color(0xFFFFC53A)],
          stops: [0, 0.35, 0.8, 1],
        ).createShader(path.getBounds()),
    );
    canvas.drawPath(path, _outline..strokeWidth = 3.5);
  }

  void _rivet(Canvas canvas, Offset at) {
    canvas.drawCircle(at, 3.6, Paint()..color = const Color(0xFFB66A0C));
    canvas.drawCircle(at + const Offset(-1, -1.2), 1.7, Paint()..color = const Color(0xFFFFF9D6));
  }

  void _feet(Canvas canvas) {
    for (final x in [50.0, 150.0]) {
      _gold(canvas, Path()..addOval(Rect.fromCenter(center: Offset(x, 178), width: 34, height: 18)));
    }
  }

  Path get _bodyShape => Path()
    ..moveTo(22, 102)
    ..lineTo(178, 102)
    ..cubicTo(182, 150, 176, 182, 140, 182)
    ..lineTo(60, 182)
    ..cubicTo(24, 182, 18, 150, 22, 102)
    ..close();

  /// A plump belly with two curved gold straps and a scalloped trim.
  void _body(Canvas canvas) {
    final body = _bodyShape;
    _jelly(canvas, body, color);
    canvas.save();
    canvas.clipPath(body);
    for (final side in [-1.0, 1.0]) {
      final x = 100 + side * 56;
      final strap = Path()
        ..moveTo(x - 10, 100)
        ..quadraticBezierTo(x - 10 + side * 7, 146, x - 10 - side * 8, 188)
        ..lineTo(x + 10 - side * 8, 188)
        ..quadraticBezierTo(x + 10 + side * 7, 146, x + 10, 100)
        ..close();
      _gold(canvas, strap);
      _rivet(canvas, Offset(x + side * 1, 128));
      _rivet(canvas, Offset(x + side * 1, 154));
    }
    // Little stars stamped on the belly.
    for (final at in const [Offset(62, 124), Offset(140, 168), Offset(66, 170), Offset(136, 122)]) {
      _star(canvas, at, 5, Colors.white.withValues(alpha: 0.45));
    }
    _sweep(canvas, body.getBounds());
    canvas.restore();
    canvas.drawPath(body, _outline);
    // Scalloped golden lip, like icing.
    final lip = Path()
      ..moveTo(16, 98)
      ..quadraticBezierTo(16, 90, 26, 90)
      ..lineTo(174, 90)
      ..quadraticBezierTo(184, 90, 184, 98)
      ..lineTo(184, 106);
    for (var x = 184.0; x > 16; x -= 24) {
      lip.quadraticBezierTo(x - 12, 122, x - 24, 106);
    }
    lip.close();
    _gold(canvas, lip);
  }

  /// A band of light that crosses the surface now and then.
  void _sweep(Canvas canvas, Rect r) {
    final p = (_t * 2) % 1;
    if (p > 0.45) return;
    final x = r.left - 40 + (r.width + 80) * (p / 0.45);
    canvas.drawPath(
      Path()
        ..moveTo(x, r.top)
        ..lineTo(x + 22, r.top)
        ..lineTo(x - 6, r.bottom)
        ..lineTo(x - 28, r.bottom)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
  }

  Path get _domeShape => Path()
    ..moveTo(20, 96)
    ..cubicTo(14, 42, 52, 28, 100, 28)
    ..cubicTo(148, 28, 186, 42, 180, 96)
    ..quadraticBezierTo(100, 108, 20, 96)
    ..close();

  void _closedLid(Canvas canvas) {
    canvas.save();
    canvas.translate(0, -open * 44);
    // About to burst: the lid peeks open now and then.
    final p = (_t * 2 + 0.5) % 1;
    final hop = p < 0.14 ? math.sin(p / 0.14 * math.pi) : 0.0;
    canvas.translate(0, -hop * 6);
    if (hop > 0) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(100, 98), width: 156, height: 8 + hop * 14),
        Paint()
          ..color = const Color(0xFFFFF3A8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    final dome = _domeShape;
    _jelly(canvas, dome, color);
    canvas.save();
    canvas.clipPath(dome);
    for (final side in [-1.0, 1.0]) {
      final x = 100 + side * 52;
      final strap = Path()
        ..moveTo(x - 10 - side * 12, 24)
        ..quadraticBezierTo(x - 10 + side * 8, 52, x - 10, 110)
        ..lineTo(x + 10, 110)
        ..quadraticBezierTo(x + 10 + side * 8, 52, x + 10 - side * 12, 24)
        ..close();
      _gold(canvas, strap);
      _rivet(canvas, Offset(x, 74));
    }
    _sweep(canvas, dome.getBounds());
    canvas.restore();
    canvas.drawPath(dome, _outline);
    // Gloss.
    canvas.drawOval(const Rect.fromLTWH(62, 36, 34, 14), Paint()..color = const Color(0xCCFFFFFF));
    canvas.drawCircle(const Offset(104, 38), 4, Paint()..color = const Color(0xCCFFFFFF));
    // Rounded rim.
    _gold(
      canvas,
      Path()
        ..moveTo(18, 88)
        ..quadraticBezierTo(100, 100, 182, 88)
        ..quadraticBezierTo(190, 96, 182, 102)
        ..quadraticBezierTo(100, 114, 18, 102)
        ..quadraticBezierTo(10, 96, 18, 88)
        ..close(),
    );
    _medallion(canvas, const Offset(100, 97));
    canvas.restore();
  }

  /// The lock: a round gold medal with a beating gem.
  void _medallion(Canvas canvas, Offset c) {
    _gold(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 19)));
    for (var i = 0; i < 8; i++) {
      final a = i * _tau / 8;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * 14.5, 1.8, Paint()..color = const Color(0xFFFFF9D6));
    }
    _gem(canvas, c, 10 + math.sin(_t * _tau * 3) * 1.2, CandyColors.pink);
  }

  /// The lid thrown back: we see its padded inside.
  void _openLid(Canvas canvas) {
    final outer = Path()
      ..moveTo(26, 92)
      ..cubicTo(6, 20, 44, 2, 100, 2)
      ..cubicTo(156, 2, 194, 20, 174, 92)
      ..close();
    _gold(canvas, outer);
    final inner = Path()
      ..moveTo(38, 92)
      ..cubicTo(24, 32, 56, 16, 100, 16)
      ..cubicTo(144, 16, 176, 32, 162, 92)
      ..close();
    _jelly(canvas, inner, CandyColors.darken(color, 0.22));
    _gem(canvas, const Offset(100, 12), 10, CandyColors.pink);
  }

  void _mouthOfTheChest(Canvas canvas) {
    canvas.drawOval(const Rect.fromLTWH(24, 74, 152, 40), Paint()..color = _ink);
    const beam = Rect.fromLTWH(20, 0, 160, 104);
    canvas.drawRect(
      beam,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.bottomCenter,
          radius: 0.9,
          colors: [Color(0xF2FFF6B0), Color(0x77FFD84D), Color(0x00FFD84D)],
        ).createShader(beam),
    );
  }

  void _treasure(Canvas canvas) {
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF8A5300);
    const heap = [
      Offset(48, 94), Offset(68, 86), Offset(92, 90), Offset(116, 84), Offset(142, 92),
      Offset(58, 100), Offset(106, 98), Offset(130, 100), Offset(82, 100), Offset(154, 99),
    ];
    for (var i = 0; i < heap.length; i++) {
      final r = Rect.fromCenter(center: heap[i], width: 25, height: 16);
      canvas.drawOval(r, Paint()..color = CandyColors.gold);
      canvas.drawOval(r, rim);
      canvas.drawOval(r.deflate(4), rim);
    }
    double bob(int i) => math.sin(_t * _tau * 2 + i * 2) * 4;
    _gem(canvas, Offset(70, 76 + bob(0)), 13, CandyColors.blue);
    _gem(canvas, Offset(132, 74 + bob(1)), 14, CandyColors.green);
    _gem(canvas, Offset(100, 62 + bob(2)), 18, CandyColors.pink);
    // Coins that keep jumping out.
    for (var i = 0; i < 6; i++) {
      final p = (_t * 3 + i / 6) % 1;
      final at = Offset(100 + (i - 2.5) * 30 * p, 84 - math.sin(p * math.pi) * 66);
      final r = Rect.fromCenter(center: at, width: 13 * (0.35 + (math.cos(p * _tau * 2 + i)).abs() * 0.65), height: 13);
      canvas.drawOval(r, Paint()..color = CandyColors.gold);
      canvas.drawOval(r, rim);
    }
  }

  /// A cut gem.
  void _gem(Canvas canvas, Offset c, double r, Color tint) {
    final gem = Path()
      ..moveTo(c.dx - r, c.dy - r * 0.25)
      ..lineTo(c.dx - r * 0.5, c.dy - r * 0.85)
      ..lineTo(c.dx + r * 0.5, c.dy - r * 0.85)
      ..lineTo(c.dx + r, c.dy - r * 0.25)
      ..lineTo(c.dx, c.dy + r)
      ..close();
    _jelly(canvas, gem, tint);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * 0.5, c.dy - r * 0.8)
        ..lineTo(c.dx - r * 0.1, c.dy - r * 0.3)
        ..lineTo(c.dx - r * 0.85, c.dy - r * 0.25)
        ..close(),
      Paint()..color = const Color(0xB3FFFFFF),
    );
  }

  /// A four pointed twinkle.
  void _star(Canvas canvas, Offset c, double r, Color tint) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
        ..close(),
      Paint()..color = tint,
    );
  }

  void _sparkles(Canvas canvas) {
    const spots = [Offset(18, 52), Offset(184, 66), Offset(40, 22), Offset(166, 26), Offset(10, 132), Offset(190, 140)];
    for (var i = 0; i < spots.length; i++) {
      final glow = math.max(0.0, math.sin((_t * 3 + i * 0.29) * _tau));
      if (glow == 0) continue;
      _star(canvas, spots[i], 11 * glow, Colors.white.withValues(alpha: glow));
    }
  }

  void _face(Canvas canvas) {
    const left = Offset(80, 140), right = Offset(120, 140);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = _ink;
    final blinking = (_t + 0.2) % 1 > 0.95;

    switch (mood) {
      case ChestMood.awake:
        for (final eye in [left, right]) {
          if (blinking) {
            canvas.drawLine(eye - const Offset(8, 0), eye + const Offset(8, 0), line);
            continue;
          }
          canvas.drawOval(Rect.fromCenter(center: eye, width: 19, height: 23), Paint()..color = _ink);
          canvas.drawCircle(eye + const Offset(3.5, -5), 5, Paint()..color = Colors.white);
          canvas.drawCircle(eye + const Offset(-3, 5), 2.4, Paint()..color = Colors.white);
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

    for (final cheek in [const Offset(66, 156), const Offset(134, 156)]) {
      canvas.drawOval(
        Rect.fromCenter(center: cheek, width: 18, height: 11),
        Paint()
          ..color = const Color(0xCCFF5C8A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }

    const mouth = Offset(100, 156);
    if (mood == ChestMood.happy) {
      final smile = Path()
        ..moveTo(89, 152)
        ..quadraticBezierTo(100, 180, 111, 152)
        ..close();
      canvas.drawPath(smile, Paint()..color = const Color(0xFFE23D6D));
      canvas.drawPath(smile, _outline);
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
