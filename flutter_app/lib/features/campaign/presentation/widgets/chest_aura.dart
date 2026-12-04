import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../menu/presentation/widgets/sunburst.dart';
import '../../domain/chest.dart';
import 'chest_show.dart' show starPath;
import 'kawaii_chest.dart';

/// The richer the chest, the more it sparkles.
int _sparklesFor(ChestType type) => switch (type) {
      ChestType.mini => 7,
      ChestType.world => 10,
      ChestType.boss => 13,
      ChestType.completion => 18,
    };

/// Turning rays, a breathing halo and twinkling stars around a chest. It takes
/// the room of its [child]; the shine overflows it.
class ChestAura extends StatefulWidget {
  final ChestType type;
  final double size;
  final Widget child;

  const ChestAura({super.key, required this.type, required this.size, required this.child});

  @override
  State<ChestAura> createState() => _ChestAuraState();
}

class _ChestAuraState extends State<ChestAura> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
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
    final color = chestColorFor(widget.type);
    Widget around(double grow, Widget child) => Positioned(
          left: -widget.size * grow,
          right: -widget.size * grow,
          top: -widget.size * grow,
          bottom: -widget.size * grow,
          child: IgnorePointer(child: child),
        );

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        around(
          0.28,
          ScaleTransition(
            scale: TweenSequence([
              TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.1), weight: 1),
              TweenSequenceItem(tween: Tween(begin: 1.1, end: 0.85), weight: 1),
            ]).animate(_clock),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFF6B0),
                    CandyColors.lighten(color).withValues(alpha: 0.75),
                    color.withValues(alpha: 0),
                  ],
                  stops: const [0.15, 0.55, 1],
                ),
              ),
            ),
          ),
        ),
        around(
          0.1,
          Sunburst(size: widget.size * 0.8, color: const Color(0xCCFFE45C), child: const SizedBox.expand()),
        ),
        widget.child,
        around(
          0.3,
          RepaintBoundary(child: CustomPaint(painter: _SparklePainter(_clock, _sparklesFor(widget.type), color))),
        ),
      ],
    );
  }
}

class _SparklePainter extends CustomPainter {
  final Animation<double> clock;
  final int count;
  final Color color;

  _SparklePainter(this.clock, this.count, this.color) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(count);
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    for (var i = 0; i < count; i++) {
      final angle = i * math.pi * 2 / count + rng.nextDouble() * 0.5;
      final reach = radius * (0.6 + rng.nextDouble() * 0.38);
      // Each star lights up and fades at its own moment.
      final life = (clock.value + rng.nextDouble()) % 1;
      final glow = math.sin(life * math.pi);
      final at = center + Offset(math.cos(angle), math.sin(angle)) * reach + Offset(0, -life * radius * 0.12);
      final r = radius * (0.05 + rng.nextDouble() * 0.06) * glow;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(life * math.pi);
      canvas.drawPath(starPath(r * 1.5), Paint()..color = (i.isEven ? color : CandyColors.gold).withValues(alpha: glow));
      canvas.drawPath(starPath(r * 0.8), Paint()..color = Colors.white.withValues(alpha: glow));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.count != count || old.color != color;
}
