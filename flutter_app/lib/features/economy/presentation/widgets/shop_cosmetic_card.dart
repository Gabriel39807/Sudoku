import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/rarity.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_type.dart';
import 'price_button.dart';
import 'rarity_chip.dart';
import '../../../../l10n/l10n.dart';

/// Tile of a cosmetic sold for gems (background, frame, avatar, avatar frame).
class ShopCosmeticCard extends StatelessWidget {
  final Widget leading;
  final String name;
  final Rarity rarity;

  /// Optional small text next to the rarity chip (for example "Fondo").
  final String? kind;
  final bool owned;
  final int gemCost;
  final int gems;
  final VoidCallback onBuy;

  const ShopCosmeticCard({
    super.key,
    required this.leading,
    required this.name,
    required this.rarity,
    this.kind,
    required this.owned,
    required this.gemCost,
    required this.gems,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return CandyPanel(
      accent: owned ? CandyColors.green : rarity.color,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 84, child: Center(child: leading)),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: Colors.white,
              shadows: candyTextShadow,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RarityChip(rarity: rarity),
                if (kind != null) ...[
                  const SizedBox(width: 6),
                  Text(kind!, style: const TextStyle(fontSize: 11, color: Colors.white)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (owned)
            SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 18, color: Colors.white),
                  SizedBox(width: 6),
                  Text(context.l10n.economyPropiedad,
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
                ],
              ),
            )
          else
            PriceButton(
              currency: CurrencyType.gems,
              price: gemCost,
              canAfford: gems >= gemCost,
              onTap: onBuy,
            ),
        ],
      ),
    ).animate().fade(duration: 300.ms).scale(begin: const Offset(0.92, 0.92));
  }
}
