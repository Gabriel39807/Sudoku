import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../game/presentation/widgets/game_hud.dart';

import '../../domain/sudoku_variant.dart';
import '../../../../l10n/l10n.dart';

/// Header of a campaign level: level, board size or boss, and the clock. A time
/// attack boss shows its countdown (red in the last 30 seconds, pulsing in the
/// last 10); other levels show the time played when [showTimer] is true.
class CampaignHeader extends StatelessWidget {
  final int level;
  final SudokuVariant variant;
  final bool showTimer;
  final int elapsed;

  /// Seconds left on the countdown, or null when the level has none.
  final int? countdown;

  /// Boss type label (for example `CONTRARRELOJ`), or null on a normal level.
  final String? bossLabel;
  final VoidCallback onExit;

  /// Seconds left from which the countdown turns red / pulses.
  static const urgentSeconds = 30;
  static const criticalSeconds = 10;

  const CampaignHeader({
    super.key,
    required this.level,
    required this.variant,
    required this.showTimer,
    required this.elapsed,
    required this.onExit,
    this.countdown,
    this.bossLabel,
  });

  @override
  Widget build(BuildContext context) {
    final left = countdown;
    return GameHud(
      eyebrow:  context.l10n.statsCampana,
      title: context.l10n.campaignNivel(level),
      color: bossLabel == null ? CandyColors.pink : CandyColors.orange,
      caption: bossLabel == null ? '${variant.boardSize}x${variant.boardSize}' : context.l10n.campaignJefe2(bossLabel!),
      highlightCaption: bossLabel != null,
      clock: left != null
          ? GameClock(
              text: _fmt(left),
              icon: Icons.hourglass_bottom,
              urgent: left <= urgentSeconds,
              critical: left <= criticalSeconds,
            )
          : showTimer
              ? GameClock(text: _fmt(elapsed))
              : null,
      onExit: onExit,
    );
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
