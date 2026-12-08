import '../../rewards/presentation/reward_overlay_widget.dart';
import '../../rewards/application/reward_queue_provider.dart';
import '../../menu/presentation/widgets/sunburst.dart';
import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/candy_kitty.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../application/game_provider.dart';
import '../domain/game_state.dart';
import '../domain/game_session_context.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/player_level.dart';
import '../../progression/domain/xp_calculator.dart';
import '../../campaign/domain/campaign_level.dart';
import 'widgets/game_hud.dart';
import 'widgets/reward_summary_card.dart';
import '../../../l10n/l10n.dart';

class VictoryScreen extends ConsumerWidget {
  final String difficulty;

  const VictoryScreen({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final playerLevel = ref.watch(playerLevelProvider);
    final isAutocomplete = state.completedWithAutocomplete;

    final victoryType = _victoryType(state);
    final accentColor = _accentColor(victoryType);

    // Use actual earned XP (with daily/first-win bonuses) from the notifier
    final earnedXp = ref.read(gameProvider.notifier).lastEarnedXp;
    final xpResult = XpCalculator.compute(state);
    final notifier = ref.read(gameProvider.notifier);
    final reward = notifier.lastReward;
    // Campaign levels pay from their own table (see the campaign complete card).
    final showRewards = reward != null && notifier.currentContext?.mode != GameMode.campaign;

    // Leaving with the system back button must not swallow the rewards.
    final gate = ref.read(rewardGateProvider.notifier);
    return PopScope(
      // A pop can run while the navigator is building, where providers may not
      // change: the release waits for it to finish.
      onPopInvokedWithResult: (_, _) => Future(gate.release),
      child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _HeaderHero(
                    victoryType: victoryType,
                    accentColor: accentColor,
                    isAutocomplete: isAutocomplete,
                    xpResult: xpResult,
                    earnedXp: earnedXp,
                    assistXp: reward?.assistXp ?? 0,
                  ).animate().fade(duration: 600.ms).scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOut),

                  const SizedBox(height: 24),

                  if (showRewards) ...[
                    RewardSummaryCard(
                      reward: reward,
                      levelUps: notifier.lastLevelUps,
                      missions: notifier.lastCompletedMissions,
                      perfectStreak: notifier.lastPerfectStreak,
                      accentColor: accentColor,
                    ).animate().fade(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1),
                    const SizedBox(height: 20),
                  ],

                  _XpBar(
                    playerLevel: playerLevel,
                    xpResult: xpResult,
                    accentColor: accentColor,
                    earnedXp: earnedXp,
                  ).animate().fade(delay: 200.ms, duration: 400.ms).slideX(begin: 0.1),

                  const SizedBox(height: 20),

                  _StatsGrid(state: state).animate().fade(delay: 400.ms, duration: 400.ms),

                  const SizedBox(height: 20),

                  _HeatmapSummary(
                    cellTimeMs: state.cellTimeMs,
                    session: state.session,
                    accentColor: accentColor,
                  ).animate().fade(delay: 600.ms, duration: 400.ms),

                  const SizedBox(height: 28),

                  _ActionButtons(difficulty: difficulty).animate().fade(delay: 800.ms, duration: 400.ms).slideY(begin: 0.2),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  String _victoryType(GameState state) {
    if (state.completedWithAutocomplete) return 'autocomplete';
    if (state.errors == 0 && state.usedHints == 0) return 'perfect';
    if (state.usedHints > 0) return 'hint';
    if (state.errors > 0) return 'fails';
    return 'victory';
  }

  Color _accentColor(String type) {
    switch (type) {
      case 'perfect': return const Color(0xFFD7B45A);
      case 'hint': return Colors.blueAccent;
      case 'fails': return Colors.orangeAccent;
      case 'autocomplete': return Colors.lightBlueAccent;
      default: return Colors.greenAccent;
    }
  }
}

// ── Header Hero ─────────────────────────────────────────────────────────────

class _HeaderHero extends StatelessWidget {
  final String victoryType;
  final Color accentColor;
  final bool isAutocomplete;
  final XpResult xpResult;
  final int earnedXp;
  final int assistXp;

  const _HeaderHero({this.assistXp = 0, required this.victoryType, required this.accentColor, required this.isAutocomplete, required this.xpResult, required this.earnedXp});

  @override
  Widget build(BuildContext context) {
    final title = switch (victoryType) {
      'perfect' => context.l10n.gameVictoriaPerfecta,
      'hint' => context.l10n.gameVictoria,
      'fails' => context.l10n.gameSuperado,
      'autocomplete' => context.l10n.gameCompletado,
      _ => context.l10n.gameVictoria,
    };

    final subtitle = switch (victoryType) {
      'perfect' => context.l10n.gameSinErroresSinPistas,
      'hint' => context.l10n.gameCompletadoConPistas,
      'fails' => context.l10n.gameLoLograsteAPesar,
      'autocomplete' => context.l10n.gameCompletadoConAutoComplete,
      _ => context.l10n.gameSudokuResuelto,
    };

    return SizedBox(
      width: double.infinity,
      child: CandyPanel(
      accent: accentColor,
      radius: 28,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Sunburst(
              size: 110,
              color: accentColor.withValues(alpha: 0.55),
              child: const CandyKitty(mood: KittyMood.cheer, size: 104)
                  .animate()
                  .scale(begin: const Offset(0.2, 0.2), duration: 700.ms, curve: Curves.elasticOut),
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(title, color: CandyColors.pink, fontSize: 28)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.white)),
          const SizedBox(height: 20),
          // XP breakdown
          _XpBreakdown(xpResult: xpResult, accentColor: accentColor, earnedXp: earnedXp, assistXp: assistXp),
        ],
      ),
      ),
    );
  }
}

// ── XP Breakdown ─────────────────────────────────────────────────────────────

class _XpBreakdown extends StatelessWidget {
  final XpResult xpResult;
  final Color accentColor;
  final int earnedXp;
  final int assistXp;

  const _XpBreakdown({required this.assistXp, required this.xpResult, required this.accentColor, required this.earnedXp});

  @override
  Widget build(BuildContext context) {
    final isDaily = xpResult.difficulty == 'daily';
    final bonusDiff = earnedXp - assistXp - xpResult.total;
    final hasBonus = bonusDiff != 0;

    final items = <_BreakdownLine>[
      _BreakdownLine( context.l10n.gameBase(difficultyLabel(xpResult.difficulty).toUpperCase()), '', xpResult.base),
    ];

    for (final modifier in xpResult.modifiers) {
      final percent = (modifier.value * 100).round();
      items.add(_BreakdownLine(
        _modifierLabel(modifier.kind),
        percent >= 0 ? '+$percent%' : '$percent%',
        modifier.amountFor(xpResult.base),
      ));
    }

    if (isDaily && hasBonus) {
      items.add(_BreakdownLine( context.l10n.gameBonusDiario, '+20%', bonusDiff));
    } else if (hasBonus) {
      items.add(_BreakdownLine( context.l10n.gameT1erVictoriaDelDia, '+30%', bonusDiff));
    }

    if (assistXp > 0) {
      items.add(_BreakdownLine( context.l10n.gameBonusPorModo, '', assistXp));
    }

    items.add(_BreakdownLine('', '', 0, isDivider: true));
    items.add(_BreakdownLine(
       context.l10n.gameTotalXp,
      '',
      earnedXp,
      isTotal: true,
      accentColor: accentColor,
    ));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items.map((line) => _buildLine(line)).toList(),
    );
  }

  String _modifierLabel(XpModifierKind kind) => switch (kind) {
        XpModifierKind.clean => currentL10n.gameSinErroresNiPistas,
        XpModifierKind.underTarget => currentL10n.gameDentroDelTiempoObjetivo,
        XpModifierKind.fastFinish => currentL10n.gameVelocidad,
        XpModifierKind.combo => currentL10n.gameCombo,
        XpModifierKind.hints => currentL10n.sharedPistas,
        XpModifierKind.errors => currentL10n.campaignErrores,
        XpModifierKind.autoComplete => currentL10n.gameAutoComplete,
      };

  Widget _buildLine(_BreakdownLine line) {
    if (line.isDivider) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Divider(color: Colors.white12, height: 1),
      );
    }

    final color = line.isTotal
        ? line.accentColor ?? Colors.white
        : line.amount >= 0
            ? Colors.white70
            : Colors.redAccent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(line.label, style: TextStyle(fontSize: 12, color: color, fontWeight: line.isTotal ? FontWeight.bold : FontWeight.normal)),
          if (line.tag.isNotEmpty)
            Text('  ${line.tag}',
                style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.5))),
          const Spacer(),
          Text(
            line.amount >= 0 ? '+${line.amount} XP' : '${line.amount} XP',
            style: TextStyle(fontSize: 13, color: color, fontWeight: line.isTotal ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}

class _BreakdownLine {
  final String label;
  final String tag;
  final int amount;
  final bool isDivider;
  final bool isTotal;
  final Color? accentColor;

  const _BreakdownLine(this.label, this.tag, this.amount,
      {this.isDivider = false, this.isTotal = false, this.accentColor});
}

// ── XP Bar ─────────────────────────────────────────────────────────────────

class _XpBar extends StatelessWidget {
  final PlayerLevel playerLevel;
  final XpResult xpResult;
  final Color accentColor;
  final int earnedXp;

  const _XpBar({required this.playerLevel, required this.xpResult, required this.accentColor, required this.earnedXp});

  @override
  Widget build(BuildContext context) {
    return CandyPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.gameNivel(playerLevel.level),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2)),
                  Text(playerLevel.title,
                      style: TextStyle(fontSize: 11, color: accentColor.withValues(alpha: 0.7))),
                ],
              ),
              Text(context.l10n.gameXp(earnedXp),
                  style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: playerLevel.progress),
            duration: const Duration(milliseconds: 800),
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 12,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(context.l10n.gameXp2(playerLevel.currentXp, playerLevel.xpForNext),
              style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ],
      ),
    );
  }
}

// ── Stats Grid ──────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  final GameState state;
  const _StatsGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final accuracy =
        state.totalMoves == 0 ? 1.0 : state.correctMoves / state.totalMoves;
    final board = state.session?.currentBoard ?? const <int>[];
    final filled = board.where((v) => v != 0).length;
    // The speed is the player's: the givens were already on the board.
    final givens = state.session?.fixedCells.length ?? 0;
    final avgSpeed = state.elapsedSeconds == 0 ? 0.0 : (filled - givens) / state.elapsedSeconds;

    return CandyPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.gameResultado,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 12),
          _statRow( context.l10n.statsTiempoTotal, _fmtTime(state.elapsedSeconds)),
          _statRow( context.l10n.gamePrecision, '${(accuracy * 100).toStringAsFixed(1)}%'),
          _statRow( context.l10n.campaignErrores, '${state.errors}'),
          _statRow( context.l10n.statsPistasUsadas, '${state.usedHints}'),
          _statRow( context.l10n.gameRachaMaxima, '${state.maxCombo}'),
          _statRow( context.l10n.gameAutoComplete, state.completedWithAutocomplete ? context.l10n.gameSi : context.l10n.gameNo),
          _statRow( context.l10n.gameCeldasCompletadas, '${filled - givens}'),
          _statRow( context.l10n.gameVelocidadPromedio,  context.l10n.gameCeldasS(avgSpeed.toStringAsFixed(2))),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.white70)),
          Text(value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _fmtTime(int seconds) {
    if (seconds <= 0) return '-';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return '${h}h ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }
}

// ── Board Dimension-Aware Heatmap Summary ─────────────────────────────────────

class BoardDimensionAwareHeatmap extends StatelessWidget {
  final Map<int, int> cellTimeMs;
  final dynamic session;
  final Color accentColor;

  const BoardDimensionAwareHeatmap(
      {required this.cellTimeMs, required this.session, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    if (cellTimeMs.isEmpty) return const SizedBox.shrink();

    final config = session?.config;
    final boardSize = config?.boardSize ?? 9;
    final totalCells = boardSize * boardSize;

    if (totalCells <= 0 || totalCells > 81) {
      return const SizedBox.shrink();
    }

    final maxTime = cellTimeMs.values.reduce((a, b) => a > b ? a : b);
    final errorIndices = <int>{};
    if (session != null) {
      for (var i = 0; i < totalCells; i++) {
        if (i < session.currentBoard.length &&
            session.currentBoard[i] != 0 &&
            i < session.solution.length &&
            session.currentBoard[i] != session.solution[i]) {
          errorIndices.add(i);
        }
      }
    }

    return CandyPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.gameHeatmap,
                  style:
                      TextStyle(fontSize: 12, letterSpacing: 2, color: accentColor)),
              const Spacer(),
              _legendDot(Colors.greenAccent,  context.l10n.gameRapido),
              const SizedBox(width: 8),
              _legendDot(Colors.orangeAccent,  context.l10n.gameLento),
              const SizedBox(width: 8),
              _legendDot(Colors.redAccent,  context.l10n.gameError),
            ],
          ),
          const SizedBox(height: 12),
          // A small map: at full width it took more than a screen on a tablet.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: GridView.count(
            crossAxisCount: boardSize,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            childAspectRatio: 1,
            children: List.generate(totalCells, (i) {
              final timeMs = cellTimeMs[i] ?? 0;
              final hasError = errorIndices.contains(i);
              final intensity = maxTime > 0 ? timeMs / maxTime : 0.0;

              Color color;
              if (hasError) {
                color = Colors.redAccent.withValues(alpha: 0.4);
              } else if (intensity > 0.7) {
                color = Colors.orangeAccent.withValues(alpha: intensity * 0.5);
              } else if (intensity > 0.3) {
                color = Colors.amber.withValues(alpha: intensity * 0.4);
              } else {
                color =
                    Colors.greenAccent.withValues(alpha: 0.1 + intensity * 0.3);
              }

              return Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  border: hasError
                      ? Border.all(color: Colors.redAccent.withValues(alpha: 0.6))
                      : null,
                ),
              );
            }),
          ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.white54)),
      ],
    );
  }
}

// ── Old Heatmap — now delegates to BoardDimensionAwareHeatmap ─────────────────

class _HeatmapSummary extends StatelessWidget {
  final Map<int, int> cellTimeMs;
  final dynamic session;
  final Color accentColor;

  const _HeatmapSummary(
      {required this.cellTimeMs, required this.session, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return BoardDimensionAwareHeatmap(
      cellTimeMs: cellTimeMs,
      session: session,
      accentColor: accentColor,
    );
  }
}

// ── Action Buttons ─────────────────────────────────────────────────────────

class _ActionButtons extends ConsumerWidget {
  final String difficulty;
  const _ActionButtons({required this.difficulty});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameProvider.notifier);
    final ctx = notifier.currentContext;
    final isCampaign = ctx?.mode == GameMode.campaign;
    final isDaily = ctx?.mode == GameMode.daily;
    final isCampaignOrDaily = isCampaign || isDaily;

    if (isDaily) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: CandyButton(
          label: context.l10n.menuContinuar,
          icon: Icons.emoji_events,
          color: CandyColors.green,
          height: 60,
          expand: true,
          onPressed: () async {
            await showHeldRewards(context, ref);
            if (context.mounted) context.go('/');
          },
        ),
      );
    }

    Future<void> replay() async {
      await showHeldRewards(context, ref);
      if (!context.mounted) return;
      await Future.microtask(() {});
      if (!context.mounted) return;
      notifier.restartCurrentBoard();
      if (isCampaign) {
        final level = ctx!.progress!;
        final variant = CampaignStage.fromLevel(level).variant.name;
        context.pushReplacement('/campaign-game', extra: {'level': level, 'variant': variant});
      } else {
        context.pushReplacement('/game', extra: difficulty);
      }
    }

    Future<void> next() async {
      await showHeldRewards(context, ref);
      if (!context.mounted) return;
      await Future.microtask(() {});
      if (!context.mounted) return;
      context.pushReplacement('/game', extra: difficulty);
    }

    Future<void> home() async {
      await showHeldRewards(context, ref);
      if (!context.mounted) return;
      await Future.microtask(() {});
      if (!context.mounted) return;
      context.go('/');
    }

    Widget button(String label, IconData icon, Color color, VoidCallback onPressed) => Expanded(
          child: CandyButton(
            label: label,
            icon: icon,
            color: color,
            height: 56,
            fontSize: 15,
            expand: true,
            onPressed: onPressed,
          ),
        );

    return Row(
      children: [
        button( context.l10n.gameReplay, Icons.replay, CandyColors.blue, replay),
        if (!isCampaignOrDaily) ...[
          const SizedBox(width: 10),
          button( context.l10n.campaignSiguiente, Icons.skip_next, CandyColors.green, next),
        ],
        const SizedBox(width: 10),
        button(isCampaign ? context.l10n.statsCampana : context.l10n.gameMenu, Icons.menu, CandyColors.purple, home),
      ],
    );
  }
}
