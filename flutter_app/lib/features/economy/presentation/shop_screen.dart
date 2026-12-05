import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/rarity.dart';
import '../../../shared/widgets/candy.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';
import '../application/wallet_provider.dart';
import '../domain/consumable_type.dart';
import '../domain/shop_catalog.dart';
import '../domain/wallet.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../game/presentation/widgets/gem_frame.dart';
import '../application/look_ownership_provider.dart';
import '../domain/look_unlocks.dart';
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
            constraints: const BoxConstraints(maxWidth: 1200),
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
                          if (LookUnlocks.of(LookKind.avatar, item.id).gems != null)
                          _avatarCard(context, ref, wallet, item, isFrame: false),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'MARCOS DE AVATAR', color: CandyColors.blue),
                      const SizedBox(height: 14),
                      _CosmeticGrid([
                        for (final item in ShopCatalog.premiumAvatarFrames)
                          if (LookUnlocks.of(LookKind.avatarFrame, item.id).gems != null)
                          _avatarCard(context, ref, wallet, item, isFrame: true),
                      ]),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES', color: CandyColors.green),
                      const SizedBox(height: 14),
                      _ConsumableGrid(_consumableCards(context, ref, wallet, ShopCatalog.consumables)),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'PROTECTORES DE RACHA'),
                      const SizedBox(height: 14),
                      _ConsumableGrid(_consumableCards(context, ref, wallet, ShopCatalog.streakShields)),
                      const SizedBox(height: 24),
                      const ShopSectionTitle(title: 'CONSUMIBLES PREMIUM', color: CandyColors.orange),
                      const SizedBox(height: 14),
                      _ConsumableGrid(_consumableCards(context, ref, wallet, ShopCatalog.gemConsumables)),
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
      leading: item.type == 'background'
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(BackgroundCatalog.byId(item.id)!.assetPath,
                  width: double.infinity, height: 84, fit: BoxFit.cover),
            )
          : SizedBox.square(dimension: 84, child: GemFrame(style: GemFrameStyle.of(item.id)!)),
      name: item.name,
      rarity: rarity,
      kind: item.type == 'background' ? 'Fondo' : 'Marco',
      owned: item.type == 'background'
          ? ref.watch(cosmeticInventoryProvider).isUnlocked(item.id)
          : ref.watch(lookOwnershipProvider).owns(LookKind.boardFrame, item.id),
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

/// Equal-width tiles: as many as fit, at least two.
class _CosmeticGrid extends StatelessWidget {
  final List<Widget> cards;
  const _CosmeticGrid(this.cards);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _Tiles(
          cards,
          columns: (constraints.maxWidth / 185).floor().clamp(2, 6),
          width: constraints.maxWidth,
        ),
      );
}

/// Consumable cards: one per row on phones, two or three when there is room.
class _ConsumableGrid extends StatelessWidget {
  final List<Widget> cards;
  const _ConsumableGrid(this.cards);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _Tiles(
          cards,
          columns: (constraints.maxWidth / 340).floor().clamp(1, 3),
          width: constraints.maxWidth,
          runSpacing: 0, // the cards carry their own bottom margin
        ),
      );
}

class _Tiles extends StatelessWidget {
  final List<Widget> cards;
  final int columns;
  final double width;
  final double runSpacing;

  const _Tiles(this.cards, {required this.columns, required this.width, this.runSpacing = _gap});

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    // Floored so rounding never pushes the last tile to a new row.
    final tile = ((width - _gap * (columns - 1)) / columns).floorToDouble();
    return Wrap(
      spacing: _gap,
      runSpacing: runSpacing,
      children: [for (final card in cards) SizedBox(width: tile, child: card)],
    );
  }
}
