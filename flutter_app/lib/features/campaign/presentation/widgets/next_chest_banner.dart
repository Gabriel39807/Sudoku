import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../domain/chest.dart';
import 'chest_art.dart';

/// The bait at the top of a world: how close the next chest is.
class NextChestBanner extends StatelessWidget {
  final ChestType type;

  /// A chest is waiting to be opened.
  final bool ready;

  /// Levels left to the next chest, and how far along that stretch the player is.
  final int left;
  final double progress;

  const NextChestBanner({
    super.key,
    required this.type,
    required this.ready,
    this.left = 0,
    this.progress = 1,
  });

  @override
  Widget build(BuildContext context) {
    final text = ready ? '¡Abrí tu cofre!' : (left == 1 ? '¡Falta 1 nivel!' : '¡Faltan $left niveles!');
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(8, 4, 14, 4),
      decoration: BoxDecoration(
        color: const Color(0xE62A1250),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CandyColors.gold, width: 2.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChestArt(type: type, size: 38),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: TextStyle(fontFamily: CandyFonts.display, fontSize: 14, color: Colors.white)),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: ready ? 1 : progress,
                    minHeight: 8,
                    color: CandyColors.gold,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
