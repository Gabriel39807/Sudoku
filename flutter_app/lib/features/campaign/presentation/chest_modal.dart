import 'package:flutter/material.dart';

import '../../../shared/widgets/candy.dart';
import '../domain/chest.dart';
import 'widgets/chest_reward_lines.dart';
import 'widgets/chest_show.dart';
import 'widgets/kawaii_chest.dart';

/// Full screen opening of one chest.
class ChestOpenModal extends StatelessWidget {
  final WorldChest chest;

  /// What opening the chest really gave.
  final ChestResult result;

  const ChestOpenModal({super.key, required this.chest, required this.result});

  @override
  Widget build(BuildContext context) {
    final title = switch (chest.type) {
      ChestType.mini => 'Cofre pequeño',
      ChestType.world => 'Cofre del mundo',
      ChestType.boss => 'Cofre de jefe',
      ChestType.completion => '¡Cofre de la corona!',
    };
    return Material(
      color: const Color(0xFF1B0F3D),
      child: CandyBackdrop(
        color: Color.lerp(chestColorFor(chest.type), CandyColors.purple, 0.55)!,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (result.reward.isJackpot) ...[
                      const CandyBanner('¡JACKPOT!', color: CandyColors.orange),
                      const SizedBox(height: 10),
                    ],
                    FittedBox(child: CandyBanner(title)),
                    const SizedBox(height: 8),
                    ChestShow(
                      type: chest.type,
                      lines: chestRewardLines(result),
                      buttonLabel: 'RECOGER',
                      onDone: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
