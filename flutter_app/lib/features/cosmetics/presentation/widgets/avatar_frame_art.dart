import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/avatar_frame_def.dart';
import 'scene_art.dart';

/// The picture is this much larger than the avatar, so decorations have room.
const frameBleed = 1.5;

/// A frame drawn around an avatar of diameter [size]. It takes [size] times
/// [frameBleed] and is meant to be centred over the avatar.
class AvatarFrameArt extends StatefulWidget {
  final AvatarFrameDef frame;
  final double size;

  const AvatarFrameArt({super.key, required this.frame, required this.size});

  @override
  State<AvatarFrameArt> createState() => _AvatarFrameArtState();
}

class _AvatarFrameArtState extends State<AvatarFrameArt> with SingleTickerProviderStateMixin {
  AnimationController? _clock;

  void _sync() {
    if (!widget.frame.isAnimated || MediaQuery.of(context).disableAnimations) {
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
  void didUpdateWidget(AvatarFrameArt old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size * frameBleed),
            painter: _FramePainter(widget.frame, widget.frame.isAnimated ? _clock : null),
          ),
        ),
      );
}

class _FramePainter extends CustomPainter {
  final AvatarFrameDef frame;
  final Animation<double>? clock;

  _FramePainter(this.frame, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // The avatar is a circle of radius 50 around the origin.
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / (100 * frameBleed));
    final art = _Frame(canvas, clock?.value ?? 0.2, frame.primaryColor, frame.secondaryColor);
    // The frame floats over the picture and casts its shadow on it.
    canvas.saveLayer(
      Rect.fromCircle(center: Offset.zero, radius: 80),
      Paint()
        ..colorFilter = const ColorFilter.mode(Color(0x80120530), BlendMode.srcIn)
        ..imageFilter = ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4),
    );
    canvas.translate(0, 4);
    art.draw(frame.style);
    canvas.restore();
    art.draw(frame.style);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame.id != frame.id || old.clock != clock;
}

const _ink = Color(0xFF2A1250);
const _tau = math.pi * 2;

class _Frame {
  final Canvas c;

  /// 0..1 clock; every motion must close its loop.
  final double t;
  final Color a;
  final Color b;

  _Frame(this.c, this.t, this.a, this.b);

  void _scene(SceneKind kind) {
    final track = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 55));
    // Fire takes the colours of the frame.
    final heat = (b, a, Color.lerp(a, const Color(0xFFFFF7A8), 0.65)!);
    SceneArt(c, track, kind == SceneKind.fire ? 7.5 : 8.5, t, heat: heat).draw(kind);
  }

  void draw(FrameStyle style) => style.scene != null
      ? _scene(style.scene!)
      : switch (style) {
        FrameStyle.none => null,
        FrameStyle.solid => _solid(),
        FrameStyle.twin => _double(),
        FrameStyle.rainbow => _rainbow(),
        FrameStyle.energy => _energy(),
        FrameStyle.gems => _gems(),
        FrameStyle.flowers => _flowers(moving: false),
        FrameStyle.bloom => _flowers(moving: true),
        FrameStyle.laurel => _laurel(),
        FrameStyle.hearts => _hearts(),
        FrameStyle.candy => _candy(),
        FrameStyle.neon => _neon(),
        FrameStyle.cosmic => _cosmic(),
        FrameStyle.ice => _ice(),
        FrameStyle.bubbles => _bubbles(),
        FrameStyle.stars => _stars(),
        FrameStyle.sakura => _sakura(),
        FrameStyle.dragon => _dragon(),
        FrameStyle.phoenix => _phoenix(),
        FrameStyle.voidOrbit => _void(),
        FrameStyle.halo => _halo(),
        FrameStyle.crown => _crown(),
        FrameStyle.stripes => _stripes(),
        FrameStyle.pearls => _pearls(),
        FrameStyle.scallop => _scallop(),
        FrameStyle.gears => _gears(),
        FrameStyle.paws => _paws(),
        FrameStyle.clover => _clover(),
        FrameStyle.notes => _notes(),
        FrameStyle.butterflies => _butterflies(),
        FrameStyle.snow => _snow(),
        FrameStyle.waves => _waves(),
        FrameStyle.confetti => _confetti(),
        FrameStyle.comet => _comet(),
        FrameStyle.aurora => _aurora(),
        FrameStyle.runes => _runes(),
        FrameStyle.bats => _bats(),
        FrameStyle.pixel => _pixel(),
        _ => null,
      };

  // ── Brushes ─────────────────────────────────────────────────────────
  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  double wave([double phase = 0]) => math.sin((t + phase) * _tau);

  Offset polar(double angle, double r) => Offset(math.cos(angle) * r, math.sin(angle) * r);

  /// A thick metallic ring with its edges and shine.
  void ring({double r = 51, double width = 7, List<Color>? colors, double spin = 0}) {
    final sweep = colors ?? [CandyColors.lighten(a, 0.25), a, b, a, CandyColors.lighten(a, 0.25)];
    final bounds = Rect.fromCircle(center: Offset.zero, radius: r);
    c.drawCircle(Offset.zero, r, _line(_ink, width + 2.4));
    c.drawCircle(
      Offset.zero,
      r,
      _line(Colors.white, width)
        ..shader = SweepGradient(colors: sweep, transform: GradientRotation(spin - math.pi / 3)).createShader(bounds),
    );
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r + width * 0.18), math.pi * 1.05, math.pi * 0.42, false,
        _line(const Color(0xB3FFFFFF), width * 0.24));
  }

  void glow(Color color, {double r = 55, double width = 16, double alpha = 0.5}) {
    for (var i = 3; i >= 1; i--) {
      c.drawCircle(Offset.zero, r, _line(color.withValues(alpha: alpha / (i + 0.6)), width * i / 3));
    }
  }

  void sparkle(Offset at, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final p = at + polar(i * math.pi / 4, i.isEven ? r : r * 0.3);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    c.drawPath(path..close(), _fill(color));
  }

  /// Runs [body] standing on the ring at [angle], with "up" pointing outwards.
  void at(double angle, double r, void Function() body) {
    c.save();
    final p = polar(angle, r);
    c.translate(p.dx, p.dy);
    c.rotate(angle + math.pi / 2);
    body();
    c.restore();
  }

  void outlined(Path path, Color color) {
    c.drawPath(path, _fill(color));
    c.drawPath(path, _line(_ink, 1.1));
  }

  void flower(Offset p, double r, Color petal, double turn) {
    for (var k = 0; k < 5; k++) {
      final at = p + polar(turn + k * _tau / 5, r * 0.62);
      c.drawCircle(at, r * 0.55, _fill(petal));
      c.drawCircle(at, r * 0.55, _line(_ink, 0.8));
    }
    c.drawCircle(p, r * 0.45, _fill(CandyColors.gold));
    c.drawCircle(p + Offset(-r * 0.12, -r * 0.12), r * 0.16, _fill(Colors.white));
  }

  void leaf(Offset p, double length, double angle, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(angle);
    outlined(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.5, -length * 0.45, length, 0)
        ..quadraticBezierTo(length * 0.5, length * 0.45, 0, 0)
        ..close(),
      color,
    );
    c.drawLine(Offset.zero, Offset(length * 0.8, 0), _line(const Color(0x66FFFFFF), 0.8));
    c.restore();
  }

  Path heart(double r) => Path()
    ..moveTo(0, r)
    ..cubicTo(-r * 1.7, -r * 0.2, -r * 0.7, -r * 1.4, 0, -r * 0.45)
    ..cubicTo(r * 0.7, -r * 1.4, r * 1.7, -r * 0.2, 0, r)
    ..close();

  void gem(double r, Color color) {
    outlined(
      Path()
        ..moveTo(0, -r * 1.3)
        ..lineTo(r, -r * 0.2)
        ..lineTo(0, r)
        ..lineTo(-r, -r * 0.2)
        ..close(),
      color,
    );
    c.drawPath(
      Path()
        ..moveTo(0, -r * 1.3)
        ..lineTo(0, -r * 0.2)
        ..lineTo(-r, -r * 0.2)
        ..close(),
      _fill(const Color(0x80FFFFFF)),
    );
  }

  /// A tongue of flame growing outwards from the ring.
  void flame(double angle, double length, double width, double lean, Color color) => at(angle, 50, () {
        c.drawPath(
          Path()
            ..moveTo(-width, 3)
            ..quadraticBezierTo(-width, -length * 0.5, lean, -length)
            ..quadraticBezierTo(width * 0.2, -length * 0.45, width, 3)
            ..close(),
          _fill(color),
        );
      });

  // ── Still frames ────────────────────────────────────────────────────
  void _solid() {
    ring();
    for (var i = 0; i < 4; i++) {
      final p = polar(math.pi / 4 + i * math.pi / 2, 51);
      c.drawCircle(p, 2.6, _fill(CandyColors.darken(b, 0.15)));
      c.drawCircle(p + const Offset(-0.8, -0.8), 1, _fill(Colors.white));
    }
  }

  void _double() {
    ring(r: 49.5, width: 4);
    ring(r: 57, width: 2.4);
    for (var i = 0; i < 24; i++) {
      c.drawCircle(polar(i * _tau / 24, 53.4), 1.1, _fill(Colors.white));
    }
  }

  void _rainbow() => ring(width: 8, colors: const [
        CandyColors.red, CandyColors.orange, CandyColors.gold, CandyColors.green, CandyColors.blue, //
        CandyColors.purple, CandyColors.red,
      ]);

  void _gems() {
    glow(a, alpha: 0.35);
    ring(width: 5);
    for (var i = 0; i < 10; i++) {
      at(i * _tau / 10 - math.pi / 2, 52, () => gem(i.isEven ? 6.4 : 4.4, i.isEven ? a : b));
    }
    for (final angle in [-2.4, 0.7]) {
      sparkle(polar(angle, 62), 6, Colors.white);
    }
  }

  void _flowers({required bool moving}) {
    ring(width: 3.5, colors: const [Color(0xFF63C24F), Color(0xFF2E7D45), Color(0xFF63C24F)]);
    for (var i = 0; i < 14; i++) {
      final angle = i * _tau / 14 + 0.2;
      final sway = moving ? wave(i / 14) * 0.35 : 0.0;
      leaf(polar(angle, 51), 13, angle + 1.2 + sway, const Color(0xFF5CC265));
    }
    const petals = [Color(0xFFFF7FB4), Color(0xFFFFFFFF), Color(0xFFC79BFF)];
    // Two bouquets: lower left and upper right.
    for (final (centre, count) in [(2.35, 5), (-0.75, 3)]) {
      for (var i = 0; i < count; i++) {
        final angle = centre + (i - count ~/ 2) * 0.36;
        final big = 1 - (i - count ~/ 2).abs() * 0.2;
        final breathe = moving ? 1 + wave(i * 0.21) * 0.14 : 1.0;
        flower(polar(angle, 53), 9.5 * big * breathe, petals[i % 3], moving ? t * _tau / 5 : i.toDouble());
      }
    }
    if (!moving) return;
    // Petals carried by the wind.
    for (var i = 0; i < 7; i++) {
      final p = (t + i / 7) % 1;
      final from = polar(i * 2.3, 52);
      leaf(from + Offset(p * 16 + wave(i / 7) * 4, p * 18), 6, p * _tau + i,
          petals[i % 3].withValues(alpha: math.sin(p * math.pi)));
    }
  }

  void _laurel() {
    ring(width: 3);
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 9; i++) {
        final angle = math.pi / 2 + side * (0.18 + i * 0.27);
        for (final out in [-1.0, 1.0]) {
          leaf(polar(angle, 52), 12.5 - i * 0.4, angle + side * math.pi / 2 + out * side * 0.75, i.isEven ? a : b);
        }
      }
    }
    at(math.pi / 2, 52, () => gem(6, CandyColors.red));
  }

  void _hearts() {
    ring(width: 4);
    for (var i = 0; i < 9; i++) {
      at(i * _tau / 9 - math.pi / 2, 54, () {
        final r = i.isEven ? 7.5 : 5.2;
        outlined(heart(r), i.isEven ? a : b);
        c.drawCircle(Offset(-r * 0.4, -r * 0.35), r * 0.18, _fill(Colors.white));
      });
    }
  }

  void _candy() {
    ring(width: 9, colors: [Colors.white, Colors.white]);
    for (var i = 0; i < 14; i++) {
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 51), i * _tau / 14, _tau / 30, false,
          _line(a, 9)..strokeCap = StrokeCap.butt);
    }
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 53), math.pi * 1.05, math.pi * 0.4, false,
        _line(const Color(0xCCFFFFFF), 2));
    // A bow on top.
    at(-math.pi / 2, 54, () {
      for (final side in [-1.0, 1.0]) {
        outlined(
          Path()
            ..moveTo(0, 0)
            ..lineTo(side * 13, -8)
            ..lineTo(side * 13, 7)
            ..close(),
          b,
        );
      }
      c.drawCircle(Offset.zero, 3.6, _fill(b));
      c.drawCircle(Offset.zero, 3.6, _line(_ink, 1.1));
    });
  }

  // ── Animated frames ─────────────────────────────────────────────────
  void _energy() {
    glow(a, alpha: 0.4 + wave() * 0.12);
    ring(width: 4, spin: t * _tau);
    for (var i = 0; i < 3; i++) {
      final start = t * _tau + i * _tau / 3;
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 58), start, 1.0, false, _line(a, 2.8));
      sparkle(polar(start + 1.0, 58), 5, Colors.white);
    }
  }

  void _neon() {
    final pulse = 0.55 + wave() * 0.2;
    glow(a, r: 52, width: 20, alpha: pulse);
    glow(b, r: 61, width: 12, alpha: pulse * 0.8);
    c.drawCircle(Offset.zero, 52, _line(a, 4));
    c.drawCircle(Offset.zero, 52, _line(Colors.white, 1.4));
    for (var i = 0; i < 4; i++) {
      final start = -t * _tau + i * math.pi / 2;
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 61), start, 0.9, false, _line(b, 3.4));
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 61), start, 0.9, false, _line(Colors.white, 1));
    }
  }

  void _cosmic() {
    glow(a, alpha: 0.5);
    ring(width: 5, spin: t * _tau);
    for (var i = 0; i < 22; i++) {
      final angle = i * 2.4;
      final shine = math.sin(((t * 2 + i / 22) % 1) * math.pi);
      sparkle(polar(angle, 58 + (i * 7 % 12)), 3.6 * shine, Colors.white.withValues(alpha: shine));
    }
    for (var i = 0; i < 2; i++) {
      final angle = t * _tau + i * math.pi;
      final p = polar(angle, 61);
      c.drawCircle(p, 6.5 - i * 1.5, _fill(i == 0 ? const Color(0xFFFFB05C) : const Color(0xFF6FD8FF)));
      c.drawCircle(p + const Offset(-1.6, -1.6), 2, _fill(const Color(0x99FFFFFF)));
      c.drawOval(Rect.fromCenter(center: p, width: 19 - i * 4, height: 5), _line(Colors.white, 1.1));
    }
  }

  void _ice() {
    glow(a, alpha: 0.35);
    ring(width: 6, spin: t * _tau);
    for (var i = 0; i < 18; i++) {
      final length = 8.0 + (i * 7 % 11);
      at(i * _tau / 18, 53, () {
        outlined(
          Path()
            ..moveTo(-3.6, 0)
            ..lineTo(0, -length)
            ..lineTo(3.6, 0)
            ..close(),
          i.isEven ? const Color(0xFFE8FBFF) : const Color(0xFF9BE4FF),
        );
      });
    }
    for (var i = 0; i < 4; i++) {
      final shine = math.sin(((t + i / 4) % 1) * math.pi);
      sparkle(polar(i * 1.7 - 1.9, 64), 6 * shine, Colors.white);
    }
  }

  void _bubbles() {
    ring(width: 4);
    for (var i = 0; i < 16; i++) {
      final p = (t + i * 0.137) % 1;
      final x = polar(i * 2.4, 52);
      final centre = x + Offset(wave(i / 16) * 3, -p * 20);
      final r = (2.5 + i % 4 * 1.6) * math.sin(p * math.pi);
      c.drawCircle(centre, r, _fill(a.withValues(alpha: 0.35)));
      c.drawCircle(centre, r, _line(Colors.white, 0.9));
      c.drawCircle(centre + Offset(-r * 0.35, -r * 0.35), r * 0.22, _fill(Colors.white));
    }
  }

  void _stars() {
    glow(a, alpha: 0.4);
    ring(width: 4.5, spin: t * _tau);
    for (var i = 0; i < 8; i++) {
      final angle = i * _tau / 8 + t * _tau / 8;
      final twinkle = 1 + wave(i / 3) * 0.25;
      final p = polar(angle, 58);
      sparkle(p, (i.isEven ? 10 : 7) * twinkle, i.isEven ? CandyColors.gold : b);
      sparkle(p, (i.isEven ? 4 : 3) * twinkle, Colors.white);
    }
  }

  void _sakura() {
    glow(a, alpha: 0.35);
    ring(width: 4.5, spin: t * _tau);
    for (var i = 0; i < 6; i++) {
      final angle = i * _tau / 6 + 0.3;
      flower(polar(angle, 55), (i.isEven ? 9.5 : 6.5) * (1 + wave(i / 6) * 0.1), a, t * _tau / 5 + i);
    }
    // A whirl of petals going round.
    for (var i = 0; i < 18; i++) {
      final p = (t + i / 18) % 1;
      final angle = p * _tau + i % 3 * 0.7;
      final r = 57 + wave(i / 5) * 6 + i % 3 * 4;
      leaf(polar(angle, r), 6.5, angle * 3, i.isEven ? b : a);
    }
  }

  void _wings(Color outer, Color inner, double flap) {
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.translate(46, 4);
      c.rotate(flap);
      for (final (scale, color) in [(1.0, outer), (0.68, inner)]) {
        outlined(
          Path()
            ..moveTo(0, 6)
            ..quadraticBezierTo(14 * scale, -34 * scale, 29 * scale, -42 * scale)
            ..lineTo(24 * scale, -24 * scale)
            ..lineTo(30 * scale, -20 * scale)
            ..lineTo(19 * scale, -7 * scale)
            ..lineTo(25 * scale, 0)
            ..lineTo(11 * scale, 7 * scale)
            ..lineTo(15 * scale, 18 * scale)
            ..close(),
          color,
        );
      }
      c.restore();
    }
  }

  void _dragon() {
    glow(a, alpha: 0.5 + wave() * 0.12);
    _wings(a, b, wave() * 0.14);
    ring(width: 8, spin: t * _tau);
    // Scales along the ring.
    for (var i = 0; i < 20; i++) {
      at(i * _tau / 20, 54, () {
        outlined(
          Path()
            ..moveTo(-4, 0)
            ..lineTo(0, -7)
            ..lineTo(4, 0)
            ..close(),
          i.isEven ? CandyColors.gold : a,
        );
      });
    }
    // Horns and the jewel between them.
    for (final side in [-1.0, 1.0]) {
      outlined(
        Path()
          ..moveTo(side * 9, -52)
          ..quadraticBezierTo(side * 26, -58, side * 24, -73)
          ..quadraticBezierTo(side * 16, -62, side * 3, -58)
          ..close(),
        const Color(0xFFFFF2C8),
      );
    }
    c.save();
    c.translate(0, -55);
    gem(7 + wave(0.25), CandyColors.red);
    c.restore();
  }

  void _phoenix() {
    glow(b, alpha: 0.55 + wave() * 0.1);
    for (var i = 0; i < 9; i++) {
      final angle = math.pi / 2 + (i - 4) * 0.2;
      flame(angle, 20 - (i - 4).abs() * 1.6 + wave(i / 9) * 4, 6, wave(i / 9) * 5, i.isEven ? a : b);
    }
    _wings(a, b, wave() * 0.22);
    ring(width: 6, spin: t * _tau);
    for (var i = -2; i <= 2; i++) {
      at(-math.pi / 2 + i * 0.24, 53, () {
        outlined(
          Path()
            ..moveTo(-3.5, 0)
            ..quadraticBezierTo(-6, -10, wave(i / 5) * 3, -19 + i.abs() * 3.5)
            ..quadraticBezierTo(6, -10, 3.5, 0)
            ..close(),
          i.isEven ? b : a,
        );
      });
    }
    for (var i = 0; i < 10; i++) {
      final p = (t + i / 10) % 1;
      sparkle(polar(i * 2.2, 58) + Offset(0, -p * 14), 4 * math.sin(p * math.pi), CandyColors.gold);
    }
  }

  void _void() {
    glow(b, r: 54, width: 24, alpha: 0.5 + wave() * 0.15);
    ring(width: 7, spin: -t * _tau, colors: [a, b, a, const Color(0xFF7B2FF7), a]);
    for (var i = 0; i < 3; i++) {
      c.save();
      c.rotate(t * _tau / 3 + i * math.pi / 3);
      final orbit = Rect.fromCenter(center: Offset.zero, width: 142, height: 106);
      c.drawOval(orbit, _line(b.withValues(alpha: 0.55), 1.2));
      final angle = t * _tau * (i + 1) + i;
      for (var k = 5; k >= 0; k--) {
        final tail = angle - k * 0.12;
        final p = Offset(math.cos(tail) * 71, math.sin(tail) * 53);
        c.drawCircle(p, 4.5 - k * 0.6, _fill(b.withValues(alpha: 1 - k * 0.17)));
        if (k == 0) c.drawCircle(p, 2, _fill(Colors.white));
      }
      c.restore();
    }
  }

  void _halo() {
    glow(a, r: 55, width: 24, alpha: 0.45);
    c.save();
    c.rotate(t * _tau / 6);
    for (var i = 0; i < 18; i++) {
      c.rotate(_tau / 18);
      final long = (i % 3 == 0 ? 21.0 : 12.0) * (1 + wave(i / 6) * 0.2);
      c.drawPath(
        Path()
          ..moveTo(-3.4, -52)
          ..lineTo(0, -52 - long)
          ..lineTo(3.4, -52)
          ..close(),
        _fill((i.isEven ? Colors.white : b).withValues(alpha: 0.85)),
      );
    }
    c.restore();
    ring(width: 6, spin: t * _tau, colors: [Colors.white, a, b, a, Colors.white]);
    for (var i = 0; i < 6; i++) {
      final angle = -t * _tau + i * _tau / 6;
      sparkle(polar(angle, 62), 6.5, Colors.white);
    }
  }

  void _crown() {
    glow(CandyColors.gold, r: 55, width: 22, alpha: 0.45 + wave() * 0.12);
    ring(width: 8, spin: t * _tau);
    for (var i = 0; i < 12; i++) {
      at(i * _tau / 12 + t * _tau / 12, 52, () => gem(3.6, i.isEven ? CandyColors.red : CandyColors.blue));
    }
    final bob = wave() * 1.6;
    c.save();
    c.translate(0, -55 + bob);
    outlined(
      Path()
        ..moveTo(-21, 3)
        ..lineTo(-25, -18)
        ..lineTo(-11, -8)
        ..lineTo(0, -22)
        ..lineTo(11, -8)
        ..lineTo(25, -18)
        ..lineTo(21, 3)
        ..close(),
      CandyColors.gold,
    );
    gem(5, CandyColors.pink);
    for (final p in const [Offset(-25, -18), Offset(0, -22), Offset(25, -18)]) {
      c.drawCircle(p, 2.8, _fill(Colors.white));
      c.drawCircle(p, 2.8, _line(_ink, 0.9));
    }
    c.restore();
    for (var i = 0; i < 7; i++) {
      final p = (t * 2 + i / 7) % 1;
      sparkle(polar(i * 0.9, 63), 5 * math.sin(p * math.pi), Colors.white);
    }
  }

  // ── More themes. Still frames ignore the clock. ─────────────────────
  void _stripes() {
    ring(width: 9, colors: [a, a]);
    for (var i = 0; i < 10; i++) {
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 51), i * _tau / 10 + t * _tau / 10, _tau / 20, false,
          _line(b, 9)..strokeCap = StrokeCap.butt);
    }
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 53), math.pi * 1.05, math.pi * 0.4, false,
        _line(const Color(0xCCFFFFFF), 2));
  }

  void _pearls() {
    ring(width: 2.4);
    for (var i = 0; i < 22; i++) {
      final p = polar(i * _tau / 22, 53);
      final r = i.isEven ? 6.4 : 5.2;
      c.drawCircle(p, r + 0.9, _fill(_ink));
      c.drawCircle(p, r, _fill(i.isEven ? a : b));
      c.drawCircle(p + Offset(-r * 0.32, -r * 0.34), r * 0.3, _fill(Colors.white));
    }
  }

  void _scallop() {
    for (var i = 0; i < 16; i++) {
      final p = polar(i * _tau / 16, 54);
      c.drawCircle(p, 9.5, _fill(a));
      c.drawCircle(p, 9.5, _line(_ink, 1.2));
      c.drawCircle(p, 2.4, _fill(b));
    }
    ring(width: 5, colors: [b, a, b]);
  }

  void _gears() {
    final spin = t * _tau / 12;
    ring(width: 8);
    for (var i = 0; i < 12; i++) {
      at(i * _tau / 12 + spin, 54, () {
        outlined(
          Path()
            ..moveTo(-6, 1)
            ..lineTo(-4, -9)
            ..lineTo(4, -9)
            ..lineTo(6, 1)
            ..close(),
          a,
        );
      });
    }
    for (var i = 0; i < 6; i++) {
      c.drawCircle(polar(i * _tau / 6 - spin * 2, 51), 2.4, _fill(b));
    }
  }

  void _paws() {
    ring(width: 4);
    for (var i = 0; i < 7; i++) {
      final beat = 1 + (t == 0.2 ? 0.0 : wave(i / 7) * 0.12);
      at(i * _tau / 7 - 1.1, 58, () {
        c.scale(beat);
        outlined(Path()..addOval(Rect.fromCenter(center: const Offset(0, 3), width: 11, height: 9)), b);
        for (final (x, y) in [(-6.5, -2.0), (-2.4, -5.6), (2.4, -5.6), (6.5, -2.0)]) {
          outlined(Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 2.3)), a);
        }
      });
    }
  }

  void _clover() {
    glow(a, alpha: 0.25);
    ring(width: 4);
    for (var i = 0; i < 8; i++) {
      at(i * _tau / 8 + t * _tau / 8, 55, () {
        for (var k = 0; k < 4; k++) {
          c.save();
          c.rotate(k * math.pi / 2 + math.pi / 4);
          c.translate(0, -4.6);
          outlined(heart(4.4), i.isEven ? a : b);
          c.restore();
        }
        c.drawCircle(Offset.zero, 1.6, _fill(Colors.white));
      });
    }
  }

  void _note(Offset p, double s, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(s);
    c.drawLine(const Offset(3, 3), const Offset(3, -11), _line(_ink, 3.4));
    c.drawLine(const Offset(3, -11), const Offset(9, -7), _line(_ink, 3.4));
    c.drawLine(const Offset(3, 3), const Offset(3, -11), _line(color, 1.8));
    c.drawLine(const Offset(3, -11), const Offset(9, -7), _line(color, 1.8));
    outlined(Path()..addOval(Rect.fromCenter(center: const Offset(-0.5, 4), width: 9, height: 7)), color);
    c.restore();
  }

  void _notes() {
    ring(width: 4.5, spin: t * _tau);
    for (var i = 0; i < 8; i++) {
      final bounce = wave(i / 8 * 2) * 3;
      _note(polar(i * _tau / 8 + 0.3, 60 + bounce), i.isEven ? 1.1 : 0.85, i.isEven ? a : b);
    }
  }

  void _butterfly(Offset p, double s, double turn, double flap, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(turn);
    c.scale(s);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side * flap, 1);
      outlined(Path()..addOval(const Rect.fromLTWH(0.5, -9, 10, 10)), color);
      outlined(Path()..addOval(const Rect.fromLTWH(0.5, 0, 7.5, 7.5)), color);
      c.drawCircle(const Offset(6, -4.5), 1.8, _fill(Colors.white));
      c.restore();
    }
    c.drawLine(const Offset(0, -7), const Offset(0, 6), _line(_ink, 2.2));
    c.restore();
  }

  void _butterflies() {
    glow(a, alpha: 0.3);
    ring(width: 4);
    for (var i = 0; i < 5; i++) {
      final angle = i * _tau / 5 - 0.9 + wave(i / 5) * 0.16;
      final flap = 0.45 + 0.55 * math.sin((t * 6 + i * 0.3) * _tau).abs();
      _butterfly(polar(angle, 58 + wave(i / 5 + 0.25) * 3), i.isEven ? 1.15 : 0.85, angle + math.pi / 2, flap,
          i.isEven ? a : b);
    }
  }

  void _flake(Offset p, double r, double turn, Color color) {
    for (var k = 0; k < 6; k++) {
      final angle = turn + k * math.pi / 3;
      final tip = p + polar(angle, r);
      c.drawLine(p, tip, _line(color, r * 0.18));
      final mid = p + polar(angle, r * 0.55);
      c.drawLine(mid, mid + polar(angle + 0.8, r * 0.35), _line(color, r * 0.14));
      c.drawLine(mid, mid + polar(angle - 0.8, r * 0.35), _line(color, r * 0.14));
    }
  }

  void _snow() {
    glow(b, alpha: 0.35);
    ring(width: 5, colors: [Colors.white, b, a, b, Colors.white]);
    for (var i = 0; i < 6; i++) {
      final p = polar(i * _tau / 6 - 0.5, 58);
      _flake(p, i.isEven ? 11 : 7.5, t * _tau / 6, a);
    }
    for (var i = 0; i < 14; i++) {
      final p = (t + i * 0.131) % 1;
      c.drawCircle(polar(i * 2.3, 62) + Offset(wave(i / 7) * 4, p * 14 - 7), 1.8 * math.sin(p * math.pi),
          _fill(Colors.white));
    }
  }

  void _waves() {
    glow(a, alpha: 0.35);
    for (final (r, color, count, speed) in [(57.0, b, 9, 1.0), (52.0, a, 11, -1.0)]) {
      final path = Path();
      for (var i = 0; i <= 120; i++) {
        final angle = i * _tau / 120;
        final p = polar(angle, r + math.sin(angle * count + t * speed * _tau) * 4);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path..close(), _line(_ink, 6));
      c.drawPath(path, _line(color, 4.2));
    }
    for (var i = 0; i < 8; i++) {
      c.drawCircle(polar(i * _tau / 8 + t * _tau / 8, 64), 2.2, _fill(Colors.white));
    }
  }

  void _confetti() {
    ring(width: 4.5);
    const mix = [CandyColors.green, CandyColors.blue, CandyColors.orange];
    for (var i = 0; i < 30; i++) {
      final p = (t + i * 0.073) % 1;
      final centre = polar(i * 2.4, 56 + i % 4 * 4) + Offset(0, p * 10 - 5);
      final color = i % 3 == 0 ? a : (i % 3 == 1 ? b : mix[i % 9 ~/ 3]);
      c.save();
      c.translate(centre.dx, centre.dy);
      c.rotate(i + p * _tau);
      if (i % 4 == 0) {
        c.drawCircle(Offset.zero, 2.6, _fill(color));
      } else {
        c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 7, height: 3.4), const Radius.circular(1)),
            _fill(color));
      }
      c.restore();
    }
  }

  void _comet() {
    glow(a, alpha: 0.35);
    ring(width: 4, spin: t * _tau);
    for (var i = 0; i < 3; i++) {
      final head = t * _tau + i * _tau / 3;
      for (var k = 18; k >= 0; k--) {
        final fade = 1 - k / 19;
        c.drawCircle(polar(head - k * 0.055, 59), 6.5 * fade, _fill(a.withValues(alpha: fade * 0.85)));
      }
      c.drawCircle(polar(head, 59), 4, _fill(b));
      sparkle(polar(head, 59), 9, Colors.white);
    }
  }

  void _aurora() {
    for (var i = 0; i < 3; i++) {
      final color = i == 1 ? b : a;
      final path = Path();
      for (var k = 0; k <= 120; k++) {
        final angle = k * _tau / 120;
        final p = polar(angle, 55 + i * 4 + math.sin(angle * (3 + i) + t * _tau * (i.isEven ? 1 : -1)) * (4 + i * 1.5));
        k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path..close(), _line(color.withValues(alpha: 0.28), 11));
      c.drawPath(path, _line(color.withValues(alpha: 0.75), 2.6));
    }
    ring(width: 4, spin: t * _tau, colors: [a, b, a, b, a]);
    for (var i = 0; i < 9; i++) {
      final shine = math.sin(((t + i / 9) % 1) * math.pi);
      sparkle(polar(i * 2.1, 64), 5 * shine, Colors.white);
    }
  }

  void _runes() {
    glow(a, r: 58, width: 20, alpha: 0.4 + wave() * 0.12);
    ring(width: 5, colors: [b, a, b, a, b]);
    c.drawCircle(Offset.zero, 68, _line(a.withValues(alpha: 0.7), 1.4));
    c.save();
    c.rotate(t * _tau / 10);
    for (var i = 0; i < 10; i++) {
      at(i * _tau / 10, 61, () {
        final rng = math.Random(i + 4);
        final path = Path()..moveTo(rng.nextDouble() * 6 - 3, -5);
        for (var k = 0; k < 3; k++) {
          path.lineTo(rng.nextDouble() * 8 - 4, -5 + (k + 1) * 10 / 3);
        }
        c.drawPath(path, _line(a, 3.2));
        c.drawPath(path, _line(Colors.white, 1.2));
      });
    }
    c.restore();
    for (var i = 0; i < 3; i++) {
      sparkle(polar(-t * _tau + i * _tau / 3, 68), 6, Colors.white);
    }
  }

  void _bat(Offset p, double s, double flap, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(s);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(flap);
      outlined(
        Path()
          ..moveTo(2, -2)
          ..quadraticBezierTo(8, -10, 16, -6)
          ..quadraticBezierTo(12, -3, 12, 2)
          ..quadraticBezierTo(8, -1, 7, 4)
          ..quadraticBezierTo(5, 1, 2, 3)
          ..close(),
        color,
      );
      c.restore();
    }
    outlined(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 6, height: 8)), color);
    c.drawCircle(const Offset(-1.4, -1), 0.9, _fill(CandyColors.gold));
    c.drawCircle(const Offset(1.4, -1), 0.9, _fill(CandyColors.gold));
    c.restore();
  }

  void _bats() {
    glow(b, r: 55, width: 22, alpha: 0.5);
    ring(width: 5.5, spin: t * _tau, colors: [a, b, a, b, a]);
    for (var i = 0; i < 5; i++) {
      final angle = i * _tau / 5 - 1.2 + t * _tau / 5;
      _bat(polar(angle, 61), i.isEven ? 1.1 : 0.8, math.sin((t * 5 + i * 0.2) * _tau) * 0.35, i.isEven ? b : a);
    }
  }

  void _pixel() {
    final shift = (t * 8).floor();
    for (var i = 0; i < 32; i++) {
      final p = polar(i * _tau / 32, 54);
      final square = Rect.fromCenter(center: p, width: 9, height: 9);
      c.drawRect(square.inflate(1), _fill(_ink));
      c.drawRect(square, _fill((i + shift) % 4 < 2 ? a : b));
      c.drawRect(Rect.fromLTWH(square.left + 1.2, square.top + 1.2, 2.6, 2.6), _fill(const Color(0xB3FFFFFF)));
    }
  }
}
