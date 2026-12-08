import 'package:flutter/material.dart';
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../../../l10n/l10n.dart';

/// Compact row with what something pays: XP, gems and tokens. A zero amount is
/// not shown. Shared by the daily missions and the victory screen.
class RewardChips extends StatelessWidget {
  final int xp;
  final int gems;
  final int tokens;
  final double fontSize;

  const RewardChips({
    super.key,
    this.xp = 0,
    this.gems = 0,
    this.tokens = 0,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (xp > 0)
          Text(context.l10n.progressionXp(xp),
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: Colors.greenAccent.shade200),
          ),
        if (gems > 0) _currency(CurrencyType.gems, gems),
        if (tokens > 0) _currency(CurrencyType.tokens, tokens),
      ],
    );
  }

  Widget _currency(CurrencyType type, int amount) {
    final color = CurrencyAssets.colorFor(type);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CurrencyAssets.iconFor(type), size: fontSize + 3, color: color),
        const SizedBox(width: 2),
        Text(
          '+$amount',
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
