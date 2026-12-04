import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Frames drawn in code, so they fit the grid exactly at any size.
class GemFrameStyle {
  final Color light;
  final Color base;
  final Color dark;

  /// Colour behind the cells: deep enough for white digits.
  final Color well;

  /// Legendary frames carry extra jewels in the middle of every side.
  final bool crest;

  const GemFrameStyle(this.light, this.base, this.dark, this.well, {this.crest = false});

  /// Width of the frame, as a fraction of the board side.
  static const inset = 0.065;

  static const _byId = {
    'default': GemFrameStyle(Color(0xFFD9C9FF), Color(0xFF8B5CF6), Color(0xFF4C1D95), Color(0xFF241A57)),
    'electric_blue': GemFrameStyle(Color(0xFFBDEBFF), Color(0xFF1EA7FD), Color(0xFF0B4F9C), Color(0xFF0F2557)),
    'electric_green': GemFrameStyle(Color(0xFFD6FFB8), Color(0xFF4CD137), Color(0xFF1B6B23), Color(0xFF0F3A2C)),
    'infernal_orange': GemFrameStyle(Color(0xFFFFE3A3), Color(0xFFFF9F1C), Color(0xFFB4530A), Color(0xFF45200F)),
    'nebula_red': GemFrameStyle(Color(0xFFFFC2CF), Color(0xFFFF3B6B), Color(0xFF9B0F3D), Color(0xFF47102B)),
    'obsidian_purple': GemFrameStyle(Color(0xFFF2C6FF), Color(0xFFC04CFD), Color(0xFF5B1296), Color(0xFF2A0F4A)),
    'felfire_sovereign': GemFrameStyle(Color(0xFFEFFFC2), Color(0xFF8BE000), Color(0xFF3B6B00), Color(0xFF1C3310), crest: true),
    'frostbite_sovereign': GemFrameStyle(Color(0xFFE0F8FF), Color(0xFF35C8FF), Color(0xFF0A5A94), Color(0xFF0D2C52), crest: true),
    'infernal_sovereign': GemFrameStyle(Color(0xFFFFD2B0), Color(0xFFFF5A36), Color(0xFF9E1B0B), Color(0xFF3F120C), crest: true),
    'void_sovereign': GemFrameStyle(Color(0xFFF0D6FF), Color(0xFFA855F7), Color(0xFF4A148C), Color(0xFF1F0F45), crest: true),
    'volcanic_sovereign': GemFrameStyle(Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08), crest: true),
  };

  /// The style of a frame id, or null when that frame is still an image.
  static GemFrameStyle? of(String frameId) => _byId[frameId];
}

/// Background, bevelled ring, corner gems and a light that travels around.
class GemFrame extends StatefulWidget {
  final GemFrameStyle style;
  const GemFrame({super.key, required this.style});

  @override
  State<GemFrame> createState() => _GemFrameState();
}

class _GemFrameState extends State<GemFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _shine =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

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

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final band = side * GemFrameStyle.inset;
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(rect.deflate(band * 0.12), Radius.circular(band * 1.1));
    final inner = RRect.fromRectAndRadius(rect.deflate(band * 0.92), Radius.circular(band * 0.45));

    // Soft coloured halo around the whole board.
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
    canvas.drawRRect(
      outer.deflate(band * 0.45),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band * 0.4
        ..shader = SweepGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.65),
            Colors.transparent,
            Colors.transparent,
          ],
          stops: const [0.0, 0.06, 0.12, 1.0],
          transform: GradientRotation(shine.value * 2 * math.pi),
        ).createShader(rect),
    );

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

    final c = band * 0.72;
    for (final center in [
      Offset(c, c),
      Offset(size.width - c, c),
      Offset(c, size.height - c),
      Offset(size.width - c, size.height - c),
    ]) {
      _gem(canvas, center, band * 0.62);
    }
    if (style.crest) _crest(canvas, size, band);
  }

  /// A gold-set jewel in the middle of each side, flanked by two small ones.
  /// Everything stays inside the band, so no cell is ever covered.
  void _crest(Canvas canvas, Size size, double band) {
    final c = band * 0.55;
    final sides = [
      (Offset(size.width / 2, c), const Offset(1, 0)),
      (Offset(size.width / 2, size.height - c), const Offset(1, 0)),
      (Offset(c, size.height / 2), const Offset(0, 1)),
      (Offset(size.width - c, size.height / 2), const Offset(0, 1)),
    ];
    for (final (center, along) in sides) {
      final across = Offset(along.dy, along.dx);
      Path diamond(double long, double short) => Path()
        ..addPolygon([
          center - along * long,
          center - across * short,
          center + along * long,
          center + across * short,
        ], true);

      canvas.drawPath(diamond(band * 2.3, band * 0.52), Paint()..color = const Color(0xFFFFD23F));
      canvas.drawPath(diamond(band * 1.9, band * 0.34), Paint()..color = style.dark);
      _gem(canvas, center, band * 0.48);
      _gem(canvas, center - along * (band * 1.35), band * 0.22);
      _gem(canvas, center + along * (band * 1.35), band * 0.22);
    }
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
  bool shouldRepaint(GemFramePainter old) => old.style != style;
}
