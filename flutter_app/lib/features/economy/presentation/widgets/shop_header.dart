import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../../../ui/currency/currency_widget.dart';
import '../../domain/wallet.dart';

class ShopHeader extends StatelessWidget {
  final Wallet wallet;
  const ShopHeader({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, size: 20),
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: 4),
              Text('TIENDA',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    color: Theme.of(context).primaryColor,
                  )),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CurrencyWidget(type: CurrencyType.gems, amount: wallet.gems, size: 18, showLabel: true),
              const SizedBox(width: 24),
              CurrencyWidget(type: CurrencyType.tokens, amount: wallet.tokens, size: 18, showLabel: true),
            ],
          ),
        ],
      ),
    );
  }
}
