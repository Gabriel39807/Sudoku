import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../../economy/domain/economy_config.dart';
import '../../../economy/domain/wallet.dart';

// ── Token Shop ──────────────────────────────────────────────────────────

class TokenShop extends StatelessWidget {
  final Wallet wallet;
  final AppPalette palette;
  final Function(int cost, int spins) onBuy;

  const TokenShop({super.key, required this.wallet, required this.palette, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('COMPRAR CON TOKENS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 3, color: palette.wheelAccent.withValues(alpha: 0.5))),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < EconomyConfig.wheelTokenSpinPacks.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              TokenCard(
                cost: EconomyConfig.wheelTokenSpinPacks[i].tokenCost,
                spins: EconomyConfig.wheelTokenSpinPacks[i].spins,
                wallet: wallet,
                palette: palette,
                onBuy: onBuy,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class TokenCard extends StatelessWidget {
  final int cost;
  final int spins;
  final Wallet wallet;
  final AppPalette palette;
  final Function(int cost, int spins) onBuy;

  const TokenCard({
    super.key,
    required this.cost,
    required this.spins,
    required this.wallet,
    required this.palette,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = wallet.tokens >= cost;
    // How much cheaper each spin is than buying single spins.
    final single = EconomyConfig.wheelTokenSpinPacks.first;
    final saving = ((1 - cost / (spins * single.tokenCost / single.spins)) * 100).round();

    return GestureDetector(
      onTap: canAfford ? () => onBuy(cost, spins) : null,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              palette.wheelAccent.withValues(alpha: canAfford ? 0.08 : 0.03),
              Colors.white.withValues(alpha: 0.02),
            ],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: canAfford ? palette.wheelAccent.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
          boxShadow: canAfford
              ? [BoxShadow(color: palette.wheelAccent.withValues(alpha: 0.06), blurRadius: 8, spreadRadius: 1)]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CurrencyAssets.iconFor(CurrencyType.tokens), size: 14,
                    color: canAfford ? CurrencyAssets.colorFor(CurrencyType.tokens) : CurrencyAssets.colorFor(CurrencyType.tokens).withValues(alpha: 0.3)),
                const SizedBox(width: 4),
                Text('$cost',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900,
                        color: canAfford ? Colors.white : Colors.white.withValues(alpha: 0.3))),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: canAfford ? palette.success.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('+$spins Giro${spins > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                      color: canAfford ? palette.success : Colors.white.withValues(alpha: 0.2))),
            ),
            if (spins > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Ahorras $saving%',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                        color: canAfford ? palette.success.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.15))),
              ),
          ],
        ),
      ),
    );
  }
}
