import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../domain/consumable_purchase.dart';
import '../../domain/consumable_type.dart';
import '../../domain/shop_catalog.dart';
import '../../domain/wallet.dart';
import 'consumable_visuals.dart';
import '../../../../l10n/l10n.dart';

/// One card per consumable type: name, what it does, how many the player holds
/// out of the cap, and one buy chip per offer (single unit and packs).
///
/// The card never decides about money itself: it asks [ConsumablePurchase] and
/// calls [onBuy] when the purchase can go through, or [onRefused] with the
/// reason when it cannot (so the screen can explain it).
class ConsumableCard extends StatelessWidget {
  final ConsumableType type;

  /// Offers of this type, smallest quantity first.
  final List<ShopConsumable> offers;
  final Wallet wallet;
  final void Function(ShopConsumable offer) onBuy;
  final void Function(ShopConsumable offer, PurchaseOutcome outcome) onRefused;

  const ConsumableCard({
    super.key,
    required this.type,
    required this.offers,
    required this.wallet,
    required this.onBuy,
    required this.onRefused,
  });

  @override
  Widget build(BuildContext context) {
    final visual = ConsumableVisual.of(type);
    final count = wallet.countOf(type);
    final full = ConsumablePurchase.space(wallet, type) == 0;
    final unitOffer = offers.where((o) => o.quantity == 1).firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CandyPanel(
      accent: full ? CandyColors.green : visual.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(visual: visual),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 17, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(unitOffer?.description ?? offers.first.description,
                        style: const TextStyle(fontSize: 12, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StockLabel(count: count, cap: type.cap, full: full, color: visual.color),
            ],
          ),
          const SizedBox(height: 10),
          _StockBar(count: count, cap: type.cap, color: full ? Colors.greenAccent : visual.color),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < offers.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _OfferChip(
                    offer: offers[i],
                    outcome: ConsumablePurchase.check(wallet, offers[i]),
                    discountPercent: _discountPercent(offers[i], unitOffer),
                    onBuy: () => onBuy(offers[i]),
                    onRefused: (outcome) => onRefused(offers[i], outcome),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      ),
    ).animate().fade(duration: 300.ms).slideX(begin: 0.05);
  }

  /// Saving of a pack against buying the same units one by one (0 when none).
  static int _discountPercent(ShopConsumable offer, ShopConsumable? unit) {
    if (unit == null || offer.quantity <= 1) return 0;
    final full = unit.price * offer.quantity;
    return ((1 - offer.price / full) * 100).round();
  }
}

class _IconTile extends StatelessWidget {
  final ConsumableVisual visual;
  const _IconTile({required this.visual});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [CandyColors.lighten(visual.color), visual.color],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: visual.color.withValues(alpha: 0.18), blurRadius: 12),
        ],
      ),
      child: Icon(visual.icon, size: 28, color: Colors.white),
    );
  }
}

class _StockLabel extends StatelessWidget {
  final int count;
  final int cap;
  final bool full;
  final Color color;

  const _StockLabel({
    required this.count,
    required this.cap,
    required this.full,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('$count/$cap',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white)),
        if (full)
          Text(context.l10n.economyLleno,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.greenAccent)),
      ],
    );
  }
}

class _StockBar extends StatelessWidget {
  final int count;
  final int cap;
  final Color color;

  const _StockBar({required this.count, required this.cap, required this.color});

  @override
  Widget build(BuildContext context) {
    final ratio = cap > 0 ? (count / cap).clamp(0.0, 1.0) : 0.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: ratio),
        duration: 500.ms,
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 10,
          backgroundColor: Colors.white.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}

class _OfferChip extends StatelessWidget {
  final ShopConsumable offer;
  final PurchaseOutcome outcome;
  final int discountPercent;
  final VoidCallback onBuy;
  final void Function(PurchaseOutcome outcome) onRefused;

  const _OfferChip({
    required this.offer,
    required this.outcome,
    required this.discountPercent,
    required this.onBuy,
    required this.onRefused,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = outcome == PurchaseOutcome.success;
    final color = enabled ? CandyColors.green : CandyColors.disabled;
    final radius = BorderRadius.circular(14);

    return Material(
      key: ValueKey('offer_${offer.id}'),
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CandyColors.lighten(color), color],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
          boxShadow: [BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 4))],
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: enabled ? onBuy : () => onRefused(outcome),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('x${offer.quantity}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(CurrencyAssets.iconFor(offer.currency), size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text('${offer.price}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Colors.white,
                              shadows: candyTextShadow)),
                    ],
                  ),
                ),
                SizedBox(
                  height: 15,
                  child: discountPercent > 0
                      ? Text('-$discountPercent%',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              shadows: candyTextShadow))
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
