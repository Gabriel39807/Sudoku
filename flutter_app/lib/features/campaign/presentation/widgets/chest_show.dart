import '../../../../core/audio/audio_events.dart';
import '../../../../core/audio/sfx.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../menu/presentation/widgets/sunburst.dart';
import '../../domain/chest.dart';
import 'chest_art.dart';
import 'chest_aura.dart';
import 'chest_fx.dart';
import 'chest_reward_lines.dart';
import 'wiggle.dart';
import 'kawaii_chest.dart';
import '../../../../l10n/l10n.dart';

/// Hits the chest takes before it bursts.
const _hits = 3;

enum _Phase { charging, opening, prizes, summary }

/// Opening of a chest: it drops in and the player breaks it open with three
/// taps, each one shaking it harder. Then the prizes come out one at a time and
/// end up all together. "Saltar" goes straight to the end. Used by the single
/// chests and by the world celebration.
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

class _ChestShowState extends State<ChestShow> with TickerProviderStateMixin {
  AnimationController _controller(int ms) => AnimationController(vsync: this, duration: Duration(milliseconds: ms));

  late final AnimationController _drop = _controller(600);
  late final AnimationController _hit = _controller(320);
  late final AnimationController _burst = _controller(900);
  late final AnimationController _card = _controller(700);
  late final AnimationController _rain = _controller(1900);

  _Phase _phase = _Phase.charging;
  int _taps = 0;
  int _prize = 0;

  @override
  void initState() {
    super.initState();
    _drop.forward();
  }

  @override
  void dispose() {
    _drop.dispose();
    _hit.dispose();
    _burst.dispose();
    _card.dispose();
    _rain.dispose();
    super.dispose();
  }

  void _tap() {
    switch (_phase) {
      case _Phase.charging:
        HapticFeedback.mediumImpact();
        Sfx.play(AudioEvent.wheelTick);
        setState(() => _taps++);
        _hit.forward(from: 0);
        if (_taps == _hits) _open();
      case _Phase.prizes:
        // A first tap finishes the card, the next one brings the following.
        if (_card.isAnimating) {
          _card.value = 1;
        } else if (_prize + 1 < widget.lines.length) {
          HapticFeedback.selectionClick();
          Sfx.play(AudioEvent.rewardUnlocked);
          setState(() => _prize++);
          _card.forward(from: 0);
        } else {
          setState(() => _phase = _Phase.summary);
        }
      case _Phase.opening:
      case _Phase.summary:
        break;
    }
  }

  void _open() {
    HapticFeedback.heavyImpact();
    Sfx.play(AudioEvent.chestOpen);
    setState(() => _phase = _Phase.opening);
    _rain.forward(from: 0);
    _burst.forward().then((_) {
      if (!mounted || _phase != _Phase.opening) return;
      setState(() => _phase = widget.lines.isEmpty ? _Phase.summary : _Phase.prizes);
      _card.forward(from: 0);
    });
  }

  void _skip() {
    _drop.value = 1;
    _burst.value = 1;
    _rain.value = 1;
    setState(() => _phase = _Phase.summary);
  }

  String get _hint => switch (_phase) {
        _Phase.charging => switch (_hits - _taps) {
            3 => context.l10n.campaignToca3Veces,
            2 => context.l10n.campaignToca2VecesMas,
            _ => context.l10n.campaignUnaMas,
          },
        _Phase.prizes => context.l10n.campaignTocaParaSeguir,
        _ => ' ',
      };

  @override
  Widget build(BuildContext context) {
    final color = chestColorFor(widget.type);
    final screen = MediaQuery.sizeOf(context);
    final chestSize = math.min(math.min(screen.shortestSide * 0.52, screen.height * 0.32), 260.0);
    final opened = _phase != _Phase.charging;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _burst,
        builder: (context, child) {
          final quake = _phase == _Phase.opening ? (1 - _burst.value) * 9 : 0.0;
          return Transform.translate(
            offset: Offset(math.sin(_burst.value * 90) * quake, math.cos(_burst.value * 70) * quake),
            child: child,
          );
        },
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: chestSize * 1.2,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: Listenable.merge([_drop, _hit, _burst, _rain]),
              builder: (context, _) => _stage(chestSize, color, opened),
            ),
          ),
          const SizedBox(height: 4),
          Text(_hint,
              style: TextStyle(
                  fontFamily: CandyFonts.display, fontSize: 18, color: Colors.white, shadows: candyTextShadow)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 130),
            child: Center(
              heightFactor: 1,
              child: switch (_phase) {
                _Phase.charging => _charge(color),
                _Phase.opening => const SizedBox.shrink(),
                _Phase.prizes => _shining(widget.lines[_prize]),
                _Phase.summary => _summary(),
              },
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 66,
            child: _phase == _Phase.summary
                ? CandyButton(label: widget.buttonLabel, height: 58, expand: true, onPressed: widget.onDone)
                : Center(
                    child: TextButton(
                      onPressed: _skip,
                      child: Text(context.l10n.campaignSaltar,
                          style: TextStyle(fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white70)),
                    ),
                  ),
          ),
        ],
        ),
      ),
    );
  }

  /// The chest itself, with its shakes, jump and flash.
  Widget _stage(double chestSize, Color color, bool opened) {
    final drop = Curves.bounceOut.transform(_drop.value);
    // Every hit shakes harder and squashes the chest.
    final hit = opened ? 0.0 : math.sin(_hit.value * math.pi);
    final shake = opened ? 0.0 : math.sin(_hit.value * math.pi * 7) * hit * 0.09 * _taps;
    final grow = 1 + 0.07 * (opened ? 0 : _taps);
    final jump = _phase == _Phase.opening ? math.sin(_burst.value * math.pi) : 0.0;
    final open = opened ? Curves.easeOutBack.transform((_burst.value * 2.2).clamp(0.0, 1.0)).clamp(0.0, 1.0) : 0.0;
    final flash = _burst.value > 0 && _burst.value < 0.5 ? 1 - _burst.value * 2 : 0.0;

    Widget chest = ChestArt(
      type: widget.type,
      size: chestSize,
      open: open,
      mood: opened ? ChestMood.happy : (_taps > 0 ? ChestMood.squeeze : ChestMood.awake),
    );
    if (!opened && _taps == 0) chest = Wiggle(child: chest);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        if (!opened)
          Positioned.fill(child: IgnorePointer(child: ChargeFx(key: const Key('fx-charge'), hits: _taps, color: color))),
        if (!opened && _hit.value > 0 && _hit.value < 1)
          Positioned.fill(
            child: IgnorePointer(
              child: ShockwaveFx(key: const Key('fx-shockwave'), progress: _hit.value, color: color),
            ),
          ),
        if (opened) Positioned.fill(child: IgnorePointer(child: ShockwaveFx(progress: _burst.value, color: color))),
        Positioned.fill(child: IgnorePointer(child: CandyBurst(progress: _burst.value, color: color))),
        Transform.translate(
          offset: Offset(0, (drop - 1) * 260 - jump * 34),
          child: Transform.rotate(
            angle: shake,
            child: Transform.scale(
              scaleX: grow * (1 + hit * 0.08),
              scaleY: grow * (1 - hit * 0.08),
              alignment: Alignment.bottomCenter,
              child: ChestAura(type: widget.type, size: chestSize, child: chest),
            ),
          ),
        ),
        if (opened && !_rain.isCompleted)
          Positioned.fill(child: IgnorePointer(child: CoinFountain(key: const Key('fx-coins'), progress: _rain))),
        if (flash > 0)
          Positioned(
            left: -400,
            right: -400,
            top: -400,
            bottom: -400,
            child: IgnorePointer(child: ColoredBox(color: Colors.white.withValues(alpha: flash))),
          ),
      ],
    );
  }

  /// Three gems that light up as the chest takes hits.
  Widget _charge(Color color) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _hits; i++)
            AnimatedScale(
              scale: i < _taps ? 1.25 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.elasticOut,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.star_rounded, size: 42, color: i < _taps ? CandyColors.gold : Colors.white30),
              ),
            ),
        ],
      );

  /// Rays of the prize's own colour turning behind its card.
  Widget _shining(ChestLine line) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            key: const Key('fx-rays'),
            left: -90,
            right: -90,
            top: -110,
            bottom: -110,
            child: IgnorePointer(
              child: Sunburst(size: 220, color: line.color.withValues(alpha: 0.55), child: const SizedBox.expand()),
            ),
          ),
          _bigCard(line),
        ],
      );

  /// One prize flying out of the chest, its amount counting up.
  Widget _bigCard(ChestLine line) => AnimatedBuilder(
        animation: _card,
        builder: (context, _) {
          final t = _card.value;
          final move = Curves.easeOutCubic.transform((t * 1.8).clamp(0.0, 1.0));
          final amount = RegExp(r'^\+(\d+)').firstMatch(line.text);
          final text = amount == null || t >= 1
              ? line.text
              : line.text.replaceFirst(amount.group(1)!, '${(int.parse(amount.group(1)!) * t).round()}');
          return Transform.translate(
            offset: Offset(0, -(1 - move) * 160),
            child: Transform.scale(
              scale: Curves.elasticOut.transform(t),
              child: Container(
                key: const Key('reward-card'),
                width: 260,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color.lerp(Colors.white, line.color, 0.35)!],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: line.color, width: 5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(line.icon, size: 54, color: line.color),
                    Text(text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 23,
                            color: Color.lerp(line.color, const Color(0xFF2A1250), 0.55))),
                    if (widget.lines.length > 1)
                      Text('${_prize + 1}/${widget.lines.length}',
                          style: TextStyle(fontFamily: CandyFonts.body, color: const Color(0x992A1250))),
                  ],
                ),
              ),
            ),
          );
        },
      );

  /// Everything won, side by side.
  Widget _summary() => Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final line in widget.lines)
            Container(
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
        ],
      );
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
