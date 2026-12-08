import 'package:flutter/material.dart';

import '../../../shared/widgets/candy.dart';
import '../domain/chest.dart';
import 'widgets/chest_reward_lines.dart';
import 'widgets/chest_show.dart';
import 'widgets/kawaii_chest.dart';
import '../../../l10n/l10n.dart';

/// Full screen opening of one chest.
class ChestOpenModal extends StatelessWidget {
  final WorldChest chest;

  /// What opening the chest really gave.
  final ChestResult result;

  const ChestOpenModal({super.key, required this.chest, required this.result});

  @override
  Widget build(BuildContext context) {
    final title = switch (chest.type) {
      ChestType.mini => context.l10n.campaignCofrePequeno,
      ChestType.world => context.l10n.campaignCofreDelMundo,
      ChestType.boss => context.l10n.campaignCofreDeJefe,
      ChestType.completion => context.l10n.campaignCofreDeLaCorona,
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
                      CandyBanner(context.l10n.campaignJackpot, color: CandyColors.orange),
                      const SizedBox(height: 10),
                    ],
                    FittedBox(child: CandyBanner(title)),
                    const SizedBox(height: 8),
                    ChestShow(
                      type: chest.type,
                      lines: chestRewardLines(result),
                      buttonLabel: context.l10n.campaignRecoger,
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
