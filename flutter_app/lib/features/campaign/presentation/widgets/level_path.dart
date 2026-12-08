import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../menu/presentation/widgets/sunburst.dart';
import 'bouncy.dart';
import 'chest_show.dart' show starPath;
import '../../../../l10n/l10n.dart';

/// The piece of road that crosses one row of the path: it comes from the node
/// above and goes to the node below. Offsets are horizontal, from the left.
class TrailSegment extends StatelessWidget {
  final double? from;
  final double at;
  final double? to;

  /// The player already walked the part above / below this node.
  final bool walkedIn;
  final bool walkedOut;

  const TrailSegment({
    super.key,
    required this.from,
    required this.at,
    required this.to,
    required this.walkedIn,
    required this.walkedOut,
  });

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _TrailPainter(from, at, to, walkedIn, walkedOut), size: Size.infinite);
}

class _TrailPainter extends CustomPainter {
  final double? from, to;
  final double at;
  final bool walkedIn, walkedOut;

  const _TrailPainter(this.from, this.at, this.to, this.walkedIn, this.walkedOut);

  @override
  void paint(Canvas canvas, Size size) {
    final node = Offset(at, size.height / 2);
    final before = from;
    final after = to;
    // Half way to each neighbour: the next row continues from the same point.
    if (before != null) {
      _road(canvas, Offset((before + at) / 2, 0), node, walkedIn);
    }
    if (after != null) {
      _road(canvas, node, Offset((after + at) / 2, size.height), walkedOut);
    }
  }

  void _road(Canvas canvas, Offset a, Offset b, bool walked) {
    Paint stroke(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w
      ..color = c;
    canvas.drawLine(a + const Offset(0, 4), b + const Offset(0, 4), stroke(const Color(0x59000000), 30));
    canvas.drawLine(a, b, stroke(walked ? const Color(0xFFB9731E) : const Color(0xFF7A5C48), 28));
    canvas.drawLine(a, b, stroke(walked ? const Color(0xFFFFD257) : const Color(0xFFE8D3AC), 20));
    // Stepping stones along the road.
    for (var i = 1; i <= 3; i++) {
      final p = Offset.lerp(a, b, i / 3.4)!;
      canvas.drawOval(Rect.fromCenter(center: p, width: 11, height: 8),
          Paint()..color = walked ? const Color(0xFFFFF6C9) : const Color(0xFFB79B78));
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.from != from || old.at != at || old.to != to || old.walkedIn != walkedIn || old.walkedOut != walkedOut;
}

enum BadgeState { locked, done, current }

/// A level: a glossy token standing on a stone pedestal. Its shape belongs to
/// the world (rosette, crystal, sun medallion, flower).
class LevelBadge extends StatelessWidget {
  final int level;
  final int stageNum;
  final BadgeState state;
  final int stars;
  final bool boss;

  const LevelBadge({
    super.key,
    required this.level,
    required this.stageNum,
    required this.state,
    this.stars = 0,
    this.boss = false,
  });

  static const width = 104.0;
  static const height = 96.0;

  Color get _color {
    if (state == BadgeState.locked) return const Color(0xFF9C93AE);
    if (boss) return const Color(0xFFE53958);
    if (state == BadgeState.current) return CandyColors.pink;
    return switch ((stageNum - 1) % 4) {
      0 => const Color(0xFF38B44A),
      1 => const Color(0xFF5468E8),
      2 => const Color(0xFFF08A24),
      _ => const Color(0xFF9C4DCC),
    };
  }

  @override
  Widget build(BuildContext context) {
    final current = state == BadgeState.current;
    Widget token = SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(width, height),
            painter: _TokenPainter(_color, (stageNum - 1) % 4, boss, state == BadgeState.done ? stars : null),
          ),
          Positioned(
            top: 26,
            child: state == BadgeState.locked
                ? const Icon(Icons.lock_rounded, color: Colors.white, size: 24)
                : Text('$level',
                    style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 21,
                        color: Colors.white,
                        shadows: candyTextShadow)),
          ),
        ],
      ),
    );
    if (!current) return token;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 4,
          child: Sunburst(size: 70, color: const Color(0xB3FFF3A0), child: const SizedBox.square(dimension: 70)),
        ),
        Bouncy(child: token),
        Positioned(
          top: -14,
          child: Bouncy(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: CandyColors.pink, width: 2.5),
              ),
              child: Text(context.l10n.campaignJuga,
                  style: TextStyle(fontFamily: CandyFonts.display, fontSize: 12, color: CandyColors.pink)),
            ),
          ),
        ),
      ],
    );
  }
}

class _TokenPainter extends CustomPainter {
  final Color color;
  final int world;
  final bool boss;

  /// Stars won, or null when the level is not finished.
  final int? stars;

  const _TokenPainter(this.color, this.world, this.boss, this.stars);

  /// The outline of the token of this world, centred on [c] with radius [r].
  Path _shape(Offset c, double r) {
    Path polar(int steps, double Function(double a) radius) {
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final a = -math.pi / 2 + i * math.pi * 2 / steps;
        final d = radius(a + math.pi / 2);
        final p = c + Offset(math.cos(a), math.sin(a)) * d;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    return switch (world) {
      // Forest: rosette of leaves.
      0 => polar(96, (a) => r * (0.93 + 0.1 * math.cos(a * 8).abs())),
      // Academy: cut crystal.
      1 => polar(6, (a) => r * 1.08),
      // Temple: sun medallion.
      2 => polar(24, (a) => r * (((a / (math.pi / 12)).round().isEven) ? 1.12 : 0.92)),
      // Meadow: flower.
      _ => polar(120, (a) => r * (0.86 + 0.24 * math.cos(a * 3).abs())),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = c;

    // Stone pedestal: shadow, side and top.
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 82), width: 82, height: 22), fill(const Color(0x59000000)));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 74), width: 74, height: 26), fill(const Color(0xFF8D7A6B)));
    canvas.drawRect(Rect.fromLTRB(cx - 37, 66, cx + 37, 74), fill(const Color(0xFF8D7A6B)));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 66), width: 74, height: 26), fill(const Color(0xFFE9DCC6)));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 66), width: 56, height: 17), fill(const Color(0xFFC9B79C)));

    // Token: dark thickness below, white rim, glossy face.
    final centre = Offset(cx, 39);
    const r = 28.0;
    canvas.drawPath(_shape(centre + const Offset(0, 7), r), fill(CandyColors.darken(color)));
    final face = _shape(centre, r);
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CandyColors.lighten(color), color, CandyColors.darken(color, 0.15)],
        ).createShader(Rect.fromCircle(center: centre, radius: r)),
    );
    canvas.drawPath(face, line(boss ? CandyColors.gold : Colors.white, 4));
    canvas.drawOval(Rect.fromCenter(center: centre + const Offset(-6, -14), width: 22, height: 9),
        fill(const Color(0x80FFFFFF)));

    if (boss) {
      final crown = Path()
        ..moveTo(cx - 17, 10)
        ..lineTo(cx - 19, -9)
        ..lineTo(cx - 8, 0)
        ..lineTo(cx, -13)
        ..lineTo(cx + 8, 0)
        ..lineTo(cx + 19, -9)
        ..lineTo(cx + 17, 10)
        ..close();
      canvas.drawPath(crown, fill(CandyColors.gold));
      canvas.drawPath(crown, line(const Color(0xFF8A5300), 2.5));
    }

    // Three stars in an arc over the pedestal.
    final won = stars;
    if (won != null) {
      for (var i = 0; i < 3; i++) {
        final side = i - 1;
        canvas.save();
        canvas.translate(cx + side * 22, side == 0 ? 78 : 72);
        canvas.rotate(side * 0.3);
        final star = starPath(side == 0 ? 12 : 10.5);
        canvas.drawPath(star, fill(i < won ? const Color(0xFFFFD21F) : const Color(0xFF6E6478)));
        canvas.drawPath(star, line(const Color(0xFF5A3300), 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_TokenPainter old) =>
      old.color != color || old.world != world || old.boss != boss || old.stars != stars;
}
