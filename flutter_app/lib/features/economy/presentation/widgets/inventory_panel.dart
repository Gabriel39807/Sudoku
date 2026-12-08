import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../application/wallet_provider.dart';
import '../../domain/consumable_type.dart';
import '../../../../l10n/l10n.dart';

/// The backpack: every consumable the player holds.
class InventoryPanel extends ConsumerWidget {
  const InventoryPanel({super.key});

  static const _looks = <ConsumableType, (IconData, Color)>{
    ConsumableType.hint: (Icons.lightbulb, CandyColors.gold),
    ConsumableType.advancedNote: (Icons.edit_note, CandyColors.blue),
    ConsumableType.streakShield: (Icons.local_fire_department, CandyColors.orange),
    ConsumableType.errorShield: (Icons.shield, CandyColors.green),
    ConsumableType.timeFreeze: (Icons.ac_unit, Color(0xFF4DD0E1)),
    ConsumableType.revive: (Icons.favorite, CandyColors.red),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    return CandyPanel(
      accent: CandyColors.pink,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          CandyBanner(context.l10n.economyMiMochila, fontSize: 16),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth > 480 ? 3 : 2;
              final width = (box.maxWidth - 10 * (columns - 1)) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final type in ConsumableType.values)
                    if (type.isForSale) SizedBox(width: width, child: _slot(type, wallet.countOf(type))),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _slot(ConsumableType type, int count) {
    final (icon, color) = _looks[type] ?? (Icons.category, CandyColors.purple);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: CandyColors.darken(color, 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: count > 0 ? color : Colors.white30),
          Text('x$count',
              style: TextStyle(
                  fontFamily: CandyFonts.display, fontSize: 24, color: Colors.white, shadows: candyTextShadow)),
          Text(type.pluralLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
