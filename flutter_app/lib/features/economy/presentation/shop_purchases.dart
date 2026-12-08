import '../../../core/audio/audio_events.dart';
import '../../../core/audio/sfx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../application/wallet_provider.dart';
import '../../cosmetics/application/cosmetics_provider.dart';
import '../domain/look_unlocks.dart';
import '../domain/consumable_purchase.dart';
import '../domain/shop_catalog.dart';
import '../../../ui/currency/currency_type.dart';
import 'not_enough_dialog.dart';
import 'shop_messages.dart';
import 'widgets/consumable_visuals.dart';

/// What happens when the player taps "buy" in the shop: pays through the
/// wallet, grants the item and tells the player the result.
class ShopPurchases {
  ShopPurchases._();

  static Future<void> buyConsumable(
    BuildContext context,
    WidgetRef ref,
    ShopConsumable item,
  ) async {
    final notifier = ref.read(walletProvider.notifier);
    final outcome = await notifier.buyConsumable(item);
    if (!context.mounted) return;
    if (outcome == PurchaseOutcome.success) {
      Sfx.play(AudioEvent.purchaseSuccess);
      final count = ref.read(walletProvider).countOf(item.type);
      _snack(context, ShopMessages.purchased(item, count),
          icon: ConsumableVisual.of(item.type).icon, color: ConsumableVisual.of(item.type).color);
    } else {
      explainRefusal(context, ref, item, outcome);
    }
  }

  static Future<void> buyPack(BuildContext context, WidgetRef ref, ShopPack pack) async {
    final outcome = await ref.read(walletProvider.notifier).buyPack(pack);
    if (!context.mounted) return;
    Sfx.play(outcome == PurchaseOutcome.success ? AudioEvent.purchaseSuccess : AudioEvent.purchaseFail);
    if (outcome == PurchaseOutcome.success) {
      _snack(context, ShopMessages.packPurchased(pack),
          icon: Icons.card_giftcard, color: Colors.greenAccent);
    } else {
      final wallet = ref.read(walletProvider);
      final message = ShopMessages.packRefused(pack, wallet);
      final missing = pack.price - (pack.currency == CurrencyType.gems ? wallet.gems : wallet.tokens);
      if (outcome == PurchaseOutcome.insufficientFunds) {
        showNotEnough(context, currency: pack.currency, missing: missing, message: message);
      } else {
        _snack(context, message, icon: Icons.info_outline_rounded, color: Colors.orangeAccent);
      }
    }
  }

  /// Tells the player why [item] could not be bought.
  static void explainRefusal(
    BuildContext context,
    WidgetRef ref,
    ShopConsumable item,
    PurchaseOutcome outcome,
  ) {
    Sfx.play(AudioEvent.purchaseFail);
    final wallet = ref.read(walletProvider);
    if (outcome == PurchaseOutcome.inventoryFull) {
      _snack(context, ShopMessages.inventoryFull(item, wallet),
          icon: Icons.info_outline_rounded, color: Colors.orangeAccent);
      return;
    }
    showNotEnough(context,
        currency: item.currency,
        missing: item.price - (item.currency == CurrencyType.gems ? wallet.gems : wallet.tokens),
        message: ShopMessages.insufficientFunds(item, wallet));
  }

  /// Premium backgrounds and frames (the "cosmetic" lists of the catalog).
  static Future<void> buyCosmetic(BuildContext context, WidgetRef ref, ShopCosmetic item) async {
    final isBackground = item.type == 'background';
    // Board frames are owned under their look key, wherever they were bought.
    final id = isBackground ? item.id : LookUnlocks.key(LookKind.boardFrame, item.id);
    if (!await _payWithGems(context, ref, id, item.gemCost)) return;
    if (isBackground) {
      await ref.read(cosmeticInventoryProvider.notifier).unlockBackground(item.id);
    }
    if (!context.mounted) return;
    final reward = UnlockReward.fromRarityString(
      id: 'shop_${item.id}',
      type: isBackground ? RewardType.background : RewardType.boardFrame,
      rarityName: item.rarity,
      title: item.name,
      cosmeticId: item.id,
    );
    final result = await RewardQueue.show(context, reward);
    if (result == 'equip') {
      if (isBackground) {
        ref.read(cosmeticInventoryProvider.notifier).equipBackground(item.id);
      } else {
        ref.read(cosmeticsProvider.notifier).selectFrame(item.id);
      }
    } else if (result == 'view') {
      if (!context.mounted) return;
      context.push('/customization', extra: {'initialTab': 2});
    }
  }

  static Future<void> buyAvatar(BuildContext context, WidgetRef ref, ShopAvatar item) async {
    if (!await _payWithGems(context, ref, item.id, item.gemCost)) return;
    final inv = ref.read(avatarInventoryProvider.notifier);
    await inv.unlockAvatar(item.id);
    await inv.selectAvatar(item.id);
    if (!context.mounted) return;
    final reward = UnlockReward.fromRarityString(
      id: 'shop_${item.id}',
      type: RewardType.avatar,
      rarityName: item.rarity,
      title: item.name,
      cosmeticId: item.id,
    );
    final result = await RewardQueue.show(context, reward);
    if (result == 'view') {
      if (!context.mounted) return;
      context.push('/customization', extra: {'initialTab': 0});
    }
  }

  static Future<void> buyAvatarFrame(BuildContext context, WidgetRef ref, ShopAvatar item) async {
    if (!await _payWithGems(context, ref, item.id, item.gemCost)) return;
    final inv = ref.read(avatarInventoryProvider.notifier);
    await inv.unlockFrame(item.id);
    await inv.selectFrame(item.id);
    if (!context.mounted) return;
    final reward = UnlockReward.fromRarityString(
      id: 'shop_${item.id}',
      type: RewardType.frame,
      rarityName: item.rarity,
      title: item.name,
      cosmeticId: item.id,
    );
    final result = await RewardQueue.show(context, reward);
    if (result == 'view') {
      if (!context.mounted) return;
      context.push('/customization', extra: {'initialTab': 1});
    }
  }

  /// Charges a cosmetic. Shows a message and returns false when it fails.
  static Future<bool> _payWithGems(BuildContext context, WidgetRef ref, String id, int cost) async {
    final ok = await ref.read(walletProvider.notifier).buyPremiumCosmetic(id, cost);
    Sfx.play(ok ? AudioEvent.purchaseSuccess : AudioEvent.purchaseFail);
    if (!ok && context.mounted) {
      showNotEnough(context, currency: CurrencyType.gems, missing: cost - ref.read(walletProvider).gems);
    }
    return ok;
  }

  static void _snack(
    BuildContext context,
    String message, {
    required IconData icon,
    required Color color,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF26262B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color.withValues(alpha: 0.5)),
          ),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: const TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      );
  }
}
