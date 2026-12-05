import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/background_cosmetic.dart';

/// The background of a board: its picture and, for some, a quiet movement on
/// top. Everything is slow, faint and sparse so the numbers stay in charge.
class BoardBackdrop extends StatefulWidget {
  final BackgroundCosmetic background;

  /// Keeps it motionless, whatever the background does.
  final bool still;

  const BoardBackdrop({super.key, required this.background, this.still = false});

  static const loop = Duration(seconds: 16);

  @override
  State<BoardBackdrop> createState() => _BoardBackdropState();
}

class _BoardBackdropState extends State<BoardBackdrop> with SingleTickerProviderStateMixin {
  AnimationController? _clock;

  bool get _moves =>
      widget.background.motion != null && !widget.still && !MediaQuery.of(context).disableAnimations;

  void _sync() {
    if (!_moves) {
      _clock?.stop();
      return;
    }
    final clock = _clock ??= AnimationController(vsync: this, duration: BoardBackdrop.loop);
    if (!clock.isAnimating) clock.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BoardBackdrop old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = widget.background.motion;
    final clock = _clock;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.background.assetPath, fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(0.85)),
          if (motion != null && clock != null)
            RepaintBoundary(child: CustomPaint(painter: _MotionPainter(motion, clock))),
        ],
      ),
    );
  }
}

class _MotionPainter extends CustomPainter {
  final BackgroundMotion motion;
  final Animation<double> clock;

  _MotionPainter(this.motion, this.clock) : super(repaint: clock);

  static const _tau = math.pi * 2;

  /// A fixed pseudo-random number for the piece [i].
  static double _seed(int i, int salt) {
    final v = math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  static double _frac(double v) => v - v.floorToDouble();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final t = clock.value;
    final s = size.shortestSide;
    final paint = Paint();
    Color white(double a) => Colors.white.withValues(alpha: a);
    Color tint(int rgb, double a) => Color(0xFF000000 | rgb).withValues(alpha: a);

    /// Position of a piece travelling down (or up) once or twice per loop.
    Offset travel(int i, {required bool down, double sway = 0.03}) {
      final p = _frac(_seed(i, 2) + t * (1 + i % 2));
      final x = _seed(i, 1) + sway * math.sin((t * 2 + _seed(i, 3)) * _tau);
      return Offset(x * size.width, (down ? p : 1 - p) * size.height * 1.1 - size.height * 0.05);
    }

    void blob(Offset at, double w, double h, double turn, Color color) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(turn);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), paint..color = color);
      canvas.restore();
    }

    switch (motion) {
      case BackgroundMotion.twinkle:
        for (var i = 0; i < 26; i++) {
          final shine = math.max(0.0, math.sin((t * (2 + i % 3) + _seed(i, 3)) * _tau));
          final at = Offset(_seed(i, 1) * size.width, _seed(i, 2) * size.height);
          canvas.drawCircle(at, s * 0.012 * shine, paint..color = white(0.12 * shine));
          canvas.drawCircle(at, s * 0.004, paint..color = white(0.45 * shine));
        }
      case BackgroundMotion.snow:
        for (var i = 0; i < 26; i++) {
          canvas.drawCircle(travel(i, down: true), s * (0.004 + _seed(i, 4) * 0.006), paint..color = white(0.32));
        }
      case BackgroundMotion.petals:
        for (var i = 0; i < 14; i++) {
          blob(travel(i, down: true, sway: 0.08), s * 0.03, s * 0.016, (t * 3 + _seed(i, 4)) * _tau, tint(0xFFB3D1, 0.34));
        }
      case BackgroundMotion.leaves:
        for (var i = 0; i < 11; i++) {
          blob(travel(i, down: true, sway: 0.1), s * 0.036, s * 0.017, math.sin((t * 2 + _seed(i, 4)) * _tau) * 1.4,
              tint(i.isEven ? 0xFF9F4A : 0xE8C04A, 0.32));
        }
      case BackgroundMotion.bubbles:
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.003;
        for (var i = 0; i < 18; i++) {
          canvas.drawCircle(travel(i, down: false), s * (0.007 + _seed(i, 4) * 0.018), paint..color = white(0.26));
        }
      case BackgroundMotion.embers:
        for (var i = 0; i < 22; i++) {
          final at = travel(i, down: false, sway: 0.04);
          final fade = (at.dy / size.height).clamp(0.0, 1.0);
          canvas.drawCircle(at, s * 0.012, paint..color = tint(0xFF8A2A, 0.1 * fade));
          canvas.drawCircle(at, s * 0.004, paint..color = tint(0xFFD27A, 0.5 * fade));
        }
      case BackgroundMotion.fireflies:
        for (var i = 0; i < 15; i++) {
          final at = Offset(
            (_seed(i, 1) + 0.05 * math.sin((t + _seed(i, 3)) * _tau)) * size.width,
            (_seed(i, 2) + 0.05 * math.cos((t * 2 + _seed(i, 4)) * _tau)) * size.height,
          );
          final shine = 0.35 + 0.65 * math.max(0.0, math.sin((t * 3 + _seed(i, 5)) * _tau));
          canvas.drawCircle(at, s * 0.022, paint..color = tint(0xE8FF7A, 0.07 * shine));
          canvas.drawCircle(at, s * 0.005, paint..color = tint(0xF4FFB0, 0.55 * shine));
        }
      case BackgroundMotion.rain:
        paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * 0.0025;
        for (var i = 0; i < 30; i++) {
          final p = _frac(_seed(i, 2) + t * 9);
          final from = Offset(_seed(i, 1) * size.width, p * size.height * 1.1 - size.height * 0.05);
          canvas.drawLine(from, from + Offset(-s * 0.008, s * 0.034), paint..color = tint(0xBFDBFF, 0.2));
        }
      case BackgroundMotion.glow:
        // Great soft lights wandering about.
        for (var i = 0; i < 4; i++) {
          final at = Offset(
            (0.5 + 0.38 * math.sin((t + i / 4) * _tau)) * size.width,
            (_seed(i, 2) * 0.8 + 0.1 + 0.08 * math.cos((t * 2 + i / 4) * _tau)) * size.height,
          );
          final color = const [0x5CF2B0, 0x35C8FF, 0xC77DFF, 0xFF8AD0][i];
          for (var ring = 5; ring >= 1; ring--) {
            canvas.drawCircle(at, s * 0.045 * ring, paint..color = tint(color, 0.028));
          }
        }
      case BackgroundMotion.comets:
        paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final p = _frac(t * 2 + i / 3);
          if (p > 0.3) continue;
          final q = p / 0.3;
          final head = Offset((_seed(i, 1) * 0.6 + q * 0.55) * size.width, (_seed(i, 2) * 0.5 + q * 0.35) * size.height);
          final fade = math.sin(q * math.pi);
          for (var k = 0; k < 8; k++) {
            canvas.drawLine(
              head - Offset(0.55, 0.35) * (s * 0.022 * k),
              head - Offset(0.55, 0.35) * (s * 0.022 * (k + 1)),
              paint
                ..strokeWidth = s * 0.006 * (1 - k / 9)
                ..color = white(0.4 * fade * (1 - k / 8)),
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(_MotionPainter old) => old.motion != motion;
}
