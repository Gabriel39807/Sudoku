import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../domain/wallet.dart';
import '../../../../l10n/l10n.dart';

class ShopHeader extends StatelessWidget {
  final Wallet wallet;
  const ShopHeader({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final back = IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: CandyColors.blue,
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 2),
      ),
      icon: const Icon(Icons.arrow_back),
      onPressed: () => context.pop(),
    );
    final title = CandyBanner(context.l10n.economyTienda, color: CandyColors.orange, fontSize: 24);
    final balances = Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _Balance(type: CurrencyType.gems, amount: wallet.gems),
        _Balance(type: CurrencyType.tokens, amount: wallet.tokens),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 700
            ? Row(
                children: [back, const SizedBox(width: 12), title, const Spacer(), balances],
              )
            : Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [Align(alignment: Alignment.centerLeft, child: back), title],
                  ),
                  const SizedBox(height: 10),
                  balances,
                ],
              ),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  final CurrencyType type;
  final int amount;
  const _Balance({required this.type, required this.amount});

  @override
  Widget build(BuildContext context) {
    final color = CurrencyAssets.colorFor(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: CandyColors.wellBottom,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color, width: 2.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(CurrencyAssets.iconFor(type), size: 20, color: color),
          const SizedBox(width: 6),
          Text(
            '$amount ${CurrencyAssets.labelFor(type)}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
