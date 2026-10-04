import 'package:flutter/material.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';

/// Price tag of a cosmetic: shows the currency icon and the price, and only
/// reacts to taps when the player can afford it.
class PriceButton extends StatelessWidget {
  final CurrencyType currency;
  final int price;
  final bool canAfford;
  final VoidCallback onTap;

  const PriceButton({
    super.key,
    required this.currency,
    required this.price,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = CurrencyAssets.colorFor(currency);
    return GestureDetector(
      onTap: canAfford ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: canAfford ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: canAfford ? color.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CurrencyAssets.iconFor(currency), size: 14, color: canAfford ? color : Colors.white24),
            const SizedBox(width: 4),
            Text(price.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: canAfford ? color : Colors.white24,
                )),
          ],
        ),
      ),
    );
  }
}
