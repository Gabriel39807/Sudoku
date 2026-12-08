import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../economy/application/wallet_provider.dart';
import '../../../economy/domain/economy_config.dart';
import '../../../economy/domain/shop_catalog.dart';
import '../../application/game_provider.dart';
import '../../../../l10n/l10n.dart';

/// Returns true when the player wants to revive. With no stock the button buys
/// one with gems ([gems] is what the player has).
Future<bool> showReviveDialog(BuildContext context, {required int stock, int gems = 0}) async {
  final price = EconomyConfig.reviveGemCost;
  final canPay = stock > 0 || gems >= price;
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: CandyPanel(
            accent: CandyColors.red,
            radius: 28,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_rounded, size: 72, color: Color(0xFFFF4D6D)),
                  const SizedBox(height: 8),
                  CandyBanner(context.l10n.gameRevivir, color: CandyColors.red, fontSize: 22),
                  const SizedBox(height: 12),
                  Text(
                    stock > 0
                        ? context.l10n.gameSeguiEstaPartidaDonde
                        : canPay
                            ? context.l10n.gameNoTeQuedanCompra(gems)
                            :  context.l10n.gameNoTeQuedanY(gems, price),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  CandyButton(
                    label: stock > 0 ? context.l10n.gameRevivir2(stock) : context.l10n.gameComprarYRevivir(price),
                    icon: stock > 0 ? Icons.favorite_rounded : Icons.diamond_rounded,
                    color: CandyColors.green,
                    expand: true,
                    fontSize: 16,
                    onPressed: canPay ? () => Navigator.pop(ctx, true) : null,
                  ),
                  const SizedBox(height: 10),
                  CandyButton(
                    label: context.l10n.gameNoGracias,
                    color: CandyColors.purple,
                    expand: true,
                    fontSize: 15,
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return accepted ?? false;
}

/// Offers a revive after a defeat. Returns true when the game goes on, so the
/// caller must not show the defeat.
Future<bool> offerRevive(BuildContext context, WidgetRef ref) async {
  final wallet = ref.read(walletProvider);
  final stock = wallet.reviveConsumables;
  if (ref.read(gameProvider).revivesUsed >= EconomyConfig.maxRevivesPerGame) return false;
  if (!await showReviveDialog(context, stock: stock, gems: wallet.gems) || !context.mounted) {
    return false;
  }
  if (stock <= 0) {
    final offer = ShopCatalog.gemConsumables.firstWhere((c) => c.id == 'revive');
    await ref.read(walletProvider.notifier).buyConsumable(offer);
  }
  return ref.read(gameProvider.notifier).useRevive();
}
