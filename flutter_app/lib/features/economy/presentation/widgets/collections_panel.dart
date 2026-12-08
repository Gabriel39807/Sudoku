import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../cosmetics/domain/collections.dart';
import '../../domain/look_unlocks.dart';
import '../look_purchase.dart';
import '../../../../l10n/l10n.dart';

/// The themed sets, each with how much of it the player already has.
class CollectionsPanel extends ConsumerWidget {
  const CollectionsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth > 720
              ? 4
              : box.maxWidth > 480
                  ? 3
                  : 2;
          final width = (box.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final collection in Collections.all)
                SizedBox(width: width, child: _card(context, ref, collection)),
            ],
          );
        },
      );

  Widget _card(BuildContext context, WidgetRef ref, Collection collection) {
    final theme = collection.theme;
    final total = collection.pieces.length;
    final owned = collection.pieces.where((p) => ownsLook(ref, p.kind, p.id)).length;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CollectionScreen(collection))),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [theme.main, theme.dark]),
          border: Border.all(color: owned == total ? CandyColors.gold : Colors.white70, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x55000000), offset: Offset(0, 5))],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final color in [theme.accent, theme.main, theme.dark])
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(collection.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                    fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white, shadows: candyTextShadow)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                  value: owned / total, minHeight: 8, color: CandyColors.gold, backgroundColor: Colors.black38),
            ),
            Text('$owned / $total',
                style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, shadows: candyTextShadow)),
          ],
        ),
      ),
    );
  }
}

/// The 25 pieces of one collection: buy them, or wear the ones already won.
class CollectionScreen extends ConsumerWidget {
  final Collection collection;
  const CollectionScreen(this.collection, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pieces = collection.pieces;
    return Scaffold(
      body: CandyBackdrop(
        color: Color.lerp(collection.theme.main, CandyColors.purple, 0.6)!,
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                  Expanded(child: Center(child: CandyBanner(collection.name, fontSize: 18))),
                  const SizedBox(width: 48),
                ],
              ),
              Expanded(
                // Lazy: only the tiles on screen are built and animated.
                child: GridView.builder(
                  padding: const EdgeInsets.all(14),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.78),
                  itemCount: pieces.length,
                  itemBuilder: (context, i) => _tile(context, ref, pieces[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, CollectionPiece piece) {
    final owned = ownsLook(ref, piece.kind, piece.id);
    final rule = LookUnlocks.of(piece.kind, piece.id);
    final rarity = LookUnlocks.rarityOf(piece.kind, piece.id);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x99160C3D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rarity.color, width: 2.5),
      ),
      child: Column(
        children: [
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: LookPreview(piece.kind, piece.id))),
          Text(LookUnlocks.nameOf(piece.kind, piece.id),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(LookUnlocks.kindLabel(piece.kind), style: const TextStyle(fontSize: 10, color: Colors.white60)),
          const SizedBox(height: 6),
          if (owned)
            CandyButton(label: context.l10n.economyUsar, height: 36, fontSize: 13, onPressed: () {
              wearLook(ref, piece.kind, piece.id);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(context.l10n.economyEquipado)));
            })
          else if (rule.gems != null)
            CandyButton(
              label: '${rule.gems}',
              icon: Icons.diamond,
              color: CandyColors.pink,
              height: 36,
              fontSize: 13,
              onPressed: () => confirmAndBuyLook(context, ref, kind: piece.kind, id: piece.id, price: rule.gems!),
            )
          else
            SizedBox(
              height: 36,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_rounded, size: 14, color: CandyColors.gold),
                    const SizedBox(width: 4),
                    Text(rule.label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: CandyColors.gold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
