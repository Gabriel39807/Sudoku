import '../../../../../core/audio/audio_events.dart';
import '../../../../../core/audio/sfx.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../shared/widgets/candy.dart';
import '../../../../../l10n/l10n.dart';

/// The result of a level: three big candy stars that slam in one by one, with
/// rays and sparks as good as the result deserves.
class StarsRow extends StatefulWidget {
  final int stars;
  final bool isPlatinum;
  final int starCount;
  const StarsRow({super.key, required this.stars, required this.isPlatinum, this.starCount = 3});

  @override
  State<StarsRow> createState() => _StarsRowState();
}

class _StarsRowState extends State<StarsRow> with TickerProviderStateMixin {
  /// Entrance, once.
  late final AnimationController _drop =
      AnimationController(vsync: this, duration: Duration(milliseconds: 1900));

  /// Rays and twinkles, while the card is up.
  late final AnimationController _idle = AnimationController(vsync: this, duration: Duration(seconds: 6));

  int _rung = 0;

  @override
  void initState() {
    super.initState();
    // A chime for each star, at the moment it lands.
    _drop.addListener(() {
      while (_rung < widget.stars.clamp(0, 3) && _drop.value >= _rung * 0.18 + 0.3) {
        _rung++;
        Sfx.play(AudioEvent.star);
      }
    });
  }

  static List<String> get _words => [ currentL10n.wheelCasi,  currentL10n.gameSuperado,  currentL10n.campaignMuyBien,  currentL10n.campaignIncreible];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _drop.value = 1;
      _idle.stop();
    } else if (!_idle.isAnimating) {
      _drop.forward();
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _drop.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stars = widget.stars.clamp(0, 3);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 300,
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: CustomPaint(painter: _Burst(stars, _drop, _idle))),
                  for (var i = 0; i < 3; i++) _star(i, stars),
                ],
              ),
            ),
          ),
        ),
        Text(
          _words[stars],
          style: TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: stars == 0 ? const Color(0xFFC9C4E8) : CandyColors.gold,
            shadows: candyTextShadow,
          ),
        ).animate().scale(delay: 900.ms, duration: 450.ms, begin: const Offset(0.2, 0.2), curve: Curves.elasticOut),
      ],
    );
  }

  Widget _star(int i, int stars) {
    final lit = i < stars;
    // The middle one is bigger and sits higher, like a podium.
    final size = i == 1 ? 118.0 : 88.0;
    return Positioned(
      left: const [8.0, 91.0, 204.0][i],
      top: i == 1 ? 4.0 : 42.0,
      child: AnimatedBuilder(
        animation: Listenable.merge([_drop, _idle]),
        builder: (context, child) {
          final p = ((_drop.value - i * 0.18) / 0.46).clamp(0.0, 1.0);
          // Falls from big and spinning, overshoots and settles.
          final scale = lit ? 2.6 - 1.6 * Curves.easeOutBack.transform(p) : Curves.easeOut.transform(p);
          final breathe = lit ? math.sin((_idle.value * 3 + i / 3) * math.pi * 2) * 0.03 : 0.0;
          // A missed star shivers.
          final shiver = lit ? 0.0 : math.sin(_idle.value * math.pi * 40 + i) * (stars == 0 ? 0.06 : 0.03);
          return Opacity(
            opacity: (p * 3).clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: (i - 1) * 0.22 + shiver + (lit ? (1 - p) * 2.4 : 0),
              child: Transform.scale(scale: scale + breathe, child: child),
            ),
          );
        },
        child: CandyStar(size: size, lit: lit, platinum: widget.isPlatinum),
      ),
    );
  }
}

/// A fat glossy star, golden when [lit] and a dim, cracked one when not.
class CandyStar extends StatelessWidget {
  final double size;
  final bool lit;
  final bool platinum;
  const CandyStar({super.key, required this.size, required this.lit, this.platinum = false});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _StarPainter(lit, platinum));
}

Path _starPath(Offset c, double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = c + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * 0.52);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

class _StarPainter extends CustomPainter {
  final bool lit;
  final bool platinum;
  _StarPainter(this.lit, this.platinum);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.47;
    final c = size.center(Offset.zero);
    final shape = _starPath(c, r);
    Paint outline(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawPath(shape.shift(Offset(0, r * 0.1)), outline(const Color(0x66000000), r * 0.2));
    canvas.drawPath(shape, outline(lit ? const Color(0xFF9A4B00) : const Color(0xFF2B2358), r * 0.22));
    canvas.drawPath(shape, outline(lit ? Colors.white : const Color(0xFF6B63A6), r * 0.09));
    canvas.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: !lit
              ? const [Color(0xFF55508A), Color(0xFF332C66)]
              : platinum
                  ? const [Color(0xFFFFFFFF), Color(0xFFBFE8FF), Color(0xFF6FA8E8)]
                  : const [Color(0xFFFFF6A0), Color(0xFFFFC21F), Color(0xFFFF8A00)],
        ).createShader(Offset.zero & size),
    );
    if (lit) {
      canvas.drawPath(_starPath(c, r * 0.58), Paint()..color = Colors.white.withValues(alpha: 0.22));
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(-r * 0.18, -r * 0.3), width: r * 0.34, height: r * 0.2),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    } else {
      final crack = Path()
        ..moveTo(c.dx + r * 0.05, c.dy - r * 0.5)
        ..lineTo(c.dx - r * 0.12, c.dy - r * 0.12)
        ..lineTo(c.dx + r * 0.14, c.dy + r * 0.08)
        ..lineTo(c.dx - r * 0.06, c.dy + r * 0.42);
      canvas.drawPath(crack, outline(const Color(0xFF1B1547), r * 0.06));
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.lit != lit || old.platinum != platinum;
}

/// Turning rays, a shock ring as each star lands and sparks around.
class _Burst extends CustomPainter {
  final int stars;
  final Animation<double> drop;
  final Animation<double> idle;
  _Burst(this.stars, this.drop, this.idle) : super(repaint: Listenable.merge([drop, idle]));

  @override
  void paint(Canvas canvas, Size size) {
    if (stars == 0) return;
    final center = Offset(size.width / 2, size.height * 0.45);
    final rays = Paint()..color = CandyColors.gold.withValues(alpha: 0.07 * stars);
    final reach = 90.0 + 25 * stars;
    for (var i = 0; i < 12; i++) {
      final a = (i + idle.value * 2) * math.pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + math.cos(a - 0.12) * reach, center.dy + math.sin(a - 0.12) * reach)
          ..lineTo(center.dx + math.cos(a + 0.12) * reach, center.dy + math.sin(a + 0.12) * reach)
          ..close(),
        rays,
      );
    }
    const landing = [Offset(52, 86), Offset(150, 63), Offset(248, 86)];
    for (var i = 0; i < stars; i++) {
      final p = ((drop.value - i * 0.18 - 0.3) / 0.4).clamp(0.0, 1.0);
      if (p == 0 || p == 1) continue;
      canvas.drawCircle(
        landing[i],
        20 + 70 * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8 * (1 - p)
          ..color = Colors.white.withValues(alpha: 1 - p),
      );
      for (var k = 0; k < 10; k++) {
        final a = k * math.pi / 5 + i;
        canvas.drawCircle(landing[i] + Offset(math.cos(a), math.sin(a)) * (30 + 80 * p), 5 * (1 - p),
            Paint()..color = k.isEven ? CandyColors.gold : CandyColors.pink);
      }
    }
    // Sparks that keep twinkling; more of them the better the result.
    for (var i = 0; i < stars * 5; i++) {
      final at = Offset((i * 73 + 11) % 300.0, (i * 47 + 5) % 140.0);
      final glow = math.max(0.0, math.sin((idle.value * 4 + i * 0.37) * math.pi * 2));
      canvas.drawPath(_starPath(at, 6 * glow * drop.value), Paint()..color = Colors.white.withValues(alpha: 0.9 * glow));
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.stars != stars;
}

class PlatinumBadge extends StatelessWidget {
  const PlatinumBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.4), blurRadius: 16, spreadRadius: 3),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 12, color: Colors.black87),
          const SizedBox(width: 6),
          Text(context.l10n.campaignPlatinado,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              )),
        ],
      ),
    ).animate().fade(delay: 500.ms, duration: 400.ms).scale(delay: 500.ms, begin: const Offset(0.5, 0.5), curve: Curves.easeOutBack);
  }
}
