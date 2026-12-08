import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'widgets/chest_show.dart' show starPath;

/// What floats in the air of a world.
enum _Float { leaf, page, spark, petal, snow }

/// What grows on the hills of a world.
enum _Prop { tree, books, column, flower }

class _Look {
  final List<Color> sky;
  final Color far, near, accent;
  final _Float float;
  final _Prop prop;

  const _Look(this.sky, this.far, this.near, this.accent, this.float, this.prop);
}

const _looks = <_Look>[
  // Forest
  _Look([Color(0xFF4FC3F7), Color(0xFFB2F5C8)], Color(0xFF66CC7A), Color(0xFF2E9E57), Color(0xFFFFE066),
      _Float.leaf, _Prop.tree),
  // Academy
  _Look([Color(0xFF3949AB), Color(0xFFB388FF)], Color(0xFF7E57C2), Color(0xFF4527A0), Color(0xFFFF80AB),
      _Float.page, _Prop.books),
  // Temple at sunset
  _Look([Color(0xFFFF6F91), Color(0xFFFFD27F)], Color(0xFFE0915A), Color(0xFFA9552F), Color(0xFFFFF3B0),
      _Float.spark, _Prop.column),
  // Meadow
  _Look([Color(0xFF29B6F6), Color(0xFFFFF59D)], Color(0xFF9CCC65), Color(0xFF558B2F), Color(0xFFFF8A65),
      _Float.petal, _Prop.flower),
  // Candy beach
  _Look([Color(0xFF00BCD4), Color(0xFFFFE0A3)], Color(0xFFF6C467), Color(0xFFE39B3D), Color(0xFFFFF176),
      _Float.spark, _Prop.flower),
  // Snowy peaks
  _Look([Color(0xFF5C9CE6), Color(0xFFE3F4FF)], Color(0xFFBBDEF5), Color(0xFF6FA8D6), Color(0xFFFFFFFF),
      _Float.snow, _Prop.tree),
  // Cookie desert
  _Look([Color(0xFFFF8A50), Color(0xFFFFE29A)], Color(0xFFEBA24C), Color(0xFFB4672A), Color(0xFFFFF3C4),
      _Float.petal, _Prop.column),
  // Crystal cave
  _Look([Color(0xFF1B1145), Color(0xFF5B3FA8)], Color(0xFF3E2C80), Color(0xFF241757), Color(0xFF6FF0E8),
      _Float.spark, _Prop.column),
  // Chocolate volcano
  _Look([Color(0xFF3B140C), Color(0xFFD9541E)], Color(0xFF6B2F1A), Color(0xFF3F1A0E), Color(0xFFFFB02E),
      _Float.spark, _Prop.column),
  // Cloud kingdom
  _Look([Color(0xFF6FB7F5), Color(0xFFFFD9F0)], Color(0xFFE8E2FF), Color(0xFFB9A8F0), Color(0xFFFFE066),
      _Float.petal, _Prop.flower),
];

_Look _lookOf(int stageNum) => _looks[(stageNum - 1) % _looks.length];

/// Sky colours of a world, top to bottom.
List<Color> worldSky(int stageNum) => _lookOf(stageNum).sky;

/// Illustration of a world (a top-down map).
String worldArt(int stageNum) => 'assets/worlds/world_$stageNum.jpg';

/// Background of a world: its illustration, which travels with [scroll] as the
/// player goes down the levels, and things floating in the air. A painted
/// landscape stands in while there is no illustration. Only [animate] scenes
/// move on their own.
class WorldScenery extends StatefulWidget {
  final int stageNum;
  final ScrollController? scroll;
  final bool animate;

  const WorldScenery({super.key, required this.stageNum, this.scroll, this.animate = true});

  @override
  State<WorldScenery> createState() => _WorldSceneryState();
}

class _WorldSceneryState extends State<WorldScenery> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 20));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(widget.stageNum);
    final hills = RepaintBoundary(child: CustomPaint(painter: _HillsPainter(look), size: Size.infinite));

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: look.sky),
            ),
          ),
          RepaintBoundary(child: CustomPaint(painter: _SkyPainter(look, _clock))),
          hills,
          _ArtStrip(art: worldArt(widget.stageNum), mirror: widget.stageNum <= 4, scroll: widget.scroll),
          RepaintBoundary(child: CustomPaint(painter: _FloatPainter(look, _clock))),
        ],
      ),
    );
  }
}

/// The illustration at full width, repeated downwards. Painted worlds (1 to 4)
/// turn every other copy upside down so the joins match; the rendered ones are
/// seamless and stay upright, since their trees and towers stand up.
class _ArtStrip extends StatelessWidget {
  final String art;
  final bool mirror;
  final ScrollController? scroll;

  const _ArtStrip({required this.art, required this.mirror, required this.scroll});

  /// Height of the art for each unit of width (2:3 images).
  static const _tall = 1.5;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final height = box.maxWidth * _tall;
          Widget strip(double offset) {
            final first = (offset / height).floor();
            final last = ((offset + box.maxHeight) / height).floor();
            return Stack(
              children: [
                for (var i = first; i <= last; i++)
                  Positioned(
                    key: Key('scenery-tile-$i'),
                    top: i * height - offset,
                    left: 0,
                    width: box.maxWidth,
                    height: height,
                    child: Transform.flip(
                      flipY: mirror && i.isOdd,
                      child: Image.asset(
                        art,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
              ],
            );
          }

          final controller = scroll;
          if (controller == null) return strip(0);
          return AnimatedBuilder(
            animation: controller,
            builder: (context, _) => strip(controller.hasClients ? math.max(0, controller.offset) : 0),
          );
        },
      );
}

/// Sun with turning rays and clouds crossing the sky.
class _SkyPainter extends CustomPainter {
  final _Look look;
  final Animation<double> clock;

  _SkyPainter(this.look, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final sun = Offset(size.width * 0.84, size.height * 0.2);
    final ray = Paint()..color = Colors.white.withValues(alpha: 0.14);
    final rays = Rect.fromCircle(center: sun, radius: unit * 0.38);
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(rays, i * math.pi / 6 + clock.value * math.pi / 3, math.pi / 12, true, ray);
    }
    canvas.drawCircle(sun, unit * 0.09, Paint()..color = look.accent);

    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.75);
    for (var i = 0; i < 4; i++) {
      final w = unit * (0.16 + 0.04 * (i % 3));
      final x = ((i * 0.31 + clock.value * (i.isEven ? 1 : 2)) % 1) * (size.width + w * 2) - w;
      final y = size.height * (0.1 + 0.1 * i);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: w * 0.34), cloud);
      canvas.drawCircle(Offset(x - w * 0.12, y - w * 0.08), w * 0.18, cloud);
      canvas.drawCircle(Offset(x + w * 0.14, y - w * 0.05), w * 0.14, cloud);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.look != look;
}

class _HillsPainter extends CustomPainter {
  final _Look look;
  const _HillsPainter(this.look);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    double farY(double x) => size.height * 0.66 + math.sin(x / size.width * math.pi * 3) * size.height * 0.06;
    double nearY(double x) => size.height * 0.82 + math.cos(x / size.width * math.pi * 2.4) * size.height * 0.05;

    void hill(double Function(double) y, Color color) {
      final path = Path()..moveTo(0, size.height + 40);
      for (var i = 0; i <= 48; i++) {
        final x = size.width * i / 48;
        path.lineTo(x, y(x));
      }
      path
        ..lineTo(size.width, size.height + 40)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    hill(farY, look.far);
    for (final f in [0.08, 0.3, 0.72, 0.93]) {
      _prop(canvas, Offset(size.width * f, farY(size.width * f) + 4), unit * 0.09);
    }
    hill(nearY, look.near);
    for (final f in [0.17, 0.5, 0.84]) {
      _prop(canvas, Offset(size.width * f, nearY(size.width * f) + 8), unit * 0.13);
    }
  }

  /// One prop standing at [at], [s] tall.
  void _prop(Canvas canvas, Offset at, double s) {
    Paint fill(Color c) => Paint()..color = c;
    final dark = Color.lerp(look.near, Colors.black, 0.25)!;
    final light = Color.lerp(look.far, Colors.white, 0.45)!;
    RRect box(double l, double t, double w, double h) => RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx + l * s, at.dy + t * s, w * s, h * s), Radius.circular(s * 0.06));

    switch (look.prop) {
      case _Prop.tree:
        canvas.drawRRect(box(-0.07, -0.45, 0.14, 0.45), fill(const Color(0xFF8D5A3B)));
        canvas.drawCircle(at + Offset(0, -s * 0.75), s * 0.38, fill(dark));
        canvas.drawCircle(at + Offset(-s * 0.1, -s * 0.85), s * 0.22, fill(light));
      case _Prop.books:
        const colors = [Color(0xFFFF5C8A), Color(0xFFFFD54F), Color(0xFF4DD0E1)];
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(box(-0.4 + i * 0.07, -0.22 * (i + 1), 0.72, 0.2), fill(colors[i]));
        }
      case _Prop.column:
        canvas.drawRRect(box(-0.16, -0.9, 0.32, 0.9), fill(const Color(0xFFFFF1D6)));
        canvas.drawRRect(box(-0.26, -1.02, 0.52, 0.14), fill(const Color(0xFFFFE0A3)));
        for (final x in [-0.08, 0.04]) {
          canvas.drawRRect(box(x, -0.86, 0.04, 0.8), fill(const Color(0xFFD9B27C)));
        }
      case _Prop.flower:
        canvas.drawRRect(box(-0.03, -0.55, 0.06, 0.55), fill(dark));
        final head = at + Offset(0, -s * 0.62);
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 2 / 5;
          canvas.drawCircle(head + Offset(math.cos(a), math.sin(a)) * s * 0.17, s * 0.14, fill(look.accent));
        }
        canvas.drawCircle(head, s * 0.11, fill(const Color(0xFFFFE066)));
    }
  }

  @override
  bool shouldRepaint(_HillsPainter old) => old.look != look;
}

/// Leaves, pages, sparks, petals or snow drifting across the screen.
class _FloatPainter extends CustomPainter {
  final _Look look;
  final Animation<double> clock;

  _FloatPainter(this.look, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(look.prop.index + 3);
    for (var i = 0; i < 26; i++) {
      final baseX = rng.nextDouble();
      final baseY = rng.nextDouble();
      final laps = 1 + rng.nextInt(3);
      // Sparks rise, everything else falls.
      final travel = (baseY + clock.value * laps * (look.float == _Float.spark ? -1 : 1)) % 1;
      final sway = math.sin(clock.value * math.pi * 2 * (laps + 2) + i) * 18;
      final s = 5 + rng.nextDouble() * 7;
      canvas.save();
      canvas.translate(baseX * size.width + sway, travel * size.height);
      canvas.rotate(clock.value * math.pi * 2 * laps + i);
      switch (look.float) {
        case _Float.leaf:
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: s * 2, height: s),
              Paint()..color = (i.isEven ? const Color(0xFFC5E1A5) : look.accent).withValues(alpha: 0.9));
        case _Float.page:
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: s * 1.3, height: s * 1.7), const Radius.circular(2)),
              Paint()..color = Colors.white.withValues(alpha: 0.7));
        case _Float.spark:
          canvas.drawPath(starPath(s), Paint()..color = look.accent.withValues(alpha: 0.9));
        case _Float.petal:
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s),
              Paint()..color = (i.isEven ? const Color(0xFFFFB3C7) : Colors.white).withValues(alpha: 0.9));
        case _Float.snow:
          canvas.drawCircle(Offset.zero, s * 0.45, Paint()..color = Colors.white.withValues(alpha: 0.95));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FloatPainter old) => old.look != look;
}
