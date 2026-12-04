import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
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
    return CandyButton(
      label: '$price',
      icon: CurrencyAssets.iconFor(currency),
      height: 44,
      fontSize: 16,
      expand: true,
      onPressed: canAfford ? onTap : null,
    );
  }
}
