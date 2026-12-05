import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../campaign/presentation/widgets/chest_show.dart' show starPath;

/// Fireworks over finished cells: a wave of light runs through them and each
/// one throws sparks. [cells] are their rectangles inside the board.
class CompletionBurst extends StatefulWidget {
  final List<Rect> cells;
  final Color color;

  /// A full row, column or block; a single correct number is much smaller.
  final bool big;
  final VoidCallback onDone;

  const CompletionBurst({
    super.key,
    required this.cells,
    required this.color,
    required this.onDone,
    this.big = true,
  });

  @override
  State<CompletionBurst> createState() => _CompletionBurstState();
}

class _CompletionBurstState extends State<CompletionBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
      vsync: this, duration: Duration(milliseconds: widget.big ? 1300 : 550));

  @override
  void initState() {
    super.initState();
    _fx.forward().then((_) {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: _FxPainter(_fx, widget.cells, widget.color, widget.big), size: Size.infinite),
        ),
      );
}

class _FxPainter extends CustomPainter {
  final Animation<double> fx;
  final List<Rect> cells;
  final Color color;
  final bool big;

  _FxPainter(this.fx, this.cells, this.color, this.big) : super(repaint: fx);

  static const _sparks = [CandyColors.gold, CandyColors.pink, CandyColors.blue, CandyColors.green, Colors.white];

  @override
  void paint(Canvas canvas, Size size) {
    final t = fx.value;
    if (t >= 1) return;
    final rng = math.Random(cells.length);
    for (var i = 0; i < cells.length; i++) {
      // Each cell lights a little after the previous one.
      final delay = big ? i / cells.length * 0.3 : 0.0;
      final local = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final cell = cells[i];
      final side = cell.width;

      final flash = math.sin((local * 2).clamp(0.0, 1.0) * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(cell.deflate(1), Radius.circular(side * 0.2)),
        Paint()..color = Color.lerp(color, Colors.white, flash * 0.6)!.withValues(alpha: 0.75 * flash),
      );

      // A ring that opens.
      canvas.drawCircle(
        cell.center,
        side * (0.3 + local * (big ? 0.7 : 0.45)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * 0.12 * (1 - local)
          ..color = CandyColors.gold.withValues(alpha: 1 - local),
      );

      final eased = Curves.easeOutCubic.transform(local);
      final count = big ? 7 : 6;
      for (var s = 0; s < count; s++) {
        final angle = s * math.pi * 2 / count + rng.nextDouble();
        final reach = side * (big ? 0.7 + rng.nextDouble() * 1.3 : 0.5 + rng.nextDouble() * 0.3);
        final at = cell.center +
            Offset(math.cos(angle), math.sin(angle)) * reach * eased +
            Offset(0, local * local * side * (big ? 0.9 : 0.2));
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(angle + local * 5);
        canvas.drawPath(
          starPath(side * (big ? 0.2 : 0.13) * (1 - local * 0.5)),
          Paint()..color = _sparks[(i + s) % _sparks.length].withValues(alpha: 1 - local * local),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_FxPainter old) => old.cells != cells || old.color != color;
}
