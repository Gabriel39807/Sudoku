import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../domain/wheel_reward.dart';

// ── Future monetization ─────────────────────────────────────────────────

class FutureMonetization extends StatelessWidget {
  final AppPalette palette;
  const FutureMonetization({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MonetButton(
              icon: Icons.play_circle_outline, title: 'Ver anuncio', subtitle: '+1 giro', palette: palette,
              spinType: SpinType.ad,
            ),
            const SizedBox(width: 10),
            MonetButton(
              icon: Icons.shopping_cart_outlined, title: 'Comprar giros', subtitle: '3 / 10 / 25', palette: palette,
              spinType: SpinType.premium,
            ),
          ],
        ),
      ],
    );
  }
}

class MonetButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final AppPalette palette;
  final SpinType spinType;

  const MonetButton({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.palette,
    required this.spinType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [Colors.white.withValues(alpha: 0.05), Colors.white.withValues(alpha: 0.02)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        border: Border.all(color: palette.wheelAccent.withValues(alpha: 0.15), width: 1),
        boxShadow: [BoxShadow(color: palette.wheelAccent.withValues(alpha: 0.06), blurRadius: 8, spreadRadius: 1)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: palette.wheelAccent.withValues(alpha: 0.35)),
          const SizedBox(height: 6),
          Text(title, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: 0.45))),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(fontSize: 9, color: palette.wheelAccent.withValues(alpha: 0.25))),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: palette.wheelAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('PRÓXIMAMENTE',
                style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 1, color: palette.wheelAccent.withValues(alpha: 0.4))),
          ),
        ],
      ),
    );
  }
}
