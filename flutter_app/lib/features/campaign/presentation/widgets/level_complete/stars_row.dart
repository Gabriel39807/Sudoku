import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../menu/presentation/widgets/sunburst.dart';

class StarsRow extends StatefulWidget {
  final int stars;
  final bool isPlatinum;
  final int starCount;
  const StarsRow({super.key, required this.stars, required this.isPlatinum, this.starCount = 3});

  @override
  State<StarsRow> createState() => _StarsRowState();
}

class _StarsRowState extends State<StarsRow> with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final filled = i < widget.stars;
        final isMissing = !filled && widget.starCount == 2 && i == 2;
        final color = filled
            ? (widget.isPlatinum ? const Color(0xFFFFD700) : Colors.amber)
            : (widget.starCount == 1 && i < 2
                ? Colors.white.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.12));

        Widget star;
        if (filled && widget.stars == 3) {
          // 3★: full entrance + shimmer
          star = Icon(Icons.star, size: 66, color: color);
          star = star.animate().scale(delay: (i * 150).ms, duration: 400.ms, curve: Curves.easeOutBack)
              .then().shimmer(delay: 600.ms, duration: 2500.ms, color: Colors.white.withValues(alpha: 0.3));
        } else if (filled) {
          // 1★ or 2★: entrance
          star = Icon(Icons.star, size: 66, color: color);
          star = star.animate().scale(delay: (i * 150).ms, duration: 400.ms, curve: Curves.easeOutBack);
        } else if (isMissing && widget.stars == 2) {
          // The missing 3rd star for 2★: soft pulse
          star = AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, _) => Opacity(
              opacity: 0.5 + _pulseCtrl.value * 0.3,
              child: Icon(Icons.star_border, size: 66, color: Colors.white.withValues(alpha: 0.6)),
            ),
          );
        } else if (widget.stars == 1 && i < 2) {
          // Empty stars for 1★: dim glow
          star = AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, _) => Opacity(
              opacity: 0.3 + _pulseCtrl.value * 0.15,
              child: Icon(Icons.star_border, size: 66, color: Colors.white.withValues(alpha: 0.5)),
            ),
          );
        } else {
          star = Icon(Icons.star_border, size: 66, color: Colors.white.withValues(alpha: 0.4));
        }
        // The middle star sits higher and bigger, like a podium.
        return Padding(
          padding: EdgeInsets.only(left: 4, right: 4, bottom: i == 1 ? 16 : 0),
          child: Transform.scale(scale: i == 1 ? 1.3 : 1.05, child: star),
        );
      }),
    );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: FittedBox(fit: BoxFit.scaleDown, child: row),
    );
    if (widget.stars == 0) return padded;
    return Sunburst(size: 130, color: const Color(0x88FFD23F), child: padded);
  }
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
          const Text('PLATINADO',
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
