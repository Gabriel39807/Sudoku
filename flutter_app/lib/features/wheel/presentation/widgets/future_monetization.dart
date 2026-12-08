import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../shared/widgets/candy.dart';
import '../../domain/wheel_reward.dart';
import '../../../../l10n/l10n.dart';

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
              icon: Icons.play_circle_outline, title: context.l10n.wheelVerAnuncio, subtitle: context.l10n.wheelT1Giro, palette: palette,
              spinType: SpinType.ad,
            ),
            const SizedBox(width: 10),
            MonetButton(
              icon: Icons.shopping_cart_outlined, title: context.l10n.wheelComprarGiros, subtitle: '3 / 10 / 25', palette: palette,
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
          colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0.1)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white54, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: Colors.white),
          const SizedBox(height: 6),
          Text(title, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(fontSize: 9, color: Colors.white70)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0x80200A52),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(context.l10n.campaignProximamente,
                style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 1, color: CandyColors.gold)),
          ),
        ],
      ),
    );
  }
}
