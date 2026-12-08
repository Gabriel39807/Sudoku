import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/game/application/game_provider.dart';
import '../../features/game/domain/session_stats.dart';
import 'candy.dart';
import '../../l10n/l10n.dart';

class PauseOverlayWidget extends ConsumerWidget {
  final String difficulty;
  final VoidCallback? onRestart;
  final VoidCallback? onExit;

  const PauseOverlayWidget({super.key, required this.difficulty, this.onRestart, this.onExit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final stats = state.sessionStats;

    return Positioned.fill(
      child: Container(
        color: const Color(0xD92A1466),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CandyBanner(context.l10n.gamePausa, color: CandyColors.orange, fontSize: 30)
                      .animate().fade(duration: 300.ms).scale(curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  CandyPanel(
                    accent: CandyColors.pink,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PauseStats(stats: stats),
                        const SizedBox(height: 20),
                        CandyButton(
                          label: context.l10n.menuContinuar,
                          icon: Icons.play_arrow_rounded,
                          expand: true,
                          height: 58,
                          onPressed: () => ref.read(gameProvider.notifier).togglePause(),
                        ),
                        const SizedBox(height: 12),
                        CandyButton(
                          label: context.l10n.sharedReiniciar,
                          icon: Icons.refresh,
                          color: CandyColors.orange,
                          expand: true,
                          onPressed: onRestart ??
                              (() => ref.read(gameProvider.notifier).restartCurrentBoard()),
                        ),
                        const SizedBox(height: 12),
                        CandyButton(
                          label: context.l10n.sharedSalir,
                          icon: Icons.exit_to_app,
                          color: CandyColors.red,
                          expand: true,
                          onPressed: onExit,
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 100.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PauseStats extends StatelessWidget {
  final SessionStats stats;
  const _PauseStats({required this.stats});

  @override
  Widget build(BuildContext context) {
    final h = stats.elapsedSeconds ~/ 3600;
    final m = (stats.elapsedSeconds % 3600) ~/ 60;
    final s = stats.elapsedSeconds % 60;
    final timeStr = h > 0
        ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
        : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    Widget stat(String label, String value, Color color) => Container(
          width: 92,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
          ),
          child: _SmallStat(label: label, value: value),
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        stat( context.l10n.campaignTiempo, timeStr, CandyColors.blue),
        stat( context.l10n.campaignErrores, '${stats.errors}', CandyColors.red),
        stat( context.l10n.sharedPistas, '${stats.remainingHints}', CandyColors.orange),
        stat( context.l10n.challengeCompletado, '${stats.completionPercent.toStringAsFixed(0)}%', CandyColors.green),
        stat( context.l10n.sharedRacha, 'x${stats.currentCombo}', CandyColors.purple),
      ],
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String label;
  final String value;
  const _SmallStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, shadows: candyTextShadow)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}
