import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../../economy/domain/economy_config.dart';
import '../../../economy/domain/wallet.dart';
import '../../../../l10n/l10n.dart';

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
        Text(context.l10n.wheelComprarConFichas,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 3, color: Colors.white)),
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

    final color = canAfford ? CandyColors.blue : CandyColors.disabled;
    return GestureDetector(
      onTap: canAfford ? () => onBuy(cost, spins) : null,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CandyColors.lighten(color), color],
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.wheelGiro(spins),
                style: TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: candyTextShadow)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CurrencyAssets.iconFor(CurrencyType.tokens), size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text('$cost',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
              ],
            ),
            SizedBox(
              height: 18,
              child: spins > 1
                  ? Text(context.l10n.wheelAhorras(saving),
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
