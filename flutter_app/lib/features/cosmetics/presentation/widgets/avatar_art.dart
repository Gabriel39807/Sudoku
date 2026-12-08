import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../shared/rarity.dart';
import '../../../../shared/widgets/candy.dart';
import '../../domain/avatar_def.dart';

/// Whether [id] has its own drawing.
bool hasAvatarArt(String id) => _drawings.containsKey(id);

/// The round picture of an avatar. Exclusive ones (legendary and mythic) move.
class AvatarArt extends StatefulWidget {
  final AvatarDef avatar;
  final double size;

  const AvatarArt({super.key, required this.avatar, required this.size});

  @override
  State<AvatarArt> createState() => _AvatarArtState();
}

class _AvatarArtState extends State<AvatarArt> with SingleTickerProviderStateMixin {
  AnimationController? _clock;

  void _sync() {
    final move = widget.avatar.isAnimated && !MediaQuery.of(context).disableAnimations;
    if (!move) {
      _clock?.stop();
      return;
    }
    final clock = _clock ??= AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (!clock.isAnimating) clock.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AvatarArt old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _AvatarPainter(widget.avatar, widget.avatar.isAnimated ? _clock : null),
        ),
      );
}

class _AvatarPainter extends CustomPainter {
  final AvatarDef avatar;
  final Animation<double>? clock;

  _AvatarPainter(this.avatar, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    canvas.clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, 100, 100)));
    final t = clock?.value ?? 0.25;
    final art = _Art(canvas, t);
    art.sky(avatar.color1, avatar.color2);
    if (avatar.kind != AvatarKind.landscape) art.bokeh(avatar.id.hashCode);
    final exclusive = avatar.isAnimated;
    if (exclusive && avatar.kind != AvatarKind.landscape) art.rays();
    final draw = _drawings[avatar.art ?? avatar.id];
    if (draw != null) {
      // Exclusive characters, food and things float.
      canvas.save();
      if (exclusive && avatar.kind != AvatarKind.landscape && avatar.id != 'thing_car') {
        canvas.translate(0, math.sin(t * math.pi * 2) * 2.5);
      }
      // Fit inside the ring.
      canvas.translate(50, 52);
      canvas.scale(0.88);
      canvas.translate(-50, -50);
      // The character casts a soft shadow on its backdrop, so it stands out.
      if (avatar.kind != AvatarKind.landscape) {
        canvas.saveLayer(
          const Rect.fromLTWH(-20, -20, 140, 140),
          Paint()
            ..colorFilter = const ColorFilter.mode(Color(0x66180638), BlendMode.srcIn)
            ..imageFilter = ImageFilter.blur(sigmaX: 2.6, sigmaY: 2.6),
        );
        canvas.translate(2.5, 5);
        draw(art);
        canvas.restore();
      }
      draw(art);
      canvas.restore();
    }
    final accessory = avatar.accessory;
    if (accessory != null) art.wear(accessory);
    art.gloss();
    if (exclusive) art.twinkles(avatar.id.hashCode);
    art.ring(avatar.rarity);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AvatarPainter old) => old.avatar.id != avatar.id || old.clock != clock;
}

const _ink = Color(0xFF2A1250);

/// Brushes shared by every drawing, on a 100x100 sheet. [t] is the 0..1 clock.
class _Art {
  final Canvas c;
  final double t;

  _Art(this.c, this.t);

  double wave([double phase = 0]) => math.sin((t + phase) * math.pi * 2);

  static Paint fill(Color color) => Paint()..color = color;

  static Paint line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  void sky(Color top, Color bottom) => c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom])
              .createShader(const Rect.fromLTWH(0, 0, 100, 100)),
      );

  /// Soft circles of light behind a character.
  void bokeh(int seed) {
    c.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.62,
          colors: [Color(0x80FFFFFF), Color(0x00FFFFFF)],
        ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
    );
    final rng = math.Random(seed);
    for (var i = 0; i < 8; i++) {
      final at = Offset(rng.nextDouble() * 100, rng.nextDouble() * 70);
      c.drawCircle(at, 3 + rng.nextDouble() * 8, fill(Colors.white.withValues(alpha: 0.10 + rng.nextDouble() * 0.12)));
    }
  }

  /// Pinned near the top, clear of the face.
  void wear(AvatarAccessory accessory) {
    const gold = Color(0xFFFFD23F);
    Path poly(List<double> v) {
      final path = Path()..moveTo(v[0], v[1]);
      for (var i = 2; i < v.length; i += 2) {
        path.lineTo(v[i], v[i + 1]);
      }
      return path..close();
    }

    void piece(Path path, Color color) {
      c.drawPath(path, fill(color));
      c.drawPath(path, line(_ink, 2));
    }

    switch (accessory) {
      case AvatarAccessory.crown:
        piece(poly([36, 24, 34, 8, 43, 16, 50, 5, 57, 16, 66, 8, 64, 24]), gold);
        c.drawCircle(const Offset(50, 18), 2.6, fill(const Color(0xFFFF3D81)));
      case AvatarAccessory.partyHat:
        piece(poly([18, 30, 22, 6, 40, 20]), const Color(0xFF4DD8FF));
        c.drawCircle(const Offset(22, 7), 4, fill(gold));
      case AvatarAccessory.bow:
        piece(poly([72, 22, 61, 13, 61, 31]), const Color(0xFFFF4D8D));
        piece(poly([72, 22, 85, 13, 85, 31]), const Color(0xFFFF4D8D));
        c.drawCircle(const Offset(73, 22), 4.5, fill(gold));
      case AvatarAccessory.headphones:
        c.drawArc(const Rect.fromLTWH(15, 10, 70, 70), math.pi, math.pi, false, line(_ink, 7));
        for (final x in [15.0, 85.0]) {
          piece(Path()..addRRect(RRect.fromLTRBR(x - 7, 38, x + 7, 60, const Radius.circular(6))), const Color(0xFF37E0B0));
        }
      case AvatarAccessory.halo:
        c.drawOval(const Rect.fromLTWH(31, 8, 38, 11), line(_ink, 6));
        c.drawOval(const Rect.fromLTWH(31, 8, 38, 11), line(gold, 3.5));
      case AvatarAccessory.flower:
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 2 / 5;
          c.drawCircle(Offset(25 + math.cos(a) * 7, 22 + math.sin(a) * 7), 5.5, fill(Colors.white));
        }
        c.drawCircle(const Offset(25, 22), 5, fill(gold));
      case AvatarAccessory.star:
        star(const Offset(75, 22), 13, _ink);
        star(const Offset(75, 22), 10, gold);
      case AvatarAccessory.heart:
        piece(
            Path()
              ..moveTo(76, 33)
              ..cubicTo(60, 22, 64, 9, 76, 17)
              ..cubicTo(88, 9, 92, 22, 76, 33),
            const Color(0xFFFF3D5E));
      case AvatarAccessory.leaf:
        piece(
            Path()
              ..moveTo(50, 20)
              ..quadraticBezierTo(52, 2, 72, 7)
              ..quadraticBezierTo(68, 22, 50, 20),
            const Color(0xFF5AD65A));
      case AvatarAccessory.bolt:
        piece(poly([27, 8, 16, 27, 24, 27, 19, 42, 35, 19, 26, 19, 33, 8]), gold);
    }
  }

  /// The shine of a glass dome and a shade at the bottom.
  void gloss() {
    const cap = Rect.fromLTWH(16, 7, 68, 34);
    c.drawOval(
      cap,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x59FFFFFF), Color(0x00FFFFFF)],
        ).createShader(cap),
    );
    c.drawArc(const Rect.fromLTWH(10, 10, 80, 80), math.pi * 1.08, math.pi * 0.3, false,
        line(const Color(0xA6FFFFFF), 4));
    c.drawCircle(const Offset(13, 53), 2.4, fill(const Color(0xA6FFFFFF)));
    c.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()
        ..shader = const RadialGradient(
          radius: 0.5,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x70140433)],
          stops: [0, 0.66, 1],
        ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
    );
  }

  /// Silver, blue, purple, gold or a turning rainbow.
  void ring(Rarity rarity) {
    const bounds = Rect.fromLTWH(0, 0, 100, 100);
    final colors = switch (rarity) {
      Rarity.common => const [Color(0xFFFFFFFF), Color(0xFFB8C2D6), Color(0xFFFFFFFF)],
      Rarity.rare => const [Color(0xFFB8F0FF), Color(0xFF1E90E8), Color(0xFFB8F0FF)],
      Rarity.epic => const [Color(0xFFF0C4FF), Color(0xFF9B2FE0), Color(0xFFF0C4FF)],
      Rarity.legendary => const [Color(0xFFFFF6B0), Color(0xFFFFA51F), Color(0xFFFFF6B0)],
      Rarity.mythic => const [
          Color(0xFFFF5DA2), Color(0xFFFFE45C), Color(0xFF5CF2C0), Color(0xFF5CB8FF), Color(0xFFC77DFF), //
          Color(0xFFFF5DA2),
        ],
    };
    final spin = rarity == Rarity.legendary || rarity == Rarity.mythic ? t * math.pi * 2 : math.pi / 4;
    c.drawCircle(const Offset(50, 50), 47.2, line(const Color(0xFF1B0B3D), 6.8));
    c.drawCircle(
      const Offset(50, 50),
      47.2,
      line(Colors.white, 5.6)..shader = SweepGradient(colors: colors, transform: GradientRotation(spin)).createShader(bounds),
    );
    const outer = Rect.fromLTWH(2, 2, 96, 96);
    c.drawArc(outer, math.pi * 0.95, math.pi * 0.6, false, line(const Color(0xD9FFFFFF), 1.6));
    c.drawArc(outer, math.pi * 0.05, math.pi * 0.75, false, line(const Color(0x661B0B3D), 1.8));
    c.drawCircle(const Offset(50, 50), 44, line(const Color(0x80140433), 1.4));
    if (rarity.index < Rarity.epic.index) return;
    // Studs on the richer rings.
    for (var i = 0; i < 4; i++) {
      final a = math.pi / 4 + i * math.pi / 2;
      final at = Offset(50 + math.cos(a) * 46, 50 + math.sin(a) * 46);
      c.drawCircle(at, 3.4, fill(colors[1]));
      c.drawCircle(at + const Offset(-1, -1), 1.3, fill(Colors.white));
    }
  }

  void rays() {
    c.save();
    c.translate(50, 55);
    c.rotate(t * math.pi * 2 / 6);
    for (var i = 0; i < 6; i++) {
      c.rotate(math.pi / 3);
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(-13, -80)
          ..lineTo(13, -80)
          ..close(),
        fill(const Color(0x38FFFFFF)),
      );
    }
    c.restore();
  }

  void star(Offset at, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * 0.32;
      final p = at + Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    c.drawPath(path..close(), fill(color));
  }

  void twinkles(int seed) {
    final rng = math.Random(seed);
    for (var i = 0; i < 7; i++) {
      // Around the rim, so they never cover a face.
      final angle = (i + rng.nextDouble() * 0.6) * math.pi * 2 / 7;
      final reach = 36 + rng.nextDouble() * 9;
      final at = Offset(50 + math.cos(angle) * reach, 50 + math.sin(angle) * reach);
      final glow = math.sin(((t * 2 + rng.nextDouble()) % 1) * math.pi);
      star(at, 5 * glow, Colors.white.withValues(alpha: glow));
    }
  }

  /// A solid shape modelled by light: a key light from the top left, shade that
  /// wraps the far side, a wet highlight and a cool light bouncing back.
  void shape(Path path, Color color) {
    final bounds = path.getBounds();
    c.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.5),
          radius: 0.95,
          colors: [CandyColors.lighten(color, 0.42), color, CandyColors.darken(color, 0.34)],
          stops: const [0, 0.52, 1],
        ).createShader(bounds),
    );
    c.save();
    c.clipPath(path);
    final side = bounds.shortestSide;
    // Shade hugging the lower edge: what makes it read as round.
    c.drawPath(
      path.shift(Offset(-side * 0.05, -side * 0.09)),
      line(CandyColors.darken(color, 0.55).withValues(alpha: 0.38), side * 0.13)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.06),
    );
    if (side > 22) {
      c.drawOval(
        Rect.fromLTWH(bounds.left + bounds.width * 0.16, bounds.top + bounds.height * 0.08, bounds.width * 0.34,
            bounds.height * 0.2),
        fill(const Color(0x80FFFFFF))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
      c.drawCircle(
        Offset(bounds.left + bounds.width * 0.24, bounds.top + bounds.height * 0.15),
        math.min(side * 0.035, 2.2),
        fill(const Color(0xE6FFFFFF)),
      );
      // Light bouncing back on the lower edge.
      c.drawPath(path.shift(const Offset(-1.8, -2.4)), line(const Color(0x66CFE4FF), 1.6));
    }
    c.restore();
    c.drawPath(path, line(Color.lerp(color, _ink, 0.68)!, 1.8));
  }

  void oval(double x, double y, double w, double h, Color color, {bool outline = true}) {
    final path = Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h));
    outline ? shape(path, color) : c.drawPath(path, fill(color));
  }

  void poly(List<double> xy, Color color, {bool outline = true}) {
    final path = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
    path.close();
    outline ? shape(path, color) : c.drawPath(path, fill(color));
  }

  /// Rounded shoulders under a head.
  void body(Color color, [Color? chest]) {
    shape(
      Path()
        ..moveTo(20, 104)
        ..quadraticBezierTo(22, 72, 50, 72)
        ..quadraticBezierTo(78, 72, 80, 104)
        ..close(),
      color,
    );
    if (chest != null) oval(50, 96, 28, 30, chest, outline: false);
  }

  void head(Color color, {double w = 66, double h = 56, double y = 52}) {
    // The shadow the head casts on the body.
    oval(50, y + 4, w, h, const Color(0x38000000), outline: false);
    oval(50, y, w, h, color);
  }

  /// Pointed ears, like a cat or a fox.
  void ears(Color color, Color inside, {double tip = 8}) {
    for (final side in [-1.0, 1.0]) {
      double x(double d) => 50 + side * d;
      poly([x(34), 46, x(30), tip, x(8), 28], color);
      poly([x(28), 36, x(27), tip + 10, x(15), 29], inside, outline: false);
    }
  }

  void roundEars(Color color, Color inside, {double r = 22, double dx = 25, double y = 28}) {
    for (final side in [-1.0, 1.0]) {
      oval(50 + side * dx, y, r, r, color);
      oval(50 + side * dx, y, r * 0.52, r * 0.52, inside, outline: false);
    }
  }

  void eyes({double y = 50, double dx = 14, double r = 6.5, Color color = _ink}) {
    // Moving avatars blink once per loop.
    final blink = t > 0.9 && t < 0.95;
    for (final side in [-1.0, 1.0]) {
      final x = 50 + side * dx;
      if (blink) {
        c.drawLine(Offset(x - r, y), Offset(x + r, y), line(color, 2.4));
        continue;
      }
      oval(x, y, r * 2, r * 2.2, color, outline: false);
      oval(x, y + r * 0.45, r * 1.4, r * 1.05, color == _ink ? const Color(0xFF6B45C9) : _white, outline: false);
      oval(x, y + r * 0.05, r * 1.05, r * 1.15, color, outline: false);
      oval(x - r * 0.3, y - r * 0.4, r * 0.8, r * 0.8, Colors.white, outline: false);
      oval(x + r * 0.35, y + r * 0.45, r * 0.4, r * 0.4, Colors.white, outline: false);
    }
  }

  void cheeks({double y = 61, double dx = 23}) {
    for (final side in [-1.0, 1.0]) {
      oval(50 + side * dx, y, 11, 7, const Color(0x99FF6B9D), outline: false);
    }
  }

  void smile({double y = 62, double w = 12}) {
    c.drawPath(
      Path()
        ..moveTo(50 - w / 2, y)
        ..quadraticBezierTo(50 - w / 4, y + 5, 50, y)
        ..quadraticBezierTo(50 + w / 4, y + 5, 50 + w / 2, y),
      line(_ink, 2.2),
    );
  }

  void nose({double y = 58, Color color = _ink}) => oval(50, y, 8, 5.5, color, outline: false);

  void crown(double y, [double s = 1]) {
    poly([
      50 - 18 * s, y, 50 - 22 * s, y - 20 * s, 50 - 9 * s, y - 10 * s, 50, y - 24 * s, //
      50 + 9 * s, y - 10 * s, 50 + 22 * s, y - 20 * s, 50 + 18 * s, y,
    ], CandyColors.gold);
    oval(50, y - 6 * s, 7 * s, 7 * s, CandyColors.pink);
  }

  /// A band of ground or water with a wavy top.
  void hill(double y, double lift, Color color, {double shift = 0}) {
    c.drawPath(
      Path()
        ..moveTo(-10, y)
        ..quadraticBezierTo(20 + shift, y - lift, 50 + shift, y)
        ..quadraticBezierTo(80 + shift, y + lift, 110, y - lift / 3)
        ..lineTo(110, 110)
        ..lineTo(-10, 110)
        ..close(),
      fill(color),
    );
  }

  void sun(double x, double y, double r, Color color) {
    oval(x, y, r * 3, r * 3, color.withValues(alpha: 0.25), outline: false);
    oval(x, y, r * 2, r * 2, color, outline: false);
  }

  void cloud(double x, double y, double s) {
    final paint = const Color(0xE6FFFFFF);
    oval(x, y, 20 * s, 11 * s, paint, outline: false);
    oval(x - 6 * s, y + 2 * s, 14 * s, 8 * s, paint, outline: false);
    oval(x + 4 * s, y - 4 * s, 12 * s, 11 * s, paint, outline: false);
  }

  void pine(double x, double y, double s, Color color) {
    c.drawRect(Rect.fromLTWH(x - 2 * s, y - 4 * s, 4 * s, 8 * s), fill(const Color(0xFF7A4A21)));
    for (var i = 0; i < 3; i++) {
      final base = y - i * 8 * s;
      final w = (13 - i * 3) * s;
      poly([x - w, base, x, base - 14 * s, x + w, base], color);
    }
  }
}

typedef _Draw = void Function(_Art a);

const _white = Color(0xFFFFFFFF);

final Map<String, _Draw> _drawings = {
  // ── Characters ──────────────────────────────────────────────────────
  'geo_circle': (a) {
    // Cat.
    const fur = Color(0xFFFFA94D);
    a.body(fur, const Color(0xFFFFE3C2));
    a.ears(fur, const Color(0xFFFF8FB1));
    a.head(fur);
    for (final x in [42.0, 50.0, 58.0]) {
      a.c.drawLine(Offset(x, 27), Offset(x, 34), _Art.line(const Color(0xFFD9741E), 3));
    }
    a.oval(50, 63, 30, 19, const Color(0xFFFFF1DF), outline: false);
    a.eyes();
    a.nose(color: const Color(0xFFE0527B));
    a.smile(y: 63);
    a.cheeks();
    for (final side in [-1.0, 1.0]) {
      for (final dy in [-2.0, 4.0]) {
        a.c.drawLine(Offset(50 + side * 24, 62 + dy / 2), Offset(50 + side * 40, 60 + dy), _Art.line(_ink, 1.2));
      }
    }
  },
  'geo_square': (a) {
    // Puppy.
    const fur = Color(0xFFE9B97A);
    const ear = Color(0xFF9C5B2E);
    a.body(fur, const Color(0xFFFFF1DF));
    a.head(fur);
    a.oval(19, 52, 20, 38, ear);
    a.oval(81, 52, 20, 38, ear);
    a.oval(63, 47, 24, 24, const Color(0xFFC98A4B), outline: false);
    a.oval(50, 64, 32, 24, const Color(0xFFFFF1DF), outline: false);
    a.eyes(y: 48);
    a.nose(y: 58);
    a.oval(50, 72, 10, 11, const Color(0xFFFF6B8A));
    a.smile(y: 64, w: 18);
  },
  'geo_triangle': (a) {
    // Frog.
    const skin = Color(0xFF6BCB4E);
    a.body(skin, const Color(0xFFE4F7B0));
    a.head(skin, w: 76, h: 52, y: 58);
    for (final x in [30.0, 70.0]) {
      a.oval(x, 34, 28, 28, skin);
      a.oval(x, 34, 18, 18, _white, outline: false);
    }
    a.eyes(y: 35, dx: 20, r: 5.5);
    a.c.drawArc(const Rect.fromLTWH(28, 45, 44, 27), 0.25, math.pi - 0.5, false, _Art.line(_ink, 2.6));
    a.cheeks(y: 62, dx: 27);
  },
  'geo_hex': (a) {
    // Penguin.
    const coat = Color(0xFF2E3A5F);
    a.body(coat, _white);
    a.head(coat, w: 68, h: 62, y: 49);
    a.oval(38, 52, 30, 34, _white, outline: false);
    a.oval(62, 52, 30, 34, _white, outline: false);
    a.oval(50, 62, 36, 24, _white, outline: false);
    a.eyes(y: 50, dx: 12);
    a.poly([41, 59, 59, 59, 50, 69], const Color(0xFFFFA41B));
    a.cheeks(y: 62, dx: 21);
    a.poly([22, 78, 78, 78, 70, 87, 30, 87], CandyColors.red);
  },
  'geo_diamond': (a) {
    // Panda.
    a.body(const Color(0xFF2B2B38), _white);
    a.roundEars(const Color(0xFF2B2B38), const Color(0xFF4A4A5C));
    a.head(_white);
    a.oval(35, 51, 21, 24, const Color(0xFF2B2B38), outline: false);
    a.oval(65, 51, 21, 24, const Color(0xFF2B2B38), outline: false);
    a.eyes(dx: 14, r: 5);
    a.nose(y: 62);
    a.smile(y: 66);
    a.cheeks(y: 65);
  },
  'element_fire': (a) {
    // Fox.
    const fur = Color(0xFFF4701F);
    a.body(fur, _white);
    a.ears(fur, _ink, tip: 5);
    a.head(fur, w: 70);
    a.poly([16, 55, 50, 82, 84, 55, 66, 58, 50, 48, 34, 58], _white, outline: false);
    a.eyes(y: 50, dx: 15);
    a.nose(y: 66);
    a.smile(y: 70, w: 10);
  },
  'element_rune': (a) {
    // Owl.
    const feathers = Color(0xFF9A6B45);
    a.body(feathers, const Color(0xFFF3D9B1));
    a.poly([18, 42, 18, 12, 42, 28], feathers);
    a.poly([82, 42, 82, 12, 58, 28], feathers);
    a.head(feathers, h: 60, y: 51);
    for (final x in [35.0, 65.0]) {
      a.oval(x, 48, 28, 28, const Color(0xFFFFE9C4));
      a.oval(x, 48, 18, 18, const Color(0xFFFFC83D), outline: false);
    }
    a.eyes(y: 48, dx: 15, r: 5);
    a.poly([44, 60, 56, 60, 50, 72], const Color(0xFFFFA41B));
  },
  'element_crystal': (a) {
    // Bunny.
    const fur = Color(0xFFFFF4F8);
    a.body(fur, const Color(0xFFFFD6E5));
    for (final x in [35.0, 65.0]) {
      a.oval(x, 21, 17, 42, fur);
      a.oval(x, 21, 8, 30, const Color(0xFFFF9DBB), outline: false);
    }
    a.head(fur, h: 52, y: 56);
    a.eyes(y: 53);
    a.nose(y: 62, color: const Color(0xFFE0527B));
    a.smile(y: 66);
    a.cheeks(y: 64);
    a.poly([50, 78, 36, 72, 36, 86], CandyColors.pink);
    a.poly([50, 78, 64, 72, 64, 86], CandyColors.pink);
  },
  'char_koala': (a) {
    const fur = Color(0xFFAEB8C6);
    a.body(fur, const Color(0xFFE9EDF3));
    a.roundEars(fur, const Color(0xFFF6C9D8), r: 32, dx: 30, y: 36);
    a.head(fur);
    a.eyes(y: 49, dx: 16, r: 5);
    a.oval(50, 59, 15, 20, const Color(0xFF3C3F52));
    a.smile(y: 72, w: 10);
    a.cheeks(y: 63);
  },
  'theme_cyber': (a) {
    // Robot.
    const metal = Color(0xFFC9D6E8);
    a.body(const Color(0xFF6E7FA3), const Color(0xFF39E6FF));
    a.c.drawLine(const Offset(50, 27), const Offset(50, 13), _Art.line(_ink, 3));
    a.oval(50, 12, 11, 11, CandyColors.red);
    a.oval(18, 52, 12, 20, const Color(0xFFFF5DA2));
    a.oval(82, 52, 12, 20, const Color(0xFFFF5DA2));
    a.shape(Path()..addRRect(RRect.fromLTRBR(20, 26, 80, 76, const Radius.circular(18))), metal);
    a.shape(Path()..addRRect(RRect.fromLTRBR(28, 37, 72, 63, const Radius.circular(12))), const Color(0xFF14213D));
    a.eyes(y: 49, dx: 11, r: 5, color: const Color(0xFF39E6FF));
    a.smile(y: 69, w: 16);
  },
  'theme_cosmic': (a) {
    // Astronaut.
    for (var i = 0; i < 12; i++) {
      a.star(Offset((i * 37 % 96) + 2, (i * 53 % 70) + 4), 2.2, _white);
    }
    a.body(const Color(0xFFEDF1FA), const Color(0xFFFF9F43));
    a.oval(50, 48, 70, 66, const Color(0xFFEDF1FA));
    a.oval(50, 50, 52, 46, const Color(0xFF24386E));
    a.oval(50, 54, 42, 36, const Color(0xFFFFD3A8), outline: false);
    a.eyes(y: 52, dx: 10, r: 5);
    a.smile(y: 63);
    a.cheeks(y: 62, dx: 15);
    a.c.drawArc(const Rect.fromLTWH(30, 32, 40, 34), math.pi * 1.1, math.pi * 0.35, false,
        _Art.line(const Color(0xB3FFFFFF), 4));
  },
  'theme_glitch': (a) {
    // Alien.
    const skin = Color(0xFF7DF0B2);
    a.body(const Color(0xFF7B3FE4), const Color(0xFFB892FF));
    for (final side in [-1.0, 1.0]) {
      a.c.drawLine(Offset(50 + side * 16, 30), Offset(50 + side * 28, 12), _Art.line(_ink, 3));
      a.oval(50 + side * 28, 12, 10, 10, CandyColors.pink);
    }
    a.head(skin, w: 70, h: 58, y: 51);
    a.eyes(y: 50, dx: 16, r: 9.5);
    a.oval(50, 33, 11, 12, _white);
    a.oval(50, 33, 5, 6, _ink, outline: false);
    a.smile(y: 68, w: 14);
  },
  'theme_crown': (a) {
    // Lion king.
    const fur = Color(0xFFFFC85C);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      a.oval(50 + math.cos(angle) * 31, 55 + math.sin(angle) * 29, 25, 25, const Color(0xFFD9741E));
    }
    a.roundEars(fur, const Color(0xFFFF9DBB), r: 16, dx: 22, y: 34);
    a.head(fur, w: 56, h: 50, y: 56);
    a.oval(50, 67, 28, 20, const Color(0xFFFFEBC2), outline: false);
    a.eyes(y: 53, dx: 12, r: 5.5);
    a.nose(y: 63, color: const Color(0xFF8A4B22));
    a.smile(y: 68);
    a.crown(31, 0.8);
  },
  'char_ninja': (a) {
    const suit = Color(0xFF2B2D45);
    a.body(suit, CandyColors.red);
    a.head(suit, h: 62, y: 49);
    a.shape(Path()..addRRect(RRect.fromLTRBR(23, 39, 77, 61, const Radius.circular(11))), const Color(0xFFFFD3A8));
    a.eyes(y: 51, dx: 12, r: 5);
    a.c.drawLine(const Offset(30, 40), const Offset(45, 46), _Art.line(_ink, 3));
    a.c.drawLine(const Offset(70, 40), const Offset(55, 46), _Art.line(_ink, 3));
    a.shape(Path()..addRect(const Rect.fromLTRB(18, 27, 82, 37)), CandyColors.red);
    a.poly([80, 30, 97, 22, 92, 36], CandyColors.red);
    a.poly([80, 34, 96, 46, 84, 44], CandyColors.red);
  },
  'legend_dragon': (a) {
    const scales = Color(0xFF2FBF8F);
    final flap = a.wave() * 6;
    for (final side in [-1.0, 1.0]) {
      double x(double d) => 50 + side * d;
      a.poly([x(20), 70, x(50), 36 + flap, x(46), 62 + flap / 2, x(40), 58, x(36), 80], const Color(0xFFFF6B6B));
    }
    a.body(scales, const Color(0xFFFFE08A));
    a.poly([30, 36, 20, 8, 44, 28], CandyColors.gold);
    a.poly([70, 36, 80, 8, 56, 28], CandyColors.gold);
    a.head(scales, w: 62, h: 52);
    a.oval(50, 66, 40, 26, const Color(0xFF8CE8C4));
    a.eyes(y: 47, dx: 14);
    a.oval(43, 62, 4, 6, _ink, outline: false);
    a.oval(57, 62, 4, 6, _ink, outline: false);
    a.smile(y: 70, w: 18);
    a.poly([39, 71, 43, 78, 47, 72], _white);
    // Breath of fire.
    final flame = 1 + a.wave(0.2) * 0.25;
    a.poly([62, 74, 80 + 8 * flame, 74, 74, 80, 84 + 8 * flame, 86, 66, 84], const Color(0xFFFF8A1F), outline: false);
    a.poly([62, 76, 76 * flame, 80, 66, 82], CandyColors.gold, outline: false);
  },
  'legend_phoenix': (a) {
    final flap = a.wave() * 8;
    for (final (grow, color) in [(1.0, const Color(0xFFFF4D2E)), (0.72, const Color(0xFFFF9A1F))]) {
      for (final side in [-1.0, 1.0]) {
        double x(double d) => 50 + side * d * grow;
        a.poly([
          x(8), 62, x(48), 18 + flap, x(40), 40 + flap, x(50), 46 + flap / 2, x(36), 56, x(44), 68, x(20), 74,
        ], color);
      }
    }
    for (var i = -1; i <= 1; i++) {
      final sway = a.wave(i * 0.15) * 4;
      a.poly([50 + i * 9, 34, 50 + i * 17 + sway, 6 + i.abs() * 6.0, 50 + i * 2, 28], CandyColors.gold);
    }
    a.oval(50, 74, 30, 34, const Color(0xFFFF9A1F));
    a.oval(50, 48, 40, 38, const Color(0xFFFFB02E));
    a.eyes(y: 46, dx: 9, r: 5);
    a.poly([44, 55, 56, 55, 50, 66], CandyColors.gold);
    a.cheeks(y: 56, dx: 15);
  },
  'legend_unicorn': (a) {
    const coat = Color(0xFFFFF7FF);
    const mane = [Color(0xFFFF6FB0), Color(0xFFB57CFF), Color(0xFF5FC8FF), Color(0xFF7EE081)];
    a.body(coat);
    for (var i = 0; i < 4; i++) {
      a.oval(79 + a.wave(i * 0.2) * 3, 34 + i * 13.0, 22, 22, mane[i]);
    }
    a.ears(coat, const Color(0xFFFF9DBB), tip: 14);
    a.head(coat, w: 60);
    a.poly([43, 28, 50, 0, 57, 28], CandyColors.gold);
    a.c.drawLine(const Offset(45, 20), const Offset(55, 16), _Art.line(const Color(0xFFB9731E), 1.6));
    for (var i = 0; i < 3; i++) {
      a.oval(30 + i * 10.0, 30 + i * 2.0, 17, 14, mane[i]);
    }
    a.oval(50, 68, 34, 22, const Color(0xFFFFDCEB), outline: false);
    a.eyes(y: 51);
    a.smile(y: 70, w: 14);
    a.cheeks(y: 63);
  },
  'mythic_eternity': (a) {
    // Celestial spirit with an orbiting halo.
    const glow = Color(0xFFFFF3B0);
    a.oval(50, 55, 76 + a.wave() * 6, 76 + a.wave() * 6, const Color(0x55FFF3B0), outline: false);
    a.body(const Color(0xFF8E5CF7), CandyColors.gold);
    a.head(glow, w: 54, h: 50, y: 54);
    a.eyes(y: 54, dx: 12);
    a.smile(y: 66);
    a.cheeks(y: 64, dx: 18);
    a.crown(34, 0.85);
    for (var i = 0; i < 3; i++) {
      final angle = (a.t + i / 3) * math.pi * 2;
      final at = Offset(50 + math.cos(angle) * 40, 80 + math.sin(angle) * 8);
      a.oval(at.dx, at.dy, 10, 10, [CandyColors.pink, CandyColors.blue, CandyColors.green][i]);
    }
  },

  // ── Landscapes ──────────────────────────────────────────────────────
  'land_beach': (a) {
    a.sun(72, 26, 11, const Color(0xFFFFE45C));
    a.cloud(28, 22, 0.9);
    a.hill(56, 3, const Color(0xFF1FA7E0));
    a.hill(64, 4, const Color(0xFF52CBEF), shift: 8);
    a.hill(76, 8, const Color(0xFFFFE0A3));
    a.c.drawPath(
      Path()
        ..moveTo(28, 82)
        ..quadraticBezierTo(24, 60, 36, 40),
      _Art.line(const Color(0xFF8A5A2B), 5),
    );
    for (final (dx, dy) in [(-22.0, 4.0), (-16.0, -12.0), (4.0, -16.0), (22.0, -4.0), (18.0, 12.0)]) {
      a.c.drawPath(
        Path()
          ..moveTo(36, 40)
          ..quadraticBezierTo(36 + dx * 0.6, 40 + dy - 10, 36 + dx, 40 + dy)
          ..quadraticBezierTo(36 + dx * 0.4, 40 + dy * 0.5, 36, 40),
        _Art.fill(const Color(0xFF2EAA4A)),
      );
    }
  },
  'land_forest': (a) {
    a.sun(50, 30, 12, const Color(0xFFFFF3B0));
    a.hill(60, 12, const Color(0xFF7FD36B));
    for (final x in [14.0, 34.0, 68.0, 88.0]) {
      a.pine(x, 66, 0.9, const Color(0xFF2E9E57));
    }
    a.hill(74, 7, const Color(0xFF4CB04A), shift: -8);
    a.pine(26, 86, 1.25, const Color(0xFF1F7D45));
    a.pine(74, 90, 1.45, const Color(0xFF1F7D45));
    a.poly([44, 100, 49, 74, 53, 74, 66, 100], const Color(0xFFF2D49B), outline: false);
  },
  'element_frost': (a) {
    // Snowy mountain.
    a.cloud(76, 22, 0.8);
    a.poly([-8, 82, 30, 30, 66, 82], const Color(0xFF6C86C9));
    a.poly([30, 30, 19, 45, 27, 42, 32, 49, 37, 42, 41, 46], _white, outline: false);
    a.poly([28, 84, 66, 38, 110, 84], const Color(0xFF8EA8E0));
    a.poly([66, 38, 55, 51, 63, 49, 69, 55, 73, 49, 77, 51], _white, outline: false);
    a.hill(76, 8, const Color(0xFFEAF6FF));
    a.pine(20, 88, 0.9, const Color(0xFF2F7D74));
    a.pine(82, 86, 0.75, const Color(0xFF2F7D74));
    for (var i = 0; i < 14; i++) {
      a.oval((i * 41 % 94) + 3, (i * 29 % 66) + 6, 2.6, 2.6, _white, outline: false);
    }
  },
  'element_neon': (a) {
    // Night city.
    a.sun(70, 28, 11, const Color(0xFFFF5DB1));
    const walls = [Color(0xFF2B1B63), Color(0xFF3C2380), Color(0xFF24164F)];
    const lights = [Color(0xFF39E6FF), Color(0xFFFFE45C), Color(0xFFFF5DB1)];
    for (var i = 0; i < 6; i++) {
      final left = i * 17.0 - 2;
      final top = [52.0, 34.0, 60.0, 44.0, 56.0, 38.0][i];
      a.c.drawRect(Rect.fromLTWH(left, top, 15, 100 - top), _Art.fill(walls[i % 3]));
      for (var y = top + 5; y < 82; y += 8) {
        for (var x = left + 3; x < left + 13; x += 6) {
          a.c.drawRect(Rect.fromLTWH(x, y, 3, 4), _Art.fill(lights[(i + y.toInt()) % 3]));
        }
      }
    }
    a.c.drawRect(const Rect.fromLTWH(0, 84, 100, 16), _Art.fill(const Color(0xFF160D36)));
    for (var x = 6.0; x < 100; x += 22) {
      a.c.drawLine(Offset(x, 92), Offset(x + 10, 92), _Art.line(const Color(0xFF39E6FF), 2.4));
    }
  },
  'land_desert': (a) {
    a.sun(30, 30, 13, const Color(0xFFFFF0A8));
    a.poly([44, 70, 66, 40, 90, 70], const Color(0xFFD98A3D));
    a.poly([66, 40, 90, 70, 72, 70], const Color(0xFFB96B2C), outline: false);
    a.hill(68, 8, const Color(0xFFF6BE5E));
    a.hill(80, 10, const Color(0xFFE9A445), shift: 12);
    const cactus = Color(0xFF2E9E57);
    a.shape(Path()..addRRect(RRect.fromLTRBR(20, 56, 30, 88, const Radius.circular(5))), cactus);
    a.shape(Path()..addRRect(RRect.fromLTRBR(11, 62, 19, 76, const Radius.circular(4))), cactus);
    a.shape(Path()..addRRect(RRect.fromLTRBR(31, 66, 39, 78, const Radius.circular(4))), cactus);
  },
  'land_sakura': (a) {
    a.sun(50, 42, 17, const Color(0xFFFF8FA3));
    a.poly([2, 80, 50, 40, 98, 80], const Color(0xFF7A6FB8));
    a.poly([50, 40, 36, 52, 44, 50, 50, 56, 57, 50, 64, 52], _white, outline: false);
    a.hill(76, 6, const Color(0xFF8BD17C));
    // Torii gate.
    const red = Color(0xFFE5484D);
    for (final x in [38.0, 58.0]) {
      a.c.drawRect(Rect.fromLTWH(x, 66, 4, 22), _Art.fill(red));
    }
    a.c.drawRect(const Rect.fromLTWH(31, 64, 38, 5), _Art.fill(red));
    a.c.drawRect(const Rect.fromLTWH(35, 73, 30, 3), _Art.fill(red));
    for (final (x, y, r) in [(8.0, 18.0, 30.0), (24.0, 8.0, 22.0), (92.0, 24.0, 26.0), (80.0, 10.0, 18.0)]) {
      a.oval(x, y, r, r * 0.8, const Color(0xFFFFB7D0), outline: false);
    }
    for (var i = 0; i < 9; i++) {
      a.oval((i * 43 % 90) + 5, (i * 31 % 60) + 20, 4, 2.6, const Color(0xFFFF8FB8), outline: false);
    }
  },
  'legend_eclipse': (a) {
    for (var i = 0; i < 14; i++) {
      a.star(Offset((i * 37 % 96) + 2, (i * 23 % 56) + 3), 1.8, _white);
    }
    final pulse = 1 + a.wave() * 0.08;
    a.oval(50, 40, 62 * pulse, 62 * pulse, const Color(0x40FF8A1F), outline: false);
    a.c.save();
    a.c.translate(50, 40);
    a.c.rotate(a.t * math.pi * 2 / 8);
    for (var i = 0; i < 8; i++) {
      a.c.rotate(math.pi / 4);
      a.poly([-4, -22, 0, -36 * pulse, 4, -22], const Color(0xFFFFB02E), outline: false);
    }
    a.c.restore();
    a.oval(50, 40, 44, 44, const Color(0xFFFFD34D), outline: false);
    a.oval(50 + a.wave(0.25) * 4, 40, 39, 39, const Color(0xFF14092B), outline: false);
    a.hill(78, 12, const Color(0xFF3A1C5C));
    a.hill(88, 8, const Color(0xFF1E0D36), shift: 10);
  },
  'legend_void': (a) {
    // Spinning galaxy.
    for (var i = 0; i < 18; i++) {
      a.oval((i * 37 % 96) + 2, (i * 61 % 96) + 2, 1.8, 1.8, _white, outline: false);
    }
    a.c.save();
    a.c.translate(50, 50);
    a.c.rotate(a.t * math.pi * 2);
    for (var arm = 0; arm < 2; arm++) {
      for (var i = 0; i < 26; i++) {
        final angle = arm * math.pi + i * 0.24;
        final reach = 5 + i * 1.6;
        a.oval(math.cos(angle) * reach, math.sin(angle) * reach, 10 - i * 0.28, 10 - i * 0.28,
            Color.lerp(const Color(0xFFFFE3FF), const Color(0xFF5B7CFF), i / 26)!, outline: false);
      }
    }
    a.c.restore();
    a.oval(50, 50, 16, 16, const Color(0xFFFFF6C9), outline: false);
  },
  'legend_aurora': (a) {
    for (var i = 0; i < 14; i++) {
      a.star(Offset((i * 47 % 96) + 2, (i * 19 % 46) + 3), 1.6, _white);
    }
    const bands = [Color(0x9964FFB4), Color(0x8854D8FF), Color(0x88C77DFF)];
    for (var i = 0; i < 3; i++) {
      final sway = a.wave(i * 0.3) * 9;
      a.c.drawPath(
        Path()
          ..moveTo(-8, 34 + i * 10)
          ..cubicTo(24, 6 + i * 10 + sway, 56, 54 + i * 8 - sway, 108, 20 + i * 11),
        _Art.line(bands[i], 11),
      );
    }
    a.poly([-8, 84, 28, 52, 60, 84], const Color(0xFF28406E));
    a.poly([34, 86, 72, 48, 110, 86], const Color(0xFF1D2F57));
    a.hill(80, 7, const Color(0xFFCFE6FF));
    a.pine(18, 92, 0.9, const Color(0xFF16324A));
    a.pine(84, 90, 1.0, const Color(0xFF16324A));
  },
  'mythic_aether': (a) {
    // Floating island with a waterfall.
    a.cloud((a.t * 130) - 15, 24, 0.9);
    a.cloud(((a.t + 0.5) % 1 * 130) - 15, 80, 1.1);
    a.c.save();
    a.c.translate(0, a.wave() * 3);
    a.poly([18, 54, 82, 54, 66, 68, 56, 86, 44, 72, 30, 68], const Color(0xFF9A6B45));
    a.oval(50, 54, 66, 18, const Color(0xFF6BD158));
    a.pine(34, 52, 0.85, const Color(0xFF2E9E57));
    a.shape(Path()..addRect(const Rect.fromLTRB(54, 34, 68, 53)), const Color(0xFFFFF1DF));
    a.poly([50, 36, 61, 21, 72, 36], const Color(0xFFE5486B));
    a.c.drawLine(const Offset(72, 58), const Offset(72, 92), _Art.line(const Color(0xFF7FE3FF), 6));
    for (var i = 0; i < 4; i++) {
      a.oval(72, 60 + ((a.t * 3 + i / 4) % 1) * 30, 3, 6, _white, outline: false);
    }
    a.c.restore();
  },
  'mythic_ocean': (a) {
    // Cosmic whale.
    for (var i = 0; i < 16; i++) {
      a.star(Offset((i * 37 % 96) + 2, (i * 53 % 94) + 3), 1.8, _white);
    }
    a.c.save();
    a.c.translate(0, a.wave() * 4);
    const skin = Color(0xFF4F8DFF);
    final tail = a.wave(0.25) * 5;
    a.poly([74, 54, 94, 34 + tail, 90, 48 + tail, 99, 54 + tail, 80, 62], skin);
    a.shape(
      Path()
        ..moveTo(10, 58)
        ..cubicTo(12, 28, 62, 28, 84, 56)
        ..cubicTo(66, 84, 16, 86, 10, 58)
        ..close(),
      skin,
    );
    a.c.drawPath(
      Path()
        ..moveTo(12, 64)
        ..cubicTo(30, 70, 56, 68, 74, 66)
        ..cubicTo(56, 82, 22, 82, 12, 64)
        ..close(),
      _Art.fill(const Color(0xFFBFE6FF)),
    );
    a.oval(28, 55, 9, 10, _ink, outline: false);
    a.oval(26.5, 53, 3.5, 3.5, _white, outline: false);
    a.oval(38, 62, 9, 6, const Color(0x99FF6B9D), outline: false);
    for (var i = -2; i <= 2; i++) {
      final p = (a.t * 2 + i.abs() / 5) % 1;
      a.oval(38 + i * 7 * p, 36 - p * 24 + i.abs() * 4 * p, 5 * (1 - p) + 1.5, 5 * (1 - p) + 1.5,
          const Color(0xFFBFF4FF), outline: false);
    }
    a.c.restore();
  },
  'mythic_volcano': (a) {
    for (var i = 0; i < 3; i++) {
      final p = (a.t + i / 3) % 1;
      a.oval(50 + a.wave(i / 3) * 8, 36 - p * 32, 12 + p * 18, 12 + p * 14,
          const Color(0xFF5B4668).withValues(alpha: 1 - p), outline: false);
    }
    for (var i = 0; i < 10; i++) {
      final p = (a.t * 2 + i / 10) % 1;
      final side = (i - 4.5) / 4.5;
      a.oval(50 + side * 34 * p, 38 - 46 * p + 52 * p * p, 5, 5, i.isEven ? CandyColors.gold : const Color(0xFFFF6B1F),
          outline: false);
    }
    a.poly([2, 92, 38, 38, 62, 38, 98, 92], const Color(0xFF53283F));
    a.oval(50, 38, 24, 8, const Color(0xFFFFB02E));
    a.poly([40, 40, 46, 62, 42, 78, 50, 70, 53, 50, 60, 66, 60, 40], const Color(0xFFFF6B1F), outline: false);
    a.hill(86, 6 + a.wave() * 2, const Color(0xFFFF8A1F));
    a.hill(93, 4, const Color(0xFFE5421F), shift: a.wave(0.3) * 10);
  },

  // ── More characters ─────────────────────────────────────────────────
  'char_chick': (a) {
    const down = Color(0xFFFFD93D);
    a.body(down, const Color(0xFFFFF0A8));
    for (final dx in [-8.0, 0.0, 8.0]) {
      a.oval(50 + dx, 24 - (dx == 0 ? 5 : 0), 9, 15, down);
    }
    a.head(down, h: 58);
    a.eyes(y: 49);
    a.poly([41, 58, 50, 54, 59, 58, 50, 68], const Color(0xFFFF8A1F));
    a.cheeks(y: 61);
    // A piece of shell left on top.
    a.poly([30, 34, 36, 22, 42, 30, 47, 20, 52, 31, 48, 34], _white);
  },
  'char_pig': (a) {
    const skin = Color(0xFFFF9DB8);
    a.body(skin, const Color(0xFFFFD0DC));
    a.ears(skin, const Color(0xFFE5628A), tip: 18);
    a.head(skin, w: 70);
    a.eyes(y: 47, dx: 17);
    a.oval(50, 62, 30, 21, const Color(0xFFFF7FA3));
    a.oval(44, 62, 5, 9, const Color(0xFF8A2B4E), outline: false);
    a.oval(56, 62, 5, 9, const Color(0xFF8A2B4E), outline: false);
    a.smile(y: 74, w: 10);
    a.cheeks(y: 61, dx: 27);
  },
  'char_monkey': (a) {
    const fur = Color(0xFF9C5B34);
    const face = Color(0xFFFFD9B0);
    a.body(fur, face);
    a.roundEars(fur, face, r: 26, dx: 33, y: 52);
    a.head(fur, w: 62, h: 58);
    a.oval(39, 48, 26, 26, face, outline: false);
    a.oval(61, 48, 26, 26, face, outline: false);
    a.oval(50, 64, 44, 30, face, outline: false);
    a.eyes(y: 49, dx: 11);
    a.nose(y: 59, color: const Color(0xFF6B3A1F));
    a.smile(y: 66, w: 20);
    a.cheeks(y: 63, dx: 20);
  },
  'char_bear': (a) {
    const fur = Color(0xFFB9763F);
    a.body(fur, const Color(0xFFFFDFB8));
    a.roundEars(fur, const Color(0xFFFFC08A), r: 24);
    a.head(fur, w: 68);
    a.oval(50, 64, 32, 23, const Color(0xFFFFE3C2));
    a.eyes(y: 48);
    a.nose(y: 59);
    a.smile(y: 66);
    a.cheeks(y: 60);
    a.poly([50, 80, 37, 73, 37, 88], CandyColors.blue);
    a.poly([50, 80, 63, 73, 63, 88], CandyColors.blue);
  },
  'char_tiger': (a) {
    const fur = Color(0xFFFF9526);
    a.body(fur, _white);
    a.roundEars(fur, const Color(0xFFFFD0A0), r: 23);
    a.head(fur, w: 72);
    a.poly([43, 25, 50, 40, 57, 25], _ink, outline: false);
    for (final side in [-1.0, 1.0]) {
      for (final y in [45.0, 56.0]) {
        a.poly([50 + side * 35, y - 4, 50 + side * 23, y, 50 + side * 35, y + 3], _ink, outline: false);
      }
    }
    a.oval(50, 65, 34, 22, _white, outline: false);
    a.eyes(y: 49);
    a.nose(y: 60, color: const Color(0xFFC2395E));
    a.smile(y: 66);
    a.cheeks(y: 62, dx: 22);
  },
  'char_axolotl': (a) {
    const skin = Color(0xFFFFA6C9);
    for (final side in [-1.0, 1.0]) {
      for (final (dx, y) in [(34.0, 30.0), (40.0, 46.0), (38.0, 63.0)]) {
        a.c.drawLine(Offset(50 + side * 22, 52), Offset(50 + side * dx, y), _Art.line(const Color(0xFFE8528F), 6));
        a.oval(50 + side * dx, y, 11, 11, const Color(0xFFFF6FA8));
      }
    }
    a.body(skin, const Color(0xFFFFD9E8));
    a.head(skin, w: 66, h: 50, y: 54);
    a.eyes(y: 52, dx: 18, r: 5.5);
    a.smile(y: 62, w: 22);
    a.cheeks(y: 63, dx: 24);
  },
  'char_raccoon': (a) {
    const fur = Color(0xFF9AA0AE);
    const mask = Color(0xFF34364A);
    a.body(fur, const Color(0xFFE9EBF0));
    a.ears(fur, mask, tip: 14);
    a.head(fur, w: 70);
    a.oval(34, 49, 29, 21, mask, outline: false);
    a.oval(66, 49, 29, 21, mask, outline: false);
    a.oval(50, 65, 34, 22, _white, outline: false);
    a.eyes(y: 49, dx: 15, r: 6, color: const Color(0xFF14131F));
    a.nose(y: 60);
    a.smile(y: 66);
  },
  'char_deer': (a) {
    const fur = Color(0xFFCE8748);
    const horn = Color(0xFF8A5530);
    for (final side in [-1.0, 1.0]) {
      double x(double d) => 50 + side * d;
      a.c.drawLine(Offset(x(10), 32), Offset(x(24), 9), _Art.line(horn, 4.5));
      a.c.drawLine(Offset(x(18), 19), Offset(x(33), 15), _Art.line(horn, 4));
      a.oval(x(35), 41, 24, 14, fur);
    }
    a.body(fur, const Color(0xFFFFE9CF));
    a.head(fur, w: 58, h: 56, y: 54);
    a.oval(50, 68, 30, 22, const Color(0xFFFFF0DC), outline: false);
    for (final (x, y) in [(42.0, 34.0), (50.0, 30.0), (58.0, 34.0)]) {
      a.oval(x, y, 4.5, 4.5, _white, outline: false);
    }
    a.eyes(y: 51, dx: 13);
    a.nose(y: 65, color: const Color(0xFF6B2F1F));
    a.smile(y: 71, w: 10);
    a.cheeks(y: 62, dx: 19);
  },
  'char_pirate': (a) {
    const skin = Color(0xFFFFCFA3);
    a.body(const Color(0xFFD93A4A), _white);
    a.head(skin, w: 60, y: 54);
    a.shape(
      Path()
        ..moveTo(17, 40)
        ..quadraticBezierTo(50, -4, 83, 40)
        ..quadraticBezierTo(50, 30, 17, 40)
        ..close(),
      const Color(0xFF2B2D45),
    );
    a.oval(50, 24, 13, 12, _white);
    a.c.drawLine(const Offset(19, 38), const Offset(82, 57), _Art.line(_ink, 2.4));
    a.eyes(y: 52, dx: 13, r: 5.5);
    a.oval(63, 52, 18, 16, const Color(0xFF1D1B2E));
    a.smile(y: 66, w: 18);
    a.cheeks(y: 63, dx: 19);
    a.oval(18, 66, 9, 11, CandyColors.gold);
  },
  'char_wizard': (a) {
    const hat = Color(0xFF3D4FD1);
    const skin = Color(0xFFFFD3A8);
    a.body(hat, CandyColors.gold);
    a.head(skin, w: 54, h: 48, y: 57);
    a.shape(
      Path()
        ..moveTo(24, 66)
        ..quadraticBezierTo(50, 112, 76, 66)
        ..quadraticBezierTo(50, 80, 24, 66)
        ..close(),
      const Color(0xFFF1F3FA),
    );
    a.poly([22, 44, 46, 12, 70, 2, 63, 20, 78, 44], hat);
    a.shape(Path()..addRRect(RRect.fromLTRBR(14, 39, 86, 49, const Radius.circular(5))), hat);
    a.star(const Offset(48, 27), 8, CandyColors.gold);
    a.star(const Offset(61, 17), 4, _white);
    a.eyes(y: 57, dx: 11, r: 5);
    a.smile(y: 68, w: 10);
    a.cheeks(y: 66, dx: 18);
  },
  'char_mermaid': (a) {
    const hair = Color(0xFFFF5E8E);
    const skin = Color(0xFFFFD6B8);
    a.oval(50, 54, 78, 76, hair);
    a.oval(18, 78, 24, 30, hair);
    a.oval(82, 78, 24, 30, hair);
    a.body(skin);
    a.oval(38, 89, 21, 17, const Color(0xFF9B6BFF));
    a.oval(62, 89, 21, 17, const Color(0xFF9B6BFF));
    a.head(skin, w: 54, h: 52, y: 52);
    a.shape(
      Path()
        ..moveTo(22, 48)
        ..quadraticBezierTo(24, 18, 56, 22)
        ..quadraticBezierTo(76, 25, 78, 46)
        ..quadraticBezierTo(60, 44, 52, 30)
        ..quadraticBezierTo(42, 46, 22, 48)
        ..close(),
      hair,
    );
    a.eyes(y: 53, dx: 12, r: 5.5);
    a.smile(y: 66, w: 10);
    a.cheeks(y: 63, dx: 18);
    a.star(const Offset(70, 28), 10, CandyColors.gold);
  },
  'char_samurai': (a) {
    const armor = Color(0xFFB3263C);
    const skin = Color(0xFFFFD0A6);
    a.body(armor, CandyColors.gold);
    a.head(skin, w: 52, h: 48, y: 57);
    a.shape(
      Path()
        ..moveTo(16, 52)
        ..quadraticBezierTo(20, 18, 50, 18)
        ..quadraticBezierTo(80, 18, 84, 52)
        ..quadraticBezierTo(50, 34, 16, 52)
        ..close(),
      armor,
    );
    a.poly([46, 26, 24, 5, 34, 28], CandyColors.gold);
    a.poly([54, 26, 76, 5, 66, 28], CandyColors.gold);
    a.oval(50, 31, 12, 12, CandyColors.gold);
    a.eyes(y: 56, dx: 11, r: 5);
    a.c.drawLine(const Offset(32, 47), const Offset(44, 50), _Art.line(_ink, 2.6));
    a.c.drawLine(const Offset(68, 47), const Offset(56, 50), _Art.line(_ink, 2.6));
    a.smile(y: 70, w: 12);
  },
  'legend_kitsune': (a) {
    const fur = Color(0xFFFFF3E6);
    for (var i = 0; i < 9; i++) {
      final angle = math.pi * (1.0 + i / 8);
      final sway = a.wave(i / 9) * 3;
      final tip = Offset(50 + math.cos(angle) * 41 + sway, 62 + math.sin(angle) * 45);
      a.c.drawLine(const Offset(50, 72), tip, _Art.line(const Color(0xFFFFB08A), 10));
      a.oval(tip.dx, tip.dy, 12, 12, fur);
      a.oval(tip.dx, tip.dy, 6, 6, CandyColors.red, outline: false);
    }
    a.body(fur, const Color(0xFFFFD9C2));
    a.ears(fur, CandyColors.red, tip: 10);
    a.head(fur, w: 62, h: 52, y: 55);
    a.poly([46, 34, 50, 45, 54, 34], CandyColors.red, outline: false);
    for (final side in [-1.0, 1.0]) {
      a.c.drawLine(Offset(50 + side * 22, 62), Offset(50 + side * 29, 58), _Art.line(CandyColors.red, 3));
    }
    a.eyes(y: 54, dx: 13);
    a.nose(y: 64);
    a.smile(y: 68, w: 10);
  },
  'legend_wolf': (a) {
    const fur = Color(0xFF6F8FE0);
    a.oval(78, 22, 20, 20, const Color(0xFFFFF3B0), outline: false);
    a.oval(72, 18, 17, 17, const Color(0xFF16256A), outline: false);
    a.body(fur, const Color(0xFFDCE8FF));
    a.ears(fur, const Color(0xFF9BF2FF), tip: 6);
    a.head(fur, w: 66);
    a.poly([13, 58, 29, 57, 34, 70, 50, 80, 66, 70, 71, 57, 87, 58, 70, 74, 50, 84, 30, 74],
        const Color(0xFFEAF2FF), outline: false);
    a.oval(50, 65, 30, 20, const Color(0xFFEAF2FF), outline: false);
    a.star(const Offset(50, 33), 7 + a.wave() * 1.5, const Color(0xFF9BF2FF));
    a.eyes(y: 49, dx: 15, color: const Color(0xFF0E1B4D));
    a.nose(y: 61);
    a.smile(y: 68, w: 12);
  },
  'mythic_golden': (a) {
    const gold = Color(0xFFFFC52E);
    final flap = a.wave() * 7;
    for (final side in [-1.0, 1.0]) {
      double x(double d) => 50 + side * d;
      a.poly([x(18), 68, x(48), 20 + flap, x(45), 46 + flap / 2, x(49), 58, x(38), 60, x(36), 82],
          const Color(0xFFFF7A1F));
    }
    a.body(gold, const Color(0xFFFFF2B8));
    for (final side in [-1.0, 1.0]) {
      double x(double d) => 50 + side * d;
      a.poly([x(12), 34, x(30), 6, x(22), 24, x(36), 22, x(26), 40], const Color(0xFFFFF2B8));
    }
    a.head(gold, w: 62, h: 52);
    a.oval(50, 67, 40, 26, const Color(0xFFFFE27A));
    a.eyes(y: 47, color: const Color(0xFF8A0F2B));
    a.oval(43, 63, 4, 6, _ink, outline: false);
    a.oval(57, 63, 4, 6, _ink, outline: false);
    a.smile(y: 71, w: 18);
    a.poly([39, 72, 43, 80, 47, 73], _white);
    a.poly([61, 72, 57, 80, 53, 73], _white);
    a.oval(50, 31, 12 + a.wave(0.2) * 2, 12 + a.wave(0.2) * 2, CandyColors.pink);
  },

  // ── More landscapes ─────────────────────────────────────────────────
  'land_meadow': (a) {
    a.sun(26, 26, 11, const Color(0xFFFFE45C));
    a.cloud(70, 22, 1.0);
    a.hill(58, 10, const Color(0xFFA6E36F));
    a.hill(72, 9, const Color(0xFF63C24F), shift: 14);
    const petals = [Color(0xFFFF6FB0), Color(0xFFFFFFFF), Color(0xFFFFD83D), Color(0xFFB57CFF)];
    for (var i = 0; i < 11; i++) {
      final at = Offset(10.0 + (i * 37 % 82), 70.0 + (i * 23 % 24));
      for (var k = 0; k < 5; k++) {
        a.oval(at.dx + math.cos(k * 1.256) * 3.4, at.dy + math.sin(k * 1.256) * 3.4, 4.4, 4.4, petals[i % 4],
            outline: false);
      }
      a.oval(at.dx, at.dy, 3.6, 3.6, const Color(0xFFFF9F1A), outline: false);
    }
  },
  'land_balloon': (a) {
    a.cloud(22, 30, 1.0);
    a.cloud(80, 52, 0.8);
    a.hill(80, 8, const Color(0xFF8BD17C));
    a.c.drawLine(const Offset(42, 55), const Offset(46, 68), _Art.line(_ink, 1.4));
    a.c.drawLine(const Offset(62, 55), const Offset(58, 68), _Art.line(_ink, 1.4));
    a.oval(52, 36, 44, 46, CandyColors.red);
    a.oval(52, 36, 24, 46, CandyColors.gold);
    a.oval(52, 36, 7, 46, CandyColors.blue);
    a.shape(Path()..addRRect(RRect.fromLTRBR(45, 67, 59, 77, const Radius.circular(3))), const Color(0xFF9C5B2E));
  },
  'land_lighthouse': (a) {
    a.sun(24, 56, 12, const Color(0xFFFFD27A));
    a.poly([62, 32, -6, 14, -6, 44], const Color(0x66FFF3A8), outline: false);
    a.hill(70, 3, const Color(0xFF2F6FB5));
    a.hill(78, 4, const Color(0xFF1F4F8F), shift: 10);
    a.poly([46, 92, 58, 76, 78, 72, 100, 84, 100, 100, 46, 100], const Color(0xFF53405E));
    a.poly([60, 76, 63, 36, 75, 36, 78, 76], _white);
    a.poly([61.5, 56, 62.5, 46, 75.5, 46, 76.5, 56], CandyColors.red, outline: false);
    a.shape(Path()..addRect(const Rect.fromLTRB(61, 26, 77, 36)), CandyColors.gold);
    a.poly([58, 26, 69, 15, 80, 26], CandyColors.red);
  },
  'land_autumn': (a) {
    a.sun(72, 28, 11, const Color(0xFFFFF0A8));
    a.hill(62, 10, const Color(0xFFE9A94A));
    a.hill(78, 8, const Color(0xFFC9762F), shift: 10);
    for (final (x, y, r, color) in [
      (22.0, 52.0, 30.0, const Color(0xFFE5532A)),
      (78.0, 60.0, 26.0, const Color(0xFFF2A51F)),
      (50.0, 66.0, 20.0, const Color(0xFFD8382F)),
    ]) {
      a.c.drawLine(Offset(x, y), Offset(x, y + r), _Art.line(const Color(0xFF6B3A1F), 4));
      a.oval(x, y, r, r, color);
    }
    for (var i = 0; i < 9; i++) {
      a.oval((i * 37 % 88) + 6, (i * i * 17 % 54) + 20, 5, 3, const Color(0xFFD8582A), outline: false);
    }
  },
  'land_reef': (a) {
    for (var x = 10.0; x < 100; x += 28) {
      a.poly([x, -5, x + 9, -5, x - 6, 80, x - 18, 80], const Color(0x1FFFFFFF), outline: false);
    }
    a.hill(80, 7, const Color(0xFFF2D08A));
    for (final (x, color) in [(14.0, const Color(0xFFFF5E8E)), (82.0, const Color(0xFFFF9A2E))]) {
      a.c.drawLine(Offset(x, 86), Offset(x, 56), _Art.line(color, 6));
      a.c.drawLine(Offset(x, 72), Offset(x - 9, 60), _Art.line(color, 5));
      a.c.drawLine(Offset(x, 76), Offset(x + 9, 64), _Art.line(color, 5));
    }
    for (final (x, y, color) in [(40.0, 40.0, CandyColors.gold), (66.0, 60.0, const Color(0xFFFF6FB0))]) {
      a.poly([x + 9, y, x + 21, y - 9, x + 21, y + 9], color);
      a.oval(x, y, 26, 18, color);
      a.oval(x - 6, y - 2, 5, 5, _ink, outline: false);
    }
    for (var i = 0; i < 8; i++) {
      a.c.drawCircle(Offset((i * 29 % 80) + 12, (i * 17 % 50) + 12), 2.5, _Art.line(const Color(0xB3FFFFFF), 1));
    }
  },
  'land_candy': (a) {
    a.cloud(24, 24, 1.0);
    a.cloud(76, 32, 0.8);
    a.hill(64, 12, const Color(0xFFFF8FC7));
    a.hill(80, 9, const Color(0xFF8FE3C8), shift: 14);
    for (final (x, y, r, color) in [(28.0, 46.0, 30.0, CandyColors.pink), (74.0, 56.0, 22.0, CandyColors.blue)]) {
      a.c.drawLine(Offset(x, y), Offset(x, 88), _Art.line(_white, 4));
      a.oval(x, y, r, r, color);
      a.c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r * 0.3), 0, math.pi * 1.5, false,
          _Art.line(_white, 3));
      a.c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r * 0.15), math.pi, math.pi * 1.2, false,
          _Art.line(_white, 2.4));
    }
    for (var i = 0; i < 10; i++) {
      a.oval((i * 41 % 88) + 6, 82.0 + (i * 13 % 14), 5, 5, i.isEven ? CandyColors.gold : _white, outline: false);
    }
  },
  'legend_castle': (a) {
    for (var i = 0; i < 12; i++) {
      a.star(Offset((i * 37 % 92) + 4, (i * 23 % 40) + 6), 1.8, _white);
    }
    a.oval(76, 26, 22, 22, const Color(0xFFFFF3C4), outline: false);
    a.hill(78, 8, const Color(0xFF3D2670));
    const wall = Color(0xFFC9B8FF);
    for (final (l, top, w) in [(24.0, 46.0, 14.0), (62.0, 46.0, 14.0), (42.0, 32.0, 16.0)]) {
      a.shape(Path()..addRect(Rect.fromLTRB(l, top, l + w, 80)), wall);
      a.poly([l - 3, top, l + w / 2, top - 19, l + w + 3, top], CandyColors.pink);
      a.oval(l + w / 2, top + 10, 5, 8, CandyColors.gold, outline: false);
    }
    a.shape(Path()..addRect(const Rect.fromLTRB(36, 60, 64, 80)), wall);
    a.oval(50, 76, 12, 18, const Color(0xFF3B1D6E));
    // A firework over the towers.
    final burst = (a.t * 2) % 1;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      a.oval(24 + math.cos(angle) * 14 * burst, 24 + math.sin(angle) * 14 * burst, 3.5, 3.5,
          CandyColors.gold.withValues(alpha: 1 - burst), outline: false);
    }
  },
  'legend_crystal': (a) {
    a.oval(50, 66, 82 + a.wave() * 8, 52, const Color(0x40B57CFF), outline: false);
    a.poly([0, 0, 26, 0, 12, 26], const Color(0xFF2A1250), outline: false);
    a.poly([56, 0, 100, 0, 100, 22, 82, 14, 70, 28], const Color(0xFF2A1250), outline: false);
    a.hill(82, 6, const Color(0xFF241046));
    for (final (x, y, w, h, color) in [
      (22.0, 84.0, 9.0, 34.0, const Color(0xFF39E6FF)),
      (36.0, 88.0, 7.0, 22.0, const Color(0xFFC77DFF)),
      (56.0, 86.0, 12.0, 52.0, const Color(0xFFFF6FB0)),
      (78.0, 86.0, 9.0, 30.0, const Color(0xFF5CF2C0)),
    ]) {
      a.poly([x - w, y, x - w, y - h + w, x, y - h - w * 0.5, x + w, y - h + w, x + w, y], color);
      a.poly([x - w, y - h + w, x, y - h - w * 0.5, x, y, x - w, y], const Color(0x55FFFFFF), outline: false);
    }
  },
  'mythic_rainbow': (a) {
    const colors = [CandyColors.red, CandyColors.orange, CandyColors.gold, CandyColors.green, CandyColors.blue, CandyColors.purple];
    final pulse = a.wave() * 1.5;
    for (var i = 0; i < colors.length; i++) {
      a.c.drawArc(Rect.fromCircle(center: const Offset(50, 76), radius: 46 - i * 5.0 + pulse), math.pi, math.pi, false,
          _Art.line(colors[i], 5.5));
    }
    a.cloud(14 + a.wave() * 3, 74, 1.7);
    a.cloud(86 - a.wave() * 3, 74, 1.7);
    a.hill(84, 6, const Color(0xFF8BE06A));
    for (var i = 0; i < 5; i++) {
      final p = (a.t + i / 5) % 1;
      a.star(Offset(18 + i * 16.0, 90 - p * 56), 4 * math.sin(p * math.pi), CandyColors.gold);
    }
  },

  // ── Food ────────────────────────────────────────────────────────────
  'food_donut': (a) {
    a.oval(50, 54, 76, 72, const Color(0xFFE9A85A));
    a.oval(50, 50, 70, 60, const Color(0xFFFF77B0));
    const sprinkles = [CandyColors.gold, CandyColors.blue, _white, CandyColors.green];
    for (var i = 0; i < 14; i++) {
      final angle = i * math.pi * 2 / 14;
      final at = Offset(50 + math.cos(angle) * 27, 49 + math.sin(angle) * 22);
      a.c.drawLine(at, at + Offset(math.cos(angle * 3) * 4, math.sin(angle * 3) * 4), _Art.line(sprinkles[i % 4], 3));
    }
    a.oval(50, 36, 20, 12, const Color(0xFFB9605A));
    a.eyes(y: 56, dx: 12, r: 5);
    a.smile(y: 66);
    a.cheeks(y: 64, dx: 20);
  },
  'food_icecream': (a) {
    a.poly([32, 60, 68, 60, 50, 98], const Color(0xFFE0A050));
    for (final x in [40.0, 50.0, 60.0]) {
      a.c.drawLine(Offset(x - 6, 64), Offset(x + 3, 80), _Art.line(const Color(0xFFB5762F), 1.6));
    }
    a.oval(34, 50, 34, 30, const Color(0xFF8FE3C8));
    a.oval(66, 50, 34, 30, const Color(0xFFFFE27A));
    a.oval(50, 34, 42, 38, const Color(0xFFFF8FC0));
    a.oval(52, 13, 12, 12, CandyColors.red);
    a.eyes(y: 36, dx: 10, r: 4.5);
    a.smile(y: 44);
    a.cheeks(y: 43, dx: 16);
  },
  'food_watermelon': (a) {
    a.shape(
      Path()
        ..moveTo(8, 38)
        ..lineTo(92, 38)
        ..cubicTo(90, 96, 10, 96, 8, 38)
        ..close(),
      const Color(0xFF2FA84A),
    );
    a.shape(
      Path()
        ..moveTo(15, 38)
        ..lineTo(85, 38)
        ..cubicTo(82, 84, 18, 84, 15, 38)
        ..close(),
      const Color(0xFFFF5A6E),
    );
    for (final (x, y) in [(27.0, 48.0), (73.0, 48.0), (36.0, 68.0), (64.0, 68.0), (50.0, 72.0)]) {
      a.oval(x, y, 3.5, 6, _ink, outline: false);
    }
    a.eyes(y: 50, dx: 12, r: 5);
    a.smile(y: 59);
    a.cheeks(y: 57, dx: 20);
  },
  'food_burger': (a) {
    a.shape(Path()..addRRect(RRect.fromLTRBR(16, 70, 84, 88, const Radius.circular(9))), const Color(0xFFE8A04A));
    a.shape(Path()..addRRect(RRect.fromLTRBR(14, 60, 86, 73, const Radius.circular(6))), const Color(0xFF8A4B2A));
    a.poly([16, 56, 84, 56, 84, 62, 68, 62, 62, 70, 56, 62, 16, 62], CandyColors.gold);
    for (var i = 0; i < 6; i++) {
      a.oval(20 + i * 12.0, 56, 15, 9, const Color(0xFF63C24F));
    }
    a.shape(
      Path()
        ..moveTo(14, 54)
        ..cubicTo(14, 8, 86, 8, 86, 54)
        ..close(),
      const Color(0xFFF2AE4E),
    );
    for (final (x, y) in [(34.0, 26.0), (50.0, 20.0), (66.0, 27.0), (42.0, 31.0), (60.0, 33.0)]) {
      a.oval(x, y, 5, 3, const Color(0xFFFFF1C8), outline: false);
    }
    a.eyes(y: 41, dx: 13, r: 4.5);
    a.smile(y: 47);
    a.cheeks(y: 47, dx: 22);
  },
  'food_cupcake': (a) {
    a.poly([26, 58, 74, 58, 66, 94, 34, 94], const Color(0xFF6FC8F0));
    for (var x = 36.0; x < 70; x += 9) {
      a.c.drawLine(Offset(x, 62), Offset(50 + (x - 50) * 0.7, 91), _Art.line(_white, 2.5));
    }
    const cream = Color(0xFFFF9FCB);
    a.oval(50, 56, 66, 26, cream);
    a.oval(50, 42, 50, 24, cream);
    a.oval(50, 29, 30, 20, cream);
    a.oval(50, 17, 13, 13, CandyColors.red);
    a.eyes(y: 50, dx: 11, r: 4.5);
    a.smile(y: 58);
    a.cheeks(y: 56, dx: 19);
  },
  'food_pizza': (a) {
    a.poly([14, 28, 86, 28, 50, 94], const Color(0xFFFFCE4A));
    a.shape(Path()..addRRect(RRect.fromLTRBR(9, 17, 91, 33, const Radius.circular(8))), const Color(0xFFD9892F));
    for (final (x, y, r) in [(30.0, 41.0, 13.0), (69.0, 42.0, 12.0), (50.0, 76.0, 11.0)]) {
      a.oval(x, y, r, r, const Color(0xFFD93A3A));
    }
    a.eyes(y: 53, dx: 11, r: 4.8);
    a.smile(y: 63);
    a.cheeks(y: 61, dx: 17);
  },
  'food_boba': (a) {
    a.c.drawLine(const Offset(58, 36), const Offset(68, 5), _Art.line(CandyColors.pink, 7));
    a.poly([24, 32, 76, 32, 68, 94, 32, 94], const Color(0xFFF2D0A8));
    a.shape(Path()..addRRect(RRect.fromLTRBR(20, 26, 80, 37, const Radius.circular(5))), const Color(0xFFB57CFF));
    for (var i = 0; i < 11; i++) {
      a.oval(36.0 + (i * 17 % 30), 76.0 + (i * 7 % 15), 7.5, 7.5, const Color(0xFF4A2A1E), outline: false);
    }
    a.eyes(y: 52, dx: 12, r: 5);
    a.smile(y: 62);
    a.cheeks(y: 60, dx: 18);
  },
  'food_cake': (a) {
    const sponge = Color(0xFFFFF0D0);
    a.oval(50, 88, 82, 14, CandyColors.gold);
    for (final (l, top, bottom, color) in [
      (16.0, 66.0, 87.0, const Color(0xFFFF8FC0)),
      (26.0, 47.0, 66.0, sponge),
      (36.0, 31.0, 47.0, const Color(0xFFB57CFF)),
    ]) {
      a.shape(Path()..addRRect(RRect.fromLTRBR(l, top, 100 - l, bottom, const Radius.circular(5))), color);
      for (var x = l + 5; x < 100 - l; x += 10) {
        a.oval(x, top + 3, 9, 8, _white, outline: false);
      }
    }
    final flame = 1 + a.wave() * 0.3;
    a.c.drawLine(const Offset(50, 30), const Offset(50, 18), _Art.line(CandyColors.blue, 4));
    a.oval(50, 13, 8 * flame, 11 * flame, CandyColors.gold, outline: false);
    a.eyes(y: 73, dx: 11, r: 4);
    a.smile(y: 79);
  },
  'food_apple': (a) {
    a.oval(50, 56, 80 + a.wave() * 8, 80 + a.wave() * 8, const Color(0x40FFE45C), outline: false);
    a.shape(
      Path()
        ..moveTo(50, 32)
        ..cubicTo(76, 14, 96, 48, 76, 76)
        ..cubicTo(64, 94, 56, 82, 50, 84)
        ..cubicTo(44, 82, 36, 94, 24, 76)
        ..cubicTo(4, 48, 24, 14, 50, 32)
        ..close(),
      const Color(0xFFFFC52E),
    );
    a.c.drawLine(const Offset(50, 32), const Offset(54, 14), _Art.line(const Color(0xFF8A5530), 4));
    a.oval(66, 19, 22, 12, const Color(0xFF5CE07A));
    a.eyes(y: 55, dx: 13);
    a.smile(y: 68);
    a.cheeks(y: 66, dx: 22);
    a.star(const Offset(30, 38), 6 + a.wave(0.3) * 3, _white);
  },

  // ── Things ──────────────────────────────────────────────────────────
  'thing_ball': (a) {
    a.oval(50, 52, 70, 70, _white);
    a.poly([50, 38, 63, 48, 58, 63, 42, 63, 37, 48], _ink);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * math.pi * 2 / 5;
      final edge = Offset(50 + math.cos(angle) * 30, 52 + math.sin(angle) * 30);
      a.c.drawLine(Offset(50 + math.cos(angle) * 14, 52 + math.sin(angle) * 14), edge, _Art.line(_ink, 2));
      a.oval(edge.dx, edge.dy, 11, 11, _ink, outline: false);
    }
  },
  'thing_dice': (a) {
    a.poly([22, 36, 40, 20, 84, 24, 68, 40], const Color(0xFFFFE3EA));
    a.poly([68, 40, 84, 24, 82, 68, 68, 84], const Color(0xFFD8B8C8));
    a.shape(Path()..addRRect(RRect.fromLTRBR(20, 38, 68, 86, const Radius.circular(9))), _white);
    for (final (x, y) in [(31.0, 49.0), (57.0, 49.0), (44.0, 62.0), (31.0, 75.0), (57.0, 75.0)]) {
      a.oval(x, y, 9, 9, CandyColors.red, outline: false);
    }
    a.oval(53, 29, 10, 6, CandyColors.red, outline: false);
  },
  'thing_gamepad': (a) {
    a.shape(
      Path()
        ..moveTo(28, 34)
        ..lineTo(72, 34)
        ..cubicTo(98, 36, 98, 82, 82, 80)
        ..cubicTo(72, 78, 70, 66, 62, 66)
        ..lineTo(38, 66)
        ..cubicTo(30, 66, 28, 78, 18, 80)
        ..cubicTo(2, 82, 2, 36, 28, 34)
        ..close(),
      const Color(0xFF7B6BF0),
    );
    a.shape(Path()..addRect(const Rect.fromLTRB(22, 46, 40, 52)), _ink);
    a.shape(Path()..addRect(const Rect.fromLTRB(28, 40, 34, 58)), _ink);
    for (final (x, y, color) in [
      (70.0, 42.0, CandyColors.gold),
      (79.0, 50.0, CandyColors.red),
      (61.0, 50.0, CandyColors.blue),
      (70.0, 58.0, CandyColors.green),
    ]) {
      a.oval(x, y, 8, 8, color);
    }
    a.oval(46, 56, 7, 4, _white, outline: false);
    a.oval(55, 56, 7, 4, _white, outline: false);
  },
  'thing_guitar': (a) {
    a.c.save();
    a.c.translate(50, 50);
    a.c.rotate(0.62);
    a.c.translate(-50, -50);
    a.shape(Path()..addRect(const Rect.fromLTRB(46, 6, 54, 56)), const Color(0xFF8A5530));
    a.shape(Path()..addRRect(RRect.fromLTRBR(42, 0, 58, 15, const Radius.circular(4))), const Color(0xFF53301A));
    a.oval(50, 55, 34, 28, const Color(0xFFFF8A3D));
    a.oval(50, 74, 46, 38, const Color(0xFFFF8A3D));
    a.oval(50, 68, 15, 15, const Color(0xFF53301A));
    a.shape(Path()..addRect(const Rect.fromLTRB(40, 80, 60, 85)), const Color(0xFF53301A));
    for (final x in [47.0, 50.0, 53.0]) {
      a.c.drawLine(Offset(x, 8), Offset(x, 82), _Art.line(_white, 0.8));
    }
    a.c.restore();
  },
  'thing_rocket': (a) {
    for (var i = 0; i < 12; i++) {
      a.star(Offset((i * 37 % 96) + 2, (i * 53 % 92) + 4), 2, _white);
    }
    a.c.save();
    a.c.translate(50, 50);
    a.c.rotate(0.6);
    a.c.translate(-50, -50);
    a.poly([40, 70, 50, 100, 60, 70], const Color(0xFFFF8A1F), outline: false);
    a.poly([44, 70, 50, 88, 56, 70], CandyColors.gold, outline: false);
    a.poly([36, 50, 20, 76, 38, 70], CandyColors.red);
    a.poly([64, 50, 80, 76, 62, 70], CandyColors.red);
    a.shape(
      Path()
        ..moveTo(50, 4)
        ..cubicTo(72, 22, 70, 52, 64, 72)
        ..lineTo(36, 72)
        ..cubicTo(30, 52, 28, 22, 50, 4)
        ..close(),
      const Color(0xFFEDF1FA),
    );
    a.poly([50, 4, 62, 20, 38, 20], CandyColors.red);
    a.oval(50, 40, 20, 20, CandyColors.blue);
    a.c.restore();
  },
  'thing_headphones': (a) {
    a.c.drawArc(const Rect.fromLTWH(18, 18, 64, 68), math.pi, math.pi, false, _Art.line(_ink, 11));
    a.c.drawArc(const Rect.fromLTWH(18, 18, 64, 68), math.pi, math.pi, false, _Art.line(const Color(0xFFFF5DA2), 7));
    for (final x in [20.0, 80.0]) {
      a.shape(Path()..addRRect(RRect.fromLTRBR(x - 11, 46, x + 11, 80, const Radius.circular(10))), CandyColors.pink);
      a.oval(x, 63, 10, 20, _white, outline: false);
    }
    for (var i = 0; i < 5; i++) {
      final h = [14.0, 26.0, 36.0, 22.0, 12.0][i];
      a.shape(Path()..addRRect(RRect.fromLTRBR(36 + i * 6.0, 64 - h / 2, 40 + i * 6.0, 64 + h / 2, const Radius.circular(2))),
          CandyColors.gold);
    }
  },
  'thing_car': (a) {
    a.sun(50, 42, 20, const Color(0xFFFF8A3D));
    a.c.drawRect(const Rect.fromLTRB(-20, 68, 120, 120), _Art.fill(const Color(0xFF241046)));
    for (var i = 0; i < 4; i++) {
      final x = 110 - ((a.t * 3 + i / 4) % 1) * 130;
      a.c.drawLine(Offset(x, 84), Offset(x + 12, 84), _Art.line(const Color(0xFF39E6FF), 3));
      a.c.drawLine(Offset(x, 28.0 + i * 8), Offset(x + 10, 28.0 + i * 8), _Art.line(const Color(0x99FFFFFF), 1.6));
    }
    a.poly([26, 54, 38, 38, 64, 38, 76, 54], const Color(0xFFFF4D5E));
    a.poly([34, 53, 41, 43, 50, 43, 50, 53], const Color(0xFF9BF2FF));
    a.poly([54, 53, 54, 43, 62, 43, 70, 53], const Color(0xFF9BF2FF));
    a.shape(Path()..addRRect(RRect.fromLTRBR(8, 52, 92, 71, const Radius.circular(9))), const Color(0xFFFF4D5E));
    a.oval(88, 59, 7, 6, CandyColors.gold);
    for (final x in [28.0, 72.0]) {
      a.oval(x, 71, 20, 20, const Color(0xFF1D1B2E));
      a.oval(x, 71, 8, 8, const Color(0xFFC9D6E8));
    }
  },
  'thing_sword': (a) {
    a.oval(50, 46, 50 + a.wave() * 10, 80, const Color(0x445CD8FF), outline: false);
    a.poly([44, 62, 44, 14, 50, 3, 56, 14, 56, 62], const Color(0xFFD6F2FF));
    a.c.drawLine(const Offset(50, 14), const Offset(50, 60), _Art.line(const Color(0xFF39B8FF), 2.6));
    a.poly([24, 60, 42, 62, 50, 58, 58, 62, 76, 60, 66, 71, 34, 71], CandyColors.gold);
    a.shape(Path()..addRRect(RRect.fromLTRBR(45, 69, 55, 88, const Radius.circular(3))), const Color(0xFF6B3FC4));
    a.oval(50, 91, 13, 13, CandyColors.gold);
    a.oval(50, 66, 10, 10, CandyColors.pink);
    final y = 56 - a.t * 46;
    a.star(Offset(50, y), 7, _white);
  },
  'thing_trophy': (a) {
    const gold = Color(0xFFFFC52E);
    for (final side in [-1.0, 1.0]) {
      a.c.drawArc(Rect.fromCenter(center: Offset(50 + side * 26, 36), width: 24, height: 28), 0, math.pi * 2, false,
          _Art.line(gold, 5));
    }
    a.shape(
      Path()
        ..moveTo(24, 20)
        ..lineTo(76, 20)
        ..cubicTo(76, 54, 62, 66, 50, 66)
        ..cubicTo(38, 66, 24, 54, 24, 20)
        ..close(),
      gold,
    );
    a.shape(Path()..addRect(const Rect.fromLTRB(44, 64, 56, 76)), gold);
    a.shape(Path()..addRRect(RRect.fromLTRBR(30, 75, 70, 90, const Radius.circular(4))), const Color(0xFF8A2BE2));
    a.star(const Offset(50, 39), 12 + a.wave() * 2, _white);
    a.oval(50, 18, 54, 8, const Color(0xFFFFE27A));
    a.crown(14, 0.45);
  },

  // ── People ──────────────────────────────────────────────────────────
  'char_girl': (a) {
    const hair = Color(0xFF5A2F1F);
    a.oval(18, 52, 22, 30, hair);
    a.oval(82, 52, 22, 30, hair);
    a.body(CandyColors.pink, _white);
    a.head(const Color(0xFFFFD3AE), w: 58, h: 56);
    a.shape(
      Path()
        ..moveTo(21, 52)
        ..quadraticBezierTo(18, 18, 50, 20)
        ..quadraticBezierTo(82, 18, 79, 52)
        ..quadraticBezierTo(66, 34, 56, 36)
        ..quadraticBezierTo(40, 30, 21, 52)
        ..close(),
      hair,
    );
    a.oval(26, 36, 10, 10, CandyColors.gold);
    a.eyes(y: 53, dx: 12, r: 5.5);
    a.smile(y: 66, w: 12);
    a.cheeks(y: 63, dx: 19);
  },
  'char_boy': (a) {
    a.body(const Color(0xFF3FB86A), _white);
    a.head(const Color(0xFFE8B084), w: 58, h: 54, y: 53);
    a.shape(
      Path()
        ..moveTo(20, 42)
        ..quadraticBezierTo(24, 14, 52, 16)
        ..quadraticBezierTo(80, 16, 80, 42)
        ..close(),
      CandyColors.blue,
    );
    a.shape(Path()..addRRect(RRect.fromLTRBR(46, 36, 92, 45, const Radius.circular(5))), CandyColors.red);
    a.oval(40, 28, 12, 12, CandyColors.gold);
    a.eyes(y: 55, dx: 12, r: 5.5);
    a.smile(y: 67, w: 16);
    a.cheeks(y: 65, dx: 19);
  },
  'char_chef': (a) {
    a.body(_white, const Color(0xFFE5E9F2));
    a.head(const Color(0xFFFFD0A6), w: 56, h: 50, y: 57);
    for (final (x, y, r) in [(33.0, 24.0, 28.0), (67.0, 24.0, 28.0), (50.0, 17.0, 32.0)]) {
      a.oval(x, y, r, r * 0.86, _white);
    }
    a.shape(Path()..addRRect(RRect.fromLTRBR(29, 28, 71, 40, const Radius.circular(3))), _white);
    a.eyes(y: 55, dx: 11, r: 5);
    a.oval(41, 66, 18, 8, const Color(0xFF6B3A1F));
    a.oval(59, 66, 18, 8, const Color(0xFF6B3A1F));
    a.smile(y: 72, w: 8);
    a.poly([50, 84, 40, 78, 40, 90], CandyColors.red);
    a.poly([50, 84, 60, 78, 60, 90], CandyColors.red);
  },
  'char_detective': (a) {
    const coat = Color(0xFFB08A5A);
    a.body(coat, _white);
    a.head(const Color(0xFFFFD0A6), w: 56, h: 52, y: 54);
    a.shape(
      Path()
        ..moveTo(24, 38)
        ..quadraticBezierTo(28, 12, 50, 14)
        ..quadraticBezierTo(72, 12, 76, 38)
        ..close(),
      coat,
    );
    a.oval(50, 38, 74, 11, const Color(0xFF8A6438));
    a.eyes(y: 54, dx: 12, r: 5);
    a.smile(y: 68, w: 10);
    // Magnifying glass.
    a.c.drawLine(const Offset(72, 66), const Offset(86, 86), _Art.line(const Color(0xFF53301A), 6));
    a.oval(64, 55, 27, 27, const Color(0x559BF2FF), outline: false);
    a.c.drawCircle(const Offset(64, 55), 13.5, _Art.line(CandyColors.gold, 4));
  },
  'char_hero': (a) {
    const suit = Color(0xFF2E6FE0);
    a.poly([22, 76, 2, 104, 40, 104], CandyColors.red);
    a.poly([78, 76, 98, 104, 60, 104], CandyColors.red);
    a.body(suit);
    a.star(const Offset(50, 88), 10, CandyColors.gold);
    a.head(const Color(0xFFFFD0A6), w: 56, h: 54, y: 51);
    a.shape(
      Path()
        ..moveTo(22, 42)
        ..quadraticBezierTo(26, 14, 58, 17)
        ..lineTo(72, 6)
        ..quadraticBezierTo(82, 24, 78, 42)
        ..quadraticBezierTo(50, 28, 22, 42)
        ..close(),
      const Color(0xFF2B2038),
    );
    a.shape(Path()..addRRect(RRect.fromLTRBR(22, 43, 78, 61, const Radius.circular(9))), CandyColors.red);
    a.eyes(y: 52, dx: 12, r: 5.5);
    a.smile(y: 67, w: 16);
  },
  'char_princess': (a) {
    const hair = Color(0xFFFFC94A);
    a.oval(50, 58, 76, 74, hair);
    a.body(const Color(0xFFB46BF0), const Color(0xFFFFD9F2));
    a.head(const Color(0xFFFFD8BA), w: 54, h: 52, y: 54);
    a.shape(
      Path()
        ..moveTo(23, 52)
        ..quadraticBezierTo(24, 24, 50, 28)
        ..quadraticBezierTo(76, 24, 77, 52)
        ..quadraticBezierTo(60, 44, 50, 32)
        ..quadraticBezierTo(40, 44, 23, 52)
        ..close(),
      hair,
    );
    a.crown(27, 0.7);
    a.eyes(y: 55, dx: 12, r: 5.5);
    a.smile(y: 68, w: 10);
    a.cheeks(y: 65, dx: 18);
    a.oval(50, 80, 9, 9, CandyColors.blue);
  },
  'char_skull': (a) {
    const bone = Color(0xFFF4F1FF);
    a.oval(50, 52, 82 + a.wave() * 8, 82 + a.wave() * 8, const Color(0x40FF4FD8), outline: false);
    a.shape(Path()..addRRect(RRect.fromLTRBR(32, 60, 68, 86, const Radius.circular(10))), bone);
    a.oval(50, 46, 66, 58, bone);
    for (final (x, color) in [(36.0, const Color(0xFF39E6FF)), (64.0, const Color(0xFFFF4FD8))]) {
      a.oval(x, 49, 20, 22, _ink);
      a.oval(x, 49, 9 + a.wave(x / 100) * 3, 9 + a.wave(x / 100) * 3, color, outline: false);
    }
    a.poly([50, 59, 45, 68, 55, 68], _ink);
    for (var x = 40.0; x <= 60; x += 10) {
      a.c.drawLine(Offset(x, 74), Offset(x, 85), _Art.line(_ink, 2));
    }
    a.star(const Offset(50, 28), 8, CandyColors.gold);
  },
  // ── Specials, earned by feats ───────────────────────────────────────
  'sp_a_streak7': (a) {
    // A little living flame.
    final f = a.wave() * 3;
    a.poly([22, 66, 28, 36, 40, 46, 50, 8 + f, 62, 40, 74, 28 - f, 80, 66, 66, 90, 34, 90], const Color(0xFFFF6A1F));
    a.oval(50, 68, 44, 40, const Color(0xFFFFC23D), outline: false);
    a.eyes(y: 64, dx: 11);
    a.smile(y: 76);
    a.cheeks(y: 74, dx: 18);
  },
  'sp_a_streak30': (a) {
    // Heart with headband.
    a.oval(34, 44, 40, 40, const Color(0xFFFF4F9A));
    a.oval(66, 44, 40, 40, const Color(0xFFFF4F9A));
    a.poly([16, 52, 84, 52, 50, 92], const Color(0xFFFF4F9A), outline: false);
    a.shape(Path()..addRect(const Rect.fromLTRB(16, 34, 84, 43)), const Color(0xFFFFFFFF));
    a.eyes(y: 56);
    a.smile(y: 69);
    a.cheeks(y: 66);
  },
  'sp_a_streak100': (a) {
    // Golden lion-sun.
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 + a.t * math.pi / 6;
      a.oval(50 + math.cos(angle) * 32, 54 + math.sin(angle) * 32, 17, 17, const Color(0xFFF29B05));
    }
    a.head(const Color(0xFFFFD84D), w: 60, h: 58, y: 54);
    a.eyes(y: 51, dx: 12);
    a.nose(y: 61);
    a.smile(y: 66, w: 16);
    a.crown(30, 0.7);
  },
  'sp_a_streak365': (a) {
    // Keeper of time: a face inside an hourglass halo.
    a.oval(50, 52, 84, 84, const Color(0x447FE3FF), outline: false);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      a.oval(50 + math.cos(angle) * 38, 52 + math.sin(angle) * 38, 5, 5, _white, outline: false);
    }
    a.body(const Color(0xFF2F6FB0), const Color(0xFFE9FDFF));
    a.head(const Color(0xFFE9FDFF), w: 52, h: 50);
    a.eyes(dx: 11);
    a.smile(y: 64);
    final hand = a.t * math.pi * 2;
    a.c.drawLine(const Offset(50, 17), Offset(50 + math.sin(hand) * 9, 17 - math.cos(hand) * 9), _Art.line(CandyColors.gold, 3));
    a.oval(50, 17, 5, 5, CandyColors.gold);
  },
  'sp_a_easy100': (a) {
    // Calm sprout.
    a.body(const Color(0xFF3FAF5A), const Color(0xFFD6FFD0));
    a.head(const Color(0xFF8BE8A0), w: 66, h: 56, y: 55);
    a.c.drawLine(const Offset(50, 28), const Offset(50, 14), _Art.line(const Color(0xFF1B6E3A), 3));
    a.oval(40, 14, 18, 11, const Color(0xFF5AD66F));
    a.oval(61, 12, 20, 12, const Color(0xFF5AD66F));
    for (final x in [37.0, 63.0]) {
      a.c.drawArc(Rect.fromCircle(center: Offset(x, 52), radius: 6), math.pi * 0.1, math.pi * 0.8, false, _Art.line(_ink, 2.6));
    }
    a.smile(y: 65);
    a.cheeks(y: 62);
  },
  'sp_a_inter100': (a) {
    // Quick lynx with a bolt.
    const fur = Color(0xFF5FA8FF);
    a.body(fur, _white);
    a.ears(fur, const Color(0xFF12388F), tip: 4);
    a.head(fur, w: 68);
    a.oval(50, 65, 32, 21, _white, outline: false);
    a.eyes(y: 49);
    a.nose(y: 60);
    a.smile(y: 66);
    a.poly([54, 20, 42, 36, 50, 36, 45, 48, 60, 31, 52, 31], CandyColors.gold);
  },
  'sp_a_hard50': (a) {
    // Iron knight.
    const steel = Color(0xFFC3CCE0);
    a.body(const Color(0xFF59627E), steel);
    a.poly([46, 20, 50, 4, 66, 12, 54, 22], const Color(0xFFE0213F));
    a.head(steel, w: 62, h: 62, y: 50);
    a.shape(Path()..addRRect(RRect.fromLTRBR(26, 40, 74, 60, const Radius.circular(9))), const Color(0xFF1B2036));
    a.eyes(y: 50, dx: 11, r: 5, color: const Color(0xFF7FE3FF));
    for (final x in [42.0, 50.0, 58.0]) {
      a.c.drawLine(Offset(x, 66), Offset(x, 75), _Art.line(_ink, 2.4));
    }
  },
  'sp_a_expert50': (a) {
    // Wise wizard.
    a.body(const Color(0xFF5A24B8), CandyColors.gold);
    a.head(const Color(0xFFFFD3A8), w: 52, h: 46, y: 55);
    a.poly([22, 40, 50, 0, 78, 40], const Color(0xFF7B3FE4));
    a.oval(50, 40, 66, 11, const Color(0xFF5A24B8));
    a.star(const Offset(50, 24), 7, CandyColors.gold);
    a.eyes(y: 53, dx: 10, r: 5);
    a.poly([28, 62, 50, 68, 72, 62, 50, 98], _white);
    a.nose(y: 61, color: const Color(0xFFD98A6A));
  },
  'sp_a_evil25': (a) {
    // Tamed little demon.
    const skin = Color(0xFFE5384F);
    a.poly([24, 38, 14, 8, 40, 28], const Color(0xFFFFE9C4));
    a.poly([76, 38, 86, 8, 60, 28], const Color(0xFFFFE9C4));
    a.body(skin, const Color(0xFFFF8A8A));
    a.head(skin, w: 66);
    a.eyes(color: const Color(0xFF3A0008));
    a.smile(y: 63, w: 22);
    a.poly([40, 65, 43, 73, 47, 66], _white);
    a.poly([60, 65, 57, 73, 53, 66], _white);
    final flame = a.wave() * 3;
    a.oval(50, 16 + flame, 10, 13, const Color(0xFFFF9A1F));
  },
  'sp_a_mythic10': (a) {
    // Star being.
    a.oval(50, 52, 78 + a.wave() * 6, 78 + a.wave() * 6, const Color(0x55E06BFF), outline: false);
    a.poly([50, 6, 62, 36, 94, 38, 69, 58, 78, 90, 50, 72, 22, 90, 31, 58, 6, 38, 38, 36], const Color(0xFFD457FF));
    a.oval(50, 52, 36, 34, const Color(0xFFFFE6FA), outline: false);
    a.eyes(y: 50, dx: 8, r: 4.5);
    a.smile(y: 60, w: 10);
  },
  'sp_a_wins500': (a) {
    // Champion with a cup.
    const fur = Color(0xFFB9763F);
    a.body(const Color(0xFF12C4A8), _white);
    a.roundEars(fur, const Color(0xFFFFC08A), r: 22);
    a.head(fur, w: 64, h: 52, y: 49);
    a.eyes(y: 46);
    a.nose(y: 56);
    a.smile(y: 62);
    a.poly([34, 72, 66, 72, 60, 88, 40, 88], CandyColors.gold);
    a.shape(Path()..addRect(const Rect.fromLTRB(44, 87, 56, 96)), CandyColors.gold);
    a.star(const Offset(50, 79), 6, _white);
  },
  'sp_a_perfect100': (a) {
    // Living diamond.
    a.poly([28, 24, 72, 24, 92, 44, 50, 94, 8, 44], const Color(0xFF9FE8FF));
    a.poly([28, 24, 40, 44, 8, 44], const Color(0xFFD6F7FF), outline: false);
    a.poly([72, 24, 60, 44, 92, 44], const Color(0xFF6FC4F0), outline: false);
    a.poly([40, 44, 60, 44, 50, 24], _white, outline: false);
    a.eyes(y: 54, dx: 12);
    a.smile(y: 67);
    a.cheeks(y: 64, dx: 20);
    a.star(Offset(22, 20 + a.wave() * 3), 7, _white);
    a.star(Offset(82, 74 - a.wave() * 3), 5, _white);
  },
};
