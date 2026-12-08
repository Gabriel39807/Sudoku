import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../wheel/application/wheel_provider.dart';
import '../../../../l10n/l10n.dart';

/// Round roulette button of the menu. While the free daily spin is waiting it
/// jumps and wears a "¡GRATIS!" tag.
class WheelMenuButton extends ConsumerStatefulWidget {
  final double size;
  final VoidCallback onTap;

  const WheelMenuButton({super.key, required this.size, required this.onTap});

  @override
  ConsumerState<WheelMenuButton> createState() => _WheelMenuButtonState();
}

class _WheelMenuButtonState extends ConsumerState<WheelMenuButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void dispose() {
    _jump.dispose();
    super.dispose();
  }

  void _sync(bool free) {
    final move = free && !MediaQuery.of(context).disableAnimations;
    if (move && !_jump.isAnimating) _jump.repeat();
    if (!move && _jump.isAnimating) {
      _jump
        ..stop()
        ..value = 0;
    }
  }

  /// Two hops, then a short rest.
  double get _lift =>
      _jump.value < 0.6 ? -math.sin(_jump.value / 0.3 * math.pi).abs() * 12 : 0;

  @override
  Widget build(BuildContext context) {
    final free = ref.watch(wheelProvider.select((s) => s.hasFreeSpin && s.isOnline));
    _sync(free);
    final size = widget.size;

    final disc = Container(
      key: const ValueKey('wheel-disc'),
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: free
              ? const [CandyColors.gold, CandyColors.orange]
              : const [Color(0xFFBFA0FF), CandyColors.purple],
        ),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          const BoxShadow(color: Color(0x80200A52), offset: Offset(0, 5)),
          if (free)
            const BoxShadow(color: Color(0xCCFFD23F), blurRadius: 18, spreadRadius: 3),
        ],
      ),
      child: const CustomPaint(painter: _MiniWheelPainter()),
    );

    return Tooltip(
      message: free ? context.l10n.menuRuletaTienesUnGiro : context.l10n.menuRuleta,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: size + 12,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _jump,
                    builder: (context, child) =>
                        Transform.translate(offset: Offset(0, _lift), child: child),
                    child: disc,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: free
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: CandyColors.red,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(context.l10n.menuGratis, style: _label),
                    )
                  : Text(context.l10n.menuRuleta, style: _label),
            ),
          ],
        ),
      ),
    );
  }

  static const _label = TextStyle(
    fontFamily: CandyFonts.display,
    fontSize: 13,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    shadows: candyTextShadow,
  );
}

class _MiniWheelPainter extends CustomPainter {
  const _MiniWheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [CandyColors.pink, CandyColors.blue, CandyColors.green, CandyColors.red];
    final rect = Offset.zero & size;
    const slices = 8;
    for (var i = 0; i < slices; i++) {
      canvas.drawArc(rect, i * 2 * math.pi / slices, 2 * math.pi / slices, true,
          Paint()..color = colors[i % colors.length]);
    }
    final center = rect.center;
    canvas.drawCircle(center, size.width / 2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white);
    canvas.drawCircle(center, size.width * 0.16, Paint()..color = Colors.white);
    canvas.drawCircle(center, size.width * 0.09, Paint()..color = CandyColors.gold);
  }

  @override
  bool shouldRepaint(_MiniWheelPainter old) => false;
}
