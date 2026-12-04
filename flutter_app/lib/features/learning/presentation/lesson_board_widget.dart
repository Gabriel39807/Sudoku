import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../domain/lesson.dart';

/// Sudoku board for lessons — supports both display and interactive modes.
class LessonBoardWidget extends StatefulWidget {
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellHighlight> highlights;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;
  final double size;

  // Interactive mode
  final bool interactive;
  final Set<int> selectedCells;
  final List<int> allowedTargets;
  final ValueChanged<int>? onCellTap;

  const LessonBoardWidget({
    super.key,
    required this.boardValues,
    this.candidates = const {},
    this.highlights = const [],
    this.eliminations = const [],
    this.arrows = const [],
    this.size = 320,
    this.interactive = false,
    this.selectedCells = const {},
    this.allowedTargets = const [],
    this.onCellTap,
  });

  /// Side of the board on a [screen]: it must fit both ways.
  static double sizeFor(Size screen) =>
      math.min(math.min(screen.width - 64, screen.height * 0.52), 560);

  @override
  State<LessonBoardWidget> createState() => _LessonBoardWidgetState();
}

class _LessonBoardWidgetState extends State<LessonBoardWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.interactive ? _onTapDown : null,
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _LessonBoardPainter(
          boardValues: widget.boardValues,
          candidates: widget.candidates,
          highlights: widget.highlights,
          eliminations: widget.eliminations,
          arrows: widget.arrows,
          selectedCells: widget.selectedCells,
          interactive: widget.interactive,
        ),
      ),
    );
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onCellTap == null) return;
    final cellW = widget.size / 9;
    final cellH = widget.size / 9;
    final col = (details.localPosition.dx / cellW).floor();
    final row = (details.localPosition.dy / cellH).floor();
    if (col < 0 || col > 8 || row < 0 || row > 8) return;
    final idx = row * 9 + col;

    // Check if cell is allowed
    if (widget.allowedTargets.isNotEmpty && !widget.allowedTargets.contains(idx)) {
      return;
    }
    widget.onCellTap!(idx);
  }
}

class _LessonBoardPainter extends CustomPainter {
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellHighlight> highlights;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;
  final Set<int> selectedCells;
  final bool interactive;

  _LessonBoardPainter({
    required this.boardValues,
    required this.candidates,
    required this.highlights,
    required this.eliminations,
    required this.arrows,
    this.selectedCells = const {},
    this.interactive = false,
  });

  static const _colors = {
    'primary': Color(0xFF42A5F5),
    'secondary': Color(0xFFAB47BC),
    'success': Color(0xFF66BB6A),
    'warning': Color(0xFFFFCA28),
    'error': Color(0xFFEF5350),
    'info': Color(0xFF26C6DA),
  };

  Color _highlightColor(String name, [double alpha = 0.3]) {
    final base = _colors[name] ?? Colors.white;
    return base.withValues(alpha: alpha);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / 9;
    final cellH = size.height / 9;

    _drawGrid(canvas, size, cellW, cellH);
    _drawHighlights(canvas, cellW, cellH);
    _drawSelectedCells(canvas, cellW, cellH);
    _drawBoardNumbers(canvas, cellW, cellH);
    _drawCandidates(canvas, cellW, cellH);
    _drawEliminations(canvas, cellW, cellH);
    _drawArrows(canvas, cellW, cellH);
    _drawGridLines(canvas, size, cellW, cellH);
  }

  void _drawGrid(Canvas canvas, Size size, double cellW, double cellH) {
    final bgPaint = Paint()..color = const Color(0xFF2E2463);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);
  }

  void _drawHighlights(Canvas canvas, double cellW, double cellH) {
    for (final h in highlights) {
      if (selectedCells.contains(h.cellIndex)) continue;
      final row = h.cellIndex ~/ 9;
      final col = h.cellIndex % 9;
      final paint = Paint()..color = _highlightColor(h.color, 0.35);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(col * cellW + 1, row * cellH + 1, cellW - 2, cellH - 2),
        const Radius.circular(4),
      );
      canvas.drawRRect(rrect, paint);
      if (h.color == 'warning' || h.color == 'primary') {
        final borderPaint = Paint()
          ..color = _highlightColor(h.color, 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawRRect(rrect, borderPaint);
      }
    }
  }

  void _drawSelectedCells(Canvas canvas, double cellW, double cellH) {
    for (final idx in selectedCells) {
      final row = idx ~/ 9;
      final col = idx % 9;
      final paint = Paint()..color = Colors.greenAccent.withValues(alpha: 0.4);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(col * cellW + 1, row * cellH + 1, cellW - 2, cellH - 2),
        const Radius.circular(4),
      );
      canvas.drawRRect(rrect, paint);
      final borderPaint = Paint()
        ..color = Colors.greenAccent.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawRRect(rrect, borderPaint);
    }
  }

  void _drawBoardNumbers(Canvas canvas, double cellW, double cellH) {
    for (int i = 0; i < 81; i++) {
      final val = boardValues.length > i ? boardValues[i] : 0;
      if (val == 0) continue;
      final row = i ~/ 9;
      final col = i % 9;
      final text = TextPainter(
        text: TextSpan(
          text: '$val',
          style: TextStyle(
            color: Colors.white,
            fontSize: cellW * 0.55,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: cellW);
      text.paint(
        canvas,
        Offset(col * cellW + (cellW - text.width) / 2,
            row * cellH + (cellH - text.height) / 2),
      );
    }
  }

  void _drawCandidates(Canvas canvas, double cellW, double cellH) {
    for (final entry in candidates.entries) {
      final idx = entry.key;
      final vals = entry.value;
      final row = idx ~/ 9;
      final col = idx % 9;
      if (idx < boardValues.length && boardValues[idx] != 0) continue;

      for (final v in vals) {
        final pos = _candidatePosition(v);
        final eliminated = eliminations.any(
          (e) => e.cellIndex == idx && e.candidate == v,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '$v',
            style: TextStyle(
              color: eliminated
                  ? Colors.red.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.9),
              fontSize: cellW * 0.24,
              fontWeight: FontWeight.w600,
              decoration: eliminated ? TextDecoration.lineThrough : null,
              decorationColor: Colors.red.withValues(alpha: 0.6),
              decorationThickness: 1.5,
            ),
          ),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        )..layout(maxWidth: cellW / 3);

        final x = col * cellW + pos.dx * cellW;
        final y = row * cellH + pos.dy * cellH;
        tp.paint(canvas, Offset(x, y));
      }
    }
  }

  Offset _candidatePosition(int value) {
    final idx = value - 1;
    return Offset((idx % 3) * 0.28 + 0.06, (idx ~/ 3) * 0.28 + 0.06);
  }

  void _drawEliminations(Canvas canvas, double cellW, double cellH) {
    for (final e in eliminations) {
      final row = e.cellIndex ~/ 9;
      final col = e.cellIndex % 9;
      final pos = _candidatePosition(e.candidate);
      final x = col * cellW + pos.dx * cellW + cellW * 0.09;
      final y = row * cellH + pos.dy * cellH + cellH * 0.09;
      final s = cellW * 0.16;
      final paint = Paint()
        ..color = Colors.red.withValues(alpha: 0.5)
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(x, y), Offset(x + s, y + s), paint);
      canvas.drawLine(Offset(x + s, y), Offset(x, y + s), paint);
    }
  }

  void _drawArrows(Canvas canvas, double cellW, double cellH) {
    for (final arrow in arrows) {
      final fromRow = arrow.fromIndex ~/ 9;
      final fromCol = arrow.fromIndex % 9;
      final toIdx = arrow.toIndex ?? arrow.fromIndex;
      final toRow = toIdx ~/ 9;
      final toCol = toIdx % 9;
      final fromX = fromCol * cellW + cellW / 2;
      final fromY = fromRow * cellH + cellH / 2;
      final toX = toCol * cellW + cellW / 2;
      final toY = toRow * cellH + cellH / 2;
      final paint = Paint()
        ..color = const Color(0xFFFFCA28).withValues(alpha: 0.6)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(fromX, fromY), Offset(toX, toY), paint);
      final angle = math.atan2(toY - fromY, toX - fromX);
      final arrowSize = cellW * 0.15;
      final arrowPaint = Paint()
        ..color = const Color(0xFFFFCA28).withValues(alpha: 0.6)
        ..style = PaintingStyle.fill;
      final path = Path()
        ..moveTo(toX, toY)
        ..lineTo(toX - arrowSize * math.cos(angle - 0.4),
            toY - arrowSize * math.sin(angle - 0.4))
        ..lineTo(toX - arrowSize * math.cos(angle + 0.4),
            toY - arrowSize * math.sin(angle + 0.4))
        ..close();
      canvas.drawPath(path, arrowPaint);
    }
  }

  void _drawGridLines(Canvas canvas, Size size, double cellW, double cellH) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 0.5;
    final boldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    for (int i = 0; i <= 9; i++) {
      final isBold = i % 3 == 0;
      final p = isBold ? boldPaint : linePaint;
      canvas.drawLine(Offset(i * cellW, 0), Offset(i * cellW, size.height), p);
      canvas.drawLine(Offset(0, i * cellH), Offset(size.width, i * cellH), p);
    }
  }

  @override
  bool shouldRepaint(_LessonBoardPainter oldDelegate) => true;
}
