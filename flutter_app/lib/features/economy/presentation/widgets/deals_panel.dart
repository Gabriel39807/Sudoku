import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/daily_deals.dart';
import '../../domain/look_unlocks.dart';
import '../look_purchase.dart';
import '../../../../l10n/l10n.dart';

/// Today's discounts, with the time left until they change.
class DealsPanel extends ConsumerStatefulWidget {
  const DealsPanel({super.key});

  @override
  ConsumerState<DealsPanel> createState() => _DealsPanelState();
}

class _DealsPanelState extends ConsumerState<DealsPanel> {
  late final Timer _clock = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _clock; // starts ticking
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final left = DateTime(now.year, now.month, now.day + 1).difference(now);
    final deals = DailyDeals.of(now);
    return CandyPanel(
      accent: CandyColors.gold,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          FittedBox(child: CandyBanner(context.l10n.economyOfertasDelDia, color: CandyColors.red, fontSize: 20)),
          const SizedBox(height: 6),
          Text(context.l10n.economyCambianEnHMin(left.inHours, left.inMinutes % 60),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth > 560 ? 4 : 2;
              final width = (box.maxWidth - 10 * (columns - 1)) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [for (final deal in deals) SizedBox(width: width.floorToDouble(), child: _card(deal))],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _card(DailyDeal deal) {
    final rarity = LookUnlocks.rarityOf(deal.kind, deal.id);
    final owned = ownsLook(ref, deal.kind, deal.id);
    return GestureDetector(
      key: ValueKey('deal_${deal.id}'),
      onTap: owned
          ? null
          : () => confirmAndBuyLook(context, ref,
              kind: deal.kind, id: deal.id, price: deal.price, fullPrice: deal.fullPrice),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: CandyColors.darken(rarity.color, 0.5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CandyColors.lighten(rarity.color), width: 2),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: CandyColors.red, borderRadius: BorderRadius.circular(99)),
                child: const Text('-${DailyDeals.percentOff}%',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
              ).animate(onPlay: (c) => c.repeat(reverse: true), autoPlay: !MediaQuery.of(context).disableAnimations)
                  .scaleXY(end: 1.15, duration: 700.ms),
            ),
            SizedBox(height: 76, child: FittedBox(child: LookPreview(deal.kind, deal.id))),
            const SizedBox(height: 4),
            Text(LookUnlocks.nameOf(deal.kind, deal.id),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: CandyFonts.display, fontSize: 14, color: Colors.white)),
            Text(LookUnlocks.kindLabel(deal.kind),
                maxLines: 1, style: const TextStyle(fontSize: 11, color: Colors.white70)),
            const SizedBox(height: 4),
            FittedBox(
              child: owned
                  ? Text(context.l10n.economyTuyo, style: TextStyle(color: CandyColors.gold, fontWeight: FontWeight.w900))
                  : Row(
                      children: [
                        const Icon(Icons.diamond, size: 16, color: CandyColors.pink),
                        Text(' ${deal.fullPrice} ',
                            style: const TextStyle(color: Colors.white60, decoration: TextDecoration.lineThrough)),
                        Text('${deal.price}',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
