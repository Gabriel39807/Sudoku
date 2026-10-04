import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/wheel_reward.dart';

const _gold = Color(0xFFFFD700);

/// Paints the wheel segments (colors, dividers, tier marks and labels).
///
/// Shared by the roulette modal and the full-screen wheel so both show the
/// same prizes. Segment 0 starts at angle 0 and they run clockwise; [angle]
/// rotates the whole wheel.
class WheelPainter extends CustomPainter {
  final double angle;
  WheelPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final r = size.width / 2 - 2;
    if (r <= 0) return;
    final n = wheelSegments.length;
    final seg = 2 * math.pi / n;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle);

    for (var i = 0; i < n; i++) {
      final s = wheelSegments[i];
      final start = i * seg;
      final fill = Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(s.color, Colors.black, 0.45)!,
            s.color,
            Color.lerp(s.color, Colors.white, 0.22)!,
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(rect);
      canvas.drawArc(rect, start, seg, true, fill);
    }

    // Dividers.
    final divider = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (var i = 0; i < n; i++) {
      final a = i * seg;
      canvas.drawLine(Offset.zero, Offset(math.cos(a) * r, math.sin(a) * r), divider);
    }

    // Tier marks on the rim: jackpot segments get a gold edge, rare ones a white one.
    final inset = Rect.fromCircle(center: Offset.zero, radius: r - 3);
    for (var i = 0; i < n; i++) {
      final tier = wheelSegments[i].reward.rarity;
      if (tier != RewardRarity.jackpot && tier != RewardRarity.rare) continue;
      canvas.drawArc(
        inset,
        i * seg + 0.04,
        seg - 0.08,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = tier == RewardRarity.jackpot ? 4 : 2.5
          ..strokeCap = StrokeCap.round
          ..color = tier == RewardRarity.jackpot ? _gold : Colors.white.withValues(alpha: 0.6),
      );
    }

    // Labels: icon + amount, reading outward along the radius.
    final scale = (r / 150).clamp(0.7, 1.3);
    for (var i = 0; i < n; i++) {
      final s = wheelSegments[i];
      canvas.save();
      canvas.rotate(i * seg + seg / 2);
      _paintLabel(canvas, s.reward, r, scale);
      if (s.reward.rarity == RewardRarity.jackpot) {
        _paintText(canvas, '★', 9 * scale, _gold, Offset(r * 0.86, 0));
      }
      canvas.restore();
    }

    // Rim.
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF2B2B2B),
    );
    canvas.restore();
  }

  void _paintLabel(Canvas canvas, WheelReward reward, double r, double scale) {
    final center = Offset(r * 0.58, 0);
    final iconSize = 14 * scale;
    final textSize = 13 * scale;
    switch (reward.kind) {
      case WheelPrizeKind.tryAgain:
        _paintText(canvas, reward.icon, iconSize + 2, Colors.white, center);
      case WheelPrizeKind.doubleNext:
        final icon = _layout(reward.icon, iconSize, Colors.white);
        final x2 = _layout('x${reward.amount}', textSize + 2, Colors.white, bold: true);
        _drawPair(canvas, icon, x2, center);
      default:
        final icon = _layout(reward.icon, iconSize, Colors.white);
        final prefix = reward.kind == WheelPrizeKind.freeSpin ? '+' : '';
        final amount = _layout('$prefix${reward.amount}', textSize, Colors.white, bold: true);
        _drawPair(canvas, icon, amount, center);
    }
  }

  /// Draws [a] then [b] side by side, centered on [center].
  void _drawPair(Canvas canvas, TextPainter a, TextPainter b, Offset center) {
    const gap = 3.0;
    final total = a.width + gap + b.width;
    final x = center.dx - total / 2;
    a.paint(canvas, Offset(x, center.dy - a.height / 2));
    b.paint(canvas, Offset(x + a.width + gap, center.dy - b.height / 2));
  }

  void _paintText(Canvas canvas, String text, double size, Color color, Offset center, {bool bold = false}) {
    final tp = _layout(text, size, color, bold: bold);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  TextPainter _layout(String text, double size, Color color, {bool bold = false}) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
          shadows: const [Shadow(color: Colors.black87, blurRadius: 3), Shadow(color: Colors.black54, blurRadius: 1)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(WheelPainter o) => o.angle != angle;
}

/// Gold pointer drawn above the wheel, tip pointing down at the winning segment.
class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width / 2 - 12, 0)
      ..lineTo(size.width / 2 + 12, 0)
      ..close();
    canvas.drawShadow(path, Colors.black, 3, true);
    canvas.drawPath(path, Paint()..color = _gold..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.4)..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
