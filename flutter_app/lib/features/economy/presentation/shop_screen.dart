import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/rarity.dart';
import '../../../shared/widgets/candy.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';
import '../application/wallet_provider.dart';
import '../domain/consumable_type.dart';
import '../domain/shop_catalog.dart';
import '../domain/wallet.dart';
import 'shop_purchases.dart';
import 'widgets/consumable_card.dart';
import 'widgets/pack_carousel.dart';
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
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    children: [
                      const ShopSectionTitle(title: 'PACKS', color: CandyColors.orange),
                      const SizedBox(height: 14),
                      PackCarousel(
                        wallet: wallet,
                        onBuy: (pack) => ShopPurchases.buyPack(context, ref, pack),
                      ),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'FONDOS PREMIUM'),
                      const SizedBox(height: 14),
                      _CosmeticGrid([
                        for (final item in ShopCatalog.premiumBackgrounds)
                          _cosmeticCard(context, ref, wallet, item),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'MARCOS PREMIUM', color: CandyColors.blue),
                      const SizedBox(height: 14),
                      _CosmeticGrid([
                        for (final item in ShopCatalog.premiumFrames)
                          _cosmeticCard(context, ref, wallet, item),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'AVATARES'),
                      const SizedBox(height: 14),
                      _CosmeticGrid([
                        for (final item in ShopCatalog.premiumAvatars)
                          _avatarCard(context, ref, wallet, item, isFrame: false),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'MARCOS DE AVATAR', color: CandyColors.blue),
                      const SizedBox(height: 14),
                      _CosmeticGrid([
                        for (final item in ShopCatalog.premiumAvatarFrames)
                          _avatarCard(context, ref, wallet, item, isFrame: true),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES', color: CandyColors.green),
                      const SizedBox(height: 14),
                      ..._consumableCards(context, ref, wallet, ShopCatalog.consumables),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'PROTECTORES DE RACHA'),
                      const SizedBox(height: 14),
                      ..._consumableCards(context, ref, wallet, ShopCatalog.streakShields),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES PREMIUM', color: CandyColors.orange),
                      const SizedBox(height: 14),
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
    final rarity = Rarity.fromName(item.rarity);
    return ShopCosmeticCard(
      leading: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [CandyColors.lighten(rarity.color), CandyColors.darken(rarity.color, 0.2)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(
          item.type == 'background' ? Icons.landscape : Icons.filter_frames,
          size: 44,
          color: Colors.white,
        ),
      ),
      name: item.name,
      rarity: rarity,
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
        size: 72,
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

/// Two tiles per row on phones, three when there is room.
class _CosmeticGrid extends StatelessWidget {
  final List<Widget> cards;
  const _CosmeticGrid(this.cards);

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        // Floored so rounding never pushes the last tile to a new row.
        final width = ((constraints.maxWidth - _gap * (columns - 1)) / columns).floorToDouble();
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [for (final card in cards) SizedBox(width: width, child: card)],
        );
      },
    );
  }
}
