import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/chest.dart';

Color chestColorFor(ChestType type) => switch (type) {
      ChestType.mini => CandyColors.blue,
      ChestType.world => CandyColors.orange,
      ChestType.boss => CandyColors.purple,
      ChestType.completion => CandyColors.pink,
    };

/// How the chest moves: breathing while waiting, shaking while it is being
/// forced, bouncing once open.
enum ChestMood { awake, squeeze, happy }

/// A treasure chest rendered in 3D (see `tool/chests/`). It breathes, shakes
/// and sparkles on its own. [open] goes from 0 (closed) to 1.
class KawaiiChest extends StatefulWidget {
  final Color color;
  final double size;
  final double open;
  final ChestMood mood;

  const KawaiiChest({
    super.key,
    required this.color,
    this.size = 180,
    this.open = 0,
    this.mood = ChestMood.awake,
  });

  /// How far the lid is up in each rendered frame.
  static const _steps = [0.0, 0.15, 0.35, 0.6, 0.8, 1.0];

  String get _look => switch (color) {
        CandyColors.orange => ChestType.world.name,
        CandyColors.purple => ChestType.boss.name,
        CandyColors.pink => ChestType.completion.name,
        CandyColors.gold => 'gold',
        _ => ChestType.mini.name,
      };

  String _frame(int step) => 'assets/chests/${_look}_$step.webp';

  int get _step {
    var best = 0;
    for (var i = 1; i < _steps.length; i++) {
      if ((_steps[i] - open).abs() < (_steps[best] - open).abs()) best = i;
    }
    return best;
  }

  @override
  State<KawaiiChest> createState() => _KawaiiChestState();
}

class _KawaiiChestState extends State<KawaiiChest> with SingleTickerProviderStateMixin {
  late final AnimationController _life = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  String? _loaded;

  /// Every step is decoded ahead, so the lid never blinks while it rises.
  void _preload() {
    if (_loaded == widget._look) return;
    _loaded = widget._look;
    for (var i = 0; i < KawaiiChest._steps.length; i++) {
      precacheImage(AssetImage(widget._frame(i)), context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _preload();
    if (MediaQuery.of(context).disableAnimations) {
      _life.stop();
      _life.value = 0.1;
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void didUpdateWidget(KawaiiChest old) {
    super.didUpdateWidget(old);
    _preload();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// Squash and stretch from the floor; a rattle while it is being forced.
  Matrix4 _pose(double t) {
    final side = widget.size;
    final breath = math.sin(t * math.pi * 4);
    var dx = 0.0, dy = 0.0, turn = 0.0;
    switch (widget.mood) {
      case ChestMood.awake:
        break;
      case ChestMood.squeeze:
        turn = math.sin(t * math.pi * 40) * 0.045;
        dx = math.sin(t * math.pi * 56) * side * 0.012;
      case ChestMood.happy:
        dy = -math.sin(t * math.pi * 6).abs() * side * 0.035;
    }
    return Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..rotateZ(turn)
      ..scaleByDouble(1 - breath * 0.012, 1 + breath * 0.018, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final picture = Image.asset(
      widget._frame(widget._step),
      width: widget.size,
      height: widget.size,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _AuraPainter(widget.color, widget.open >= 0.5, _life),
          foregroundPainter: _SparklePainter(widget.open >= 0.5, _life),
          child: AnimatedBuilder(
            animation: _life,
            child: picture,
            builder: (context, child) => Transform(
              alignment: const Alignment(0, 0.85),
              transform: _pose(_life.value),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft glow and slow rays behind the chest.
class _AuraPainter extends CustomPainter {
  final Color color;
  final bool open;
  final Animation<double> life;

  _AuraPainter(this.color, this.open, this.life) : super(repaint: life);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    const centre = Offset(100, 108);
    final strength = open ? 1.0 : 0.55;
    final rays = Paint()..color = const Color(0xFFFFF3A8).withValues(alpha: 0.13 * strength);
    for (var i = 0; i < 10; i++) {
      final a = (i + life.value * 2) * math.pi * 2 / 10;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(centre.dx + math.cos(a - 0.13) * 104, centre.dy + math.sin(a - 0.13) * 104)
          ..lineTo(centre.dx + math.cos(a + 0.13) * 104, centre.dy + math.sin(a + 0.13) * 104)
          ..close(),
        rays,
      );
    }
    canvas.drawCircle(
      centre,
      100,
      Paint()
        ..shader = RadialGradient(colors: [
          CandyColors.lighten(color, 0.3).withValues(alpha: 0.55 * strength),
          color.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: centre, radius: 100)),
    );
    // The shadow on the floor.
    final floor = Rect.fromCenter(center: const Offset(100, 176), width: 156, height: 24);
    canvas.drawOval(
      floor,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0x80100428), Color(0x00100428)]).createShader(floor),
    );
  }

  @override
  bool shouldRepaint(_AuraPainter old) => old.color != color || old.open != open;
}

/// Glints that come and go around the gold.
class _SparklePainter extends CustomPainter {
  final bool open;
  final Animation<double> life;

  _SparklePainter(this.open, this.life) : super(repaint: life);

  static const _spots = [(34.0, 56.0), (168.0, 44.0), (178.0, 128.0), (24.0, 136.0), (100.0, 24.0), (140.0, 92.0)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    for (var i = 0; i < _spots.length; i++) {
      final glow = math.max(0.0, math.sin((life.value * 3 + i / _spots.length) * math.pi * 2));
      if (glow == 0) continue;
      final at = Offset(_spots[i].$1, _spots[i].$2);
      final r = (open ? 11.0 : 8.0) * glow;
      final path = Path();
      for (var k = 0; k < 8; k++) {
        final p = at + Offset(math.cos(k * math.pi / 4), math.sin(k * math.pi / 4)) * (k.isEven ? r : r * 0.25);
        k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), Paint()..color = Colors.white.withValues(alpha: glow));
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.open != open;
}
