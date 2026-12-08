import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../cosmetics/domain/board_frame_catalog.dart';
import '../../../cosmetics/presentation/widgets/scene_art.dart';

export '../../../cosmetics/domain/board_frame_catalog.dart';

part 'board_motifs.dart';

/// Background, bevelled ring, corner gems and a light that travels around.
class GemFrame extends StatefulWidget {
  final GemFrameStyle style;
  const GemFrame({super.key, required this.style});

  @override
  State<GemFrame> createState() => _GemFrameState();
}

class _GemFrameState extends State<GemFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  void _sync() {
    if (!widget.style.moving || MediaQuery.of(context).disableAnimations) {
      _shine.stop();
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GemFrame old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: GemFramePainter(widget.style, _shine),
      ),
    );
  }
}

class GemFramePainter extends CustomPainter {
  final GemFrameStyle style;
  final Animation<double> shine;

  GemFramePainter(this.style, this.shine) : super(repaint: shine);

  /// 0 under a corner stone, 1 once a decoration is clear of it.
  static double cornerFade(double distance, double band) => ((distance - band * 0.7) / (band * 0.9)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final band = side * GemFrameStyle.inset;
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(rect.deflate(band * 0.12), Radius.circular(band * 1.1));
    final inner = RRect.fromRectAndRadius(rect.deflate(band * 0.92), Radius.circular(band * 0.45));

    // Soft coloured halo around the whole board.
    canvas.drawRRect(
      outer.shift(Offset(0, band * 0.32)),
      Paint()
        ..color = const Color(0x99100428)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, band * 0.3),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..color = style.base.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, band * 0.55),
    );

    // Bevelled ring: light from the top left.
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.light, style.base, style.dark, style.base],
          stops: const [0.0, 0.35, 0.75, 1.0],
        ).createShader(rect),
    );
    canvas.drawRRect(
      outer.deflate(band * 0.1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band * 0.09
        ..color = Colors.white.withValues(alpha: 0.45),
    );

    // Travelling light on the ring.
    _moulding(canvas, rect, outer, band);

    if (style.moving) {
      canvas.drawRRect(
        outer.deflate(band * 0.45),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = band * 0.4
          ..shader = SweepGradient(
            // Two lights chasing each other, each with a long soft tail.
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.7),
              Colors.transparent,
              Colors.transparent,
              style.light.withValues(alpha: 0.7),
              Colors.transparent,
              Colors.transparent,
            ],
            stops: const [0.0, 0.14, 0.17, 0.5, 0.64, 0.67, 1.0],
            transform: GradientRotation(shine.value * 2 * math.pi),
          ).createShader(rect),
      );
    }

    // Dark lip and the well that holds the cells.
    canvas.drawRRect(inner.inflate(band * 0.12), Paint()..color = style.dark);
    canvas.drawRRect(
      inner,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.lerp(style.well, style.base, 0.22)!, style.well],
          radius: 0.8,
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRRect(inner);
    canvas.drawRRect(
      inner.shift(Offset(0, band * 0.22)).inflate(band * 0.2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band * 0.5
        ..color = const Color(0xA6080214)
        ..maskFilter = style.moving ? null : MaskFilter.blur(BlurStyle.normal, band * 0.22),
    );
    canvas.restore();

    _Motifs(canvas, size, band, style, style.moving ? shine.value : 0.2).draw();

    // The crystal series and the scenes own their corners.
    if (style.group == BoardFrameGroup.crystal || style.motif.scene != null) return;

    final c = band * 0.72;
    // Clockwise, so the glint hops from corner to corner.
    final corners = [
      Offset(c, c),
      Offset(size.width - c, c),
      Offset(size.width - c, size.height - c),
      Offset(c, size.height - c),
    ];
    for (var i = 0; i < corners.length; i++) {
      final glint = style.moving ? math.max(0.0, math.cos((shine.value * 2 - i / 4) * 2 * math.pi)) : 0.0;
      if (glint > 0) {
        canvas.drawCircle(
            corners[i], band * (0.56 + 0.3 * glint), Paint()..color = style.light.withValues(alpha: 0.45 * glint));
      }
      _gem(canvas, corners[i], band * 0.56);
      if (glint > 0.7) _glint(canvas, corners[i], band * 0.8 * (glint - 0.7) / 0.3, shine.value * math.pi);
    }
  }

  /// A four pointed sparkle.
  /// Light on the upper side of a convex band and shade under it.
  void _moulding(Canvas canvas, Rect rect, RRect outer, double band) {
    Paint stroke(double width, List<Color> colors) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      // Moving frames repaint every tick during a game: no blur there.
      ..maskFilter = style.moving ? null : MaskFilter.blur(BlurStyle.normal, width * 0.3)
      ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors).createShader(rect);

    canvas.drawRRect(
      outer.deflate(band * 0.3),
      stroke(band * 0.26, [Colors.white.withValues(alpha: 0.9), Colors.white.withValues(alpha: 0.15)]),
    );
    canvas.drawRRect(
      outer.deflate(band * 0.66),
      stroke(band * 0.26, [style.dark.withValues(alpha: 0.2), style.dark.withValues(alpha: 0.95)]),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band * 0.1
        ..color = Color.lerp(style.dark, Colors.black, 0.45)!,
    );
  }

  void _glint(Canvas canvas, Offset at, double r, double turn) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = turn + i * math.pi / 4;
      final p = at + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * 0.18);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = Colors.white);
  }

  void _gem(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(center, r * 1.18, Paint()..color = style.dark);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          colors: [Colors.white, style.light, style.base, style.dark],
          stops: const [0.0, 0.25, 0.65, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(
      center.translate(-r * 0.32, -r * 0.38),
      r * 0.18,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(GemFramePainter old) => old.style.id != style.id;
}
