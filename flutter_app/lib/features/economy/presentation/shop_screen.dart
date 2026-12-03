import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/rarity.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';
import '../application/wallet_provider.dart';
import '../domain/consumable_type.dart';
import '../domain/shop_catalog.dart';
import '../domain/wallet.dart';
import 'shop_purchases.dart';
import 'widgets/consumable_card.dart';
import 'widgets/shop_cosmetic_card.dart';
import 'widgets/shop_header.dart';
import 'widgets/shop_section_title.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                ShopHeader(wallet: wallet),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    children: [
                      const ShopSectionTitle(title: 'FONDOS PREMIUM'),
                      const SizedBox(height: 8),
                      for (final item in ShopCatalog.premiumBackgrounds)
                        _cosmeticCard(context, ref, wallet, item),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'MARCOS PREMIUM'),
                      const SizedBox(height: 8),
                      for (final item in ShopCatalog.premiumFrames)
                        _cosmeticCard(context, ref, wallet, item),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'AVATARES'),
                      const SizedBox(height: 8),
                      for (final item in ShopCatalog.premiumAvatars)
                        _avatarCard(context, ref, wallet, item, isFrame: false),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'MARCOS DE AVATAR'),
                      const SizedBox(height: 8),
                      for (final item in ShopCatalog.premiumAvatarFrames)
                        _avatarCard(context, ref, wallet, item, isFrame: true),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES'),
                      const SizedBox(height: 8),
                      ..._consumableCards(context, ref, wallet, ShopCatalog.consumables),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'PROTECTORES DE RACHA'),
                      const SizedBox(height: 8),
                      ..._consumableCards(context, ref, wallet, ShopCatalog.streakShields),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES PREMIUM'),
                      const SizedBox(height: 8),
                      ..._consumableCards(context, ref, wallet, ShopCatalog.gemConsumables),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One card per consumable type found in [offers], in catalog order.
  List<Widget> _consumableCards(
    BuildContext context,
    WidgetRef ref,
    Wallet wallet,
    List<ShopConsumable> offers,
  ) {
    final types = <ConsumableType>[];
    for (final offer in offers) {
      if (offer.type.isForSale && !types.contains(offer.type)) types.add(offer.type);
    }
    return [
      for (final type in types)
        ConsumableCard(
          type: type,
          offers: ShopCatalog.offersFor(type),
          wallet: wallet,
          onBuy: (offer) => ShopPurchases.buyConsumable(context, ref, offer),
          onRefused: (offer, outcome) =>
              ShopPurchases.explainRefusal(context, ref, offer, outcome),
        ),
    ];
  }

  Widget _cosmeticCard(BuildContext context, WidgetRef ref, Wallet wallet, ShopCosmetic item) {
    final primary = Theme.of(context).primaryColor;
    return ShopCosmeticCard(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.image_outlined, size: 24, color: primary),
      ),
      name: item.name,
      rarity: Rarity.fromName(item.rarity),
      kind: item.type == 'background' ? 'Fondo' : 'Marco',
      owned: wallet.ownedPremiumCosmetics.contains(item.id),
      gemCost: item.gemCost,
      gems: wallet.gems,
      onBuy: () => ShopPurchases.buyCosmetic(context, ref, item),
    );
  }

  Widget _avatarCard(
    BuildContext context,
    WidgetRef ref,
    Wallet wallet,
    ShopAvatar item, {
    required bool isFrame,
  }) {
    return ShopCosmeticCard(
      leading: PlayerProfileAvatar(
        avatarId: isFrame ? null : item.id,
        frameId: isFrame ? item.id : null,
        size: 48,
        showBreathing: false,
      ),
      name: item.name,
      rarity: Rarity.fromName(item.rarity),
      owned: wallet.ownedPremiumCosmetics.contains(item.id),
      gemCost: item.gemCost,
      gems: wallet.gems,
      onBuy: () => isFrame
          ? ShopPurchases.buyAvatarFrame(context, ref, item)
          : ShopPurchases.buyAvatar(context, ref, item),
    );
  }
}
