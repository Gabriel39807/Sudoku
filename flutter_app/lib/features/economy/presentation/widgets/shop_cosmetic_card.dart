import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/rarity.dart';
import '../../../../ui/currency/currency_type.dart';
import 'price_button.dart';
import 'rarity_chip.dart';

/// Card of a cosmetic sold for gems (background, frame, avatar, avatar frame).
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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: owned ? 0.03 : 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: owned
              ? Colors.greenAccent.withValues(alpha: 0.2)
              : rarity.color.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    RarityChip(rarity: rarity),
                    if (kind != null) ...[
                      const SizedBox(width: 8),
                      Text(kind!, style: const TextStyle(fontSize: 11, color: Colors.white38)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (owned)
            const Text('PROPIEDAD',
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.bold, color: Colors.greenAccent))
          else
            PriceButton(
              currency: CurrencyType.gems,
              price: gemCost,
              canAfford: gems >= gemCost,
              onTap: onBuy,
            ),
        ],
      ),
    ).animate().fade(duration: 300.ms).slideX(begin: 0.05);
  }
}
