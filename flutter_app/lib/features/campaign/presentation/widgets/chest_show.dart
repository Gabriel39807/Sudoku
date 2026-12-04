import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/chest.dart';
import 'chest_art.dart';
import 'chest_aura.dart';
import 'chest_reward_lines.dart';
import 'kawaii_chest.dart';

/// Opening of a chest: it drops in, shakes harder and harder, bursts open and
/// the rewards fly out of it one by one. Tapping skips to the end. Used by the
/// single chests and by the world celebration.
class ChestShow extends StatefulWidget {
  final ChestType type;
  final List<ChestLine> lines;
  final String buttonLabel;
  final VoidCallback onDone;

  const ChestShow({
    super.key,
    required this.type,
    required this.lines,
    required this.buttonLabel,
    required this.onDone,
  });

  @override
  State<ChestShow> createState() => _ChestShowState();
}

/// Milliseconds of each part of the show.
const _openAt = 1300, _openFor = 350, _rewardEvery = 260, _rewardFor = 520;

class _ChestShowState extends State<ChestShow> with SingleTickerProviderStateMixin {
  late final int _total = _openAt + _openFor + widget.lines.length * _rewardEvery + _rewardFor;
  late final AnimationController _show =
      AnimationController(vsync: this, duration: Duration(milliseconds: _total));
  int _felt = 0;

  @override
  void initState() {
    super.initState();
    _show.addListener(_haptics);
    _show.forward();
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  /// A thump when the chest bursts and a tick per reward.
  void _haptics() {
    final ms = _show.value * _total;
    final beats = ms < _openAt ? 0 : 1 + ((ms - _openAt - _openFor) / _rewardEvery).floor().clamp(0, widget.lines.length);
    if (beats <= _felt) return;
    _felt == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
    _felt = beats;
  }

  double _part(double ms, num from, num length) => ((ms - from) / length).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final color = chestColorFor(widget.type);
    final screen = MediaQuery.sizeOf(context);
    final chestSize = math.min(screen.shortestSide * 0.45, 230.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _show.value = 1,
      child: AnimatedBuilder(
        animation: _show,
        builder: (context, _) {
          final ms = _show.value * _total;
          final drop = Curves.bounceOut.transform(_part(ms, 0, 600));
          final shaking = _part(ms, 600, _openAt - 600);
          final burst = _part(ms, _openAt, 900);
          final open = Curves.easeOutBack.transform(_part(ms, _openAt, _openFor));
          final opened = ms >= _openAt;
          final shake = opened ? 0.0 : math.sin(ms / 28) * 0.16 * shaking;
          // Squash and stretch on the burst.
          final stretch = opened ? math.sin(_part(ms, _openAt, 450) * math.pi) * 0.18 : 0.0;

          final chest = Transform.translate(
            offset: Offset(0, (drop - 1) * 220),
            child: Transform.rotate(
              angle: shake,
              child: Transform.scale(
                scaleX: 1 - stretch * 0.6,
                scaleY: 1 + stretch,
                alignment: Alignment.bottomCenter,
                child: ChestArt(
                  type: widget.type,
                  size: chestSize,
                  open: opened ? open.clamp(0.0, 1.0) : 0,
                  mood: opened
                      ? ChestMood.happy
                      : (shaking > 0 ? ChestMood.squeeze : ChestMood.awake),
                ),
              ),
            ),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: chestSize * 1.15,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned.fill(child: IgnorePointer(child: CandyBurst(progress: burst, color: color))),
                    ChestAura(type: widget.type, size: chestSize, child: chest),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                opened ? ' ' : '¡Tocá el cofre!',
                style: TextStyle(fontFamily: CandyFonts.display, fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < widget.lines.length; i++)
                    _flying(widget.lines[i], i, _part(ms, _openAt + _openFor + i * _rewardEvery, _rewardFor), chestSize),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 66,
                child: _show.value < 1
                    ? null
                    : CandyButton(label: widget.buttonLabel, height: 58, expand: true, onPressed: widget.onDone),
              ),
            ],
          );
        },
      ),
    );
  }

  /// A reward card leaving the chest: it falls into place growing and spinning.
  Widget _flying(ChestLine line, int index, double t, double chestSize) {
    final move = Curves.easeOutCubic.transform(t);
    final grow = t == 0 ? 0.0 : Curves.elasticOut.transform(t);
    final side = index.isEven ? -1.0 : 1.0;
    return Opacity(
      opacity: (t * 4).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(side * 60 * math.sin(move * math.pi), -(1 - move) * chestSize * 0.8),
        child: Transform.rotate(
          angle: side * (1 - move) * 1.2,
          child: Transform.scale(
            scale: grow,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: line.color, width: 3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(line.icon, size: 22, color: line.color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(line.text,
                        style: TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 15,
                            color: Color.lerp(line.color, const Color(0xFF2A1250), 0.55))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stars, candies and hearts exploding from the middle. [progress] is 0..1.
class CandyBurst extends StatelessWidget {
  final double progress;
  final Color color;

  const CandyBurst({super.key, required this.progress, required this.color});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(painter: _BurstPainter(progress, color), size: Size.infinite),
      );
}

class _BurstPainter extends CustomPainter {
  final double t;
  final Color color;

  const _BurstPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = Offset(size.width / 2, size.height * 0.55);
    final rng = math.Random(7);
    final colors = [color, CandyColors.gold, CandyColors.pink, CandyColors.blue, CandyColors.green, Colors.white];
    final eased = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 46; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final reach = 80 + rng.nextDouble() * size.height * 0.9;
      final fall = t * t * 120;
      final at = center + Offset(math.cos(angle), math.sin(angle)) * reach * eased + Offset(0, fall);
      final r = 4 + rng.nextDouble() * 8;
      final paint = Paint()..color = colors[i % colors.length].withValues(alpha: 1 - t * t);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(angle + t * 6);
      switch (i % 3) {
        case 0:
          canvas.drawPath(starPath(r * 1.4), paint);
        case 1:
          canvas.drawCircle(Offset.zero, r * 0.7, paint);
        default:
          canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r), Radius.circular(r)),
              paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.color != color;
}

/// A five-point star of radius [r] centred on the origin.
Path starPath(double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final radius = i.isEven ? r : r * 0.45;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = Offset(math.cos(a) * radius, math.sin(a) * radius);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}
