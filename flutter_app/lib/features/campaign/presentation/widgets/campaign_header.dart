import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../domain/sudoku_variant.dart';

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
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CAMPAÑA · NIVEL $level',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(
                    bossLabel == null ? '${variant.boardSize}x${variant.boardSize}' : 'JEFE · $bossLabel',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: bossLabel == null ? FontWeight.normal : FontWeight.bold,
                      color: bossLabel == null ? Colors.white54 : Colors.orangeAccent,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                if (left != null)
                  _clock(left, countdown: true)
                else if (showTimer)
                  _clock(elapsed, countdown: false),
                IconButton(
                  icon: const Icon(Icons.exit_to_app, size: 20),
                  onPressed: onExit,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _clock(int seconds, {required bool countdown}) {
    final urgent = countdown && seconds <= urgentSeconds;
    final critical = countdown && seconds <= criticalSeconds;
    Widget text = Text(
      _fmt(seconds),
      style: TextStyle(
        fontWeight: urgent ? FontWeight.w900 : FontWeight.w500,
        fontSize: urgent ? 20 : 16,
        color: urgent ? Colors.redAccent : null,
      ),
    );
    if (critical) {
      text = text.animate(onPlay: (c) => c.repeat(reverse: true)).scale(
            begin: const Offset(1, 1),
            end: const Offset(1.15, 1.15),
            duration: 450.ms,
          );
    }
    return Row(
      children: [
        Icon(countdown ? Icons.hourglass_bottom : Icons.timer_outlined,
            size: 14, color: urgent ? Colors.redAccent : Colors.white54),
        const SizedBox(width: 4),
        text,
        const SizedBox(width: 12),
      ],
    );
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
