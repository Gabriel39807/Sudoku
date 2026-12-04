import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../domain/consumable_purchase.dart';
import '../../domain/shop_catalog.dart';
import '../../domain/wallet.dart';
import 'consumable_visuals.dart';

/// The packs of the shop, one per page.
class PackCarousel extends StatefulWidget {
  final Wallet wallet;
  final ValueChanged<ShopPack> onBuy;

  const PackCarousel({super.key, required this.wallet, required this.onBuy});

  @override
  State<PackCarousel> createState() => _PackCarouselState();
}

class _PackCarouselState extends State<PackCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  int _page = 0;

  static const _colors = [CandyColors.green, CandyColors.pink, CandyColors.orange];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const packs = ShopCatalog.packs;
    return Column(
      children: [
        SizedBox(
          height: 232,
          child: PageView.builder(
            controller: _controller,
            itemCount: packs.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.fromLTRB(5, 0, 5, 8),
              child: _PackCard(
                pack: packs[i],
                color: _colors[i % _colors.length],
                canBuy: ConsumablePurchase.checkPack(widget.wallet, packs[i]) ==
                    PurchaseOutcome.success,
                onBuy: () => widget.onBuy(packs[i]),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < packs.length; i++)
              GestureDetector(
                onTap: () => _controller.animateToPage(i,
                    duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _page ? 26 : 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: i == _page ? CandyColors.gold : Colors.white70,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PackCard extends StatelessWidget {
  final ShopPack pack;
  final Color color;
  final bool canBuy;
  final VoidCallback onBuy;

  const _PackCard({
    required this.pack,
    required this.color,
    required this.canBuy,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final saved = ((1 - pack.price / pack.separatePrice) * 100).round();
    return CandyPanel(
      accent: color,
      tinted: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pack.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: candyTextShadow,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CandyColors.gold,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'AHORRAS $saved %',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3B1560),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    for (final MapEntry(key: type, value: amount) in pack.contents.entries)
                      _item(ConsumableVisual.of(type), amount,
                          amount == 1 ? type.label : type.pluralLabel),
                  ],
                ),
              ),
            ),
          ),
          // Stays tappable when it cannot be bought, to say why.
          CandyButton(
            key: ValueKey('buy-${pack.id}'),
            label: '${pack.price}',
            icon: CurrencyAssets.iconFor(pack.currency),
            color: canBuy ? CandyColors.green : CandyColors.disabled,
            height: 48,
            expand: true,
            onPressed: onBuy,
          ),
        ],
      ),
    );
  }

  Widget _item(ConsumableVisual visual, int amount, String label) {
    return SizedBox(
      width: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: visual.color, width: 3),
            ),
            child: Icon(visual.icon, color: visual.color, size: 26),
          ),
          Text(
            'x$amount',
            style: const TextStyle(
              fontFamily: CandyFonts.display,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, height: 1.1, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
