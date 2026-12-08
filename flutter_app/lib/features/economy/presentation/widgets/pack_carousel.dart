import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../domain/consumable_purchase.dart';
import '../../domain/shop_catalog.dart';
import '../../domain/wallet.dart';
import 'consumable_visuals.dart';
import 'pack_cover.dart';
import '../../../../l10n/l10n.dart';

/// The packs of the shop. It turns on its own, endlessly, and waits while the
/// player is touching it.
class PackCarousel extends StatefulWidget {
  final Wallet wallet;
  final ValueChanged<ShopPack> onBuy;

  const PackCarousel({super.key, required this.wallet, required this.onBuy});

  static const autoAdvance = Duration(seconds: 4);

  @override
  State<PackCarousel> createState() => _PackCarouselState();
}

class _PackCarouselState extends State<PackCarousel> {
  static const _colors = [CandyColors.green, CandyColors.pink, CandyColors.orange];

  /// Far from zero, so it can be swiped back as well as forward.
  static final _start = ShopCatalog.packs.length * 100;

  PageController? _controller;
  Timer? _timer;
  late int _page = _start;

  @override
  void initState() {
    super.initState();
    _resume();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _resume() {
    _timer?.cancel();
    _timer = Timer.periodic(PackCarousel.autoAdvance, (_) {
      if (!mounted || MediaQuery.of(context).disableAnimations) return;
      _goTo(_page + 1);
    });
  }

  void _goTo(int page) {
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    controller.animateToPage(page,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  /// Two packs fit side by side on a wide screen.
  PageController _controllerFor(double fraction) {
    final current = _controller;
    if (current != null && current.viewportFraction == fraction) return current;
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => current.dispose());
    }
    return _controller = PageController(viewportFraction: fraction, initialPage: _page);
  }

  @override
  Widget build(BuildContext context) {
    const packs = ShopCatalog.packs;
    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _controllerFor(constraints.maxWidth >= 700 ? 0.48 : 0.9);
        return Column(
          children: [
            Listener(
              onPointerDown: (_) => _timer?.cancel(),
              onPointerUp: (_) => _resume(),
              onPointerCancel: (_) => _resume(),
              child: SizedBox(
                height: 318,
                child: PageView.builder(
                  controller: controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemBuilder: (context, i) {
                    final pack = packs[i % packs.length];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(5, 0, 5, 8),
                      child: _PackCard(
                        pack: pack,
                        color: _colors[i % packs.length],
                        canBuy: ConsumablePurchase.checkPack(widget.wallet, pack) ==
                            PurchaseOutcome.success,
                        onBuy: () => widget.onBuy(pack),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < packs.length; i++)
                  GestureDetector(
                    onTap: () {
                      _resume();
                      _goTo(_page - _page % packs.length + i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page % packs.length ? 26 : 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: i == _page % packs.length ? CandyColors.gold : Colors.white70,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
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
                  style: TextStyle(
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
                child: Text(context.l10n.economyAhorras(saved),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3B1560),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            width: double.infinity,
            child: PackCover(PackCover.forPack(pack.id)),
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
            style: TextStyle(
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
