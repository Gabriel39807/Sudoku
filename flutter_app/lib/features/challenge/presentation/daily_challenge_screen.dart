import '../../campaign/presentation/widgets/kawaii_chest.dart';
import '../../economy/application/quest_granter.dart';
import '../../rewards/application/reward_queue_provider.dart';
import '../../../shared/widgets/candy.dart';
import '../../game/presentation/widgets/game_hud.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../game/application/game_provider.dart';
import '../../game/domain/game_state.dart';
import '../../../shared/widgets/pause_dialog.dart';
import '../../game/presentation/game_screen.dart';
import '../../game/presentation/widgets/game_area_layout.dart';
import '../../game/presentation/widgets/game_cheer.dart';
import '../../game/presentation/widgets/win_celebration.dart';
import '../../settings/application/settings_provider.dart';
import '../data/daily_challenge_service.dart';
import '../data/daily_challenge_storage.dart';
import '../../game/presentation/widgets/revive_offer.dart';
import '../application/streak_provider.dart';
import '../../../shared/widgets/game_exit_dialog.dart';
import '../domain/trophy_collection.dart';
import '../../../l10n/l10n.dart';

class DailyChallengeScreen extends ConsumerStatefulWidget {
  final String? recoveryDate;
  const DailyChallengeScreen({super.key, this.recoveryDate});

  @override
  ConsumerState<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends ConsumerState<DailyChallengeScreen> {
  StreamSubscription<bool>? _gameOverSub;
  bool _loading = true;
  bool _completed = false;
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final isRecovery = widget.recoveryDate != null;

    if (!isRecovery) {
      final completed = await DailyChallengeStorage.isCompletedToday();
      if (!mounted) return;

      if (completed) {
        setState(() { _loading = false; _completed = true; });
        return;
      }

      final savedData = await DailyChallengeStorage.loadGameState();
      if (!mounted) return;

      if (savedData != null) {
        final shouldContinue = await showUnsavedGameDialog(
          context,
          difficulty: savedData['difficulty'] as String? ?? 'daily',
          modeLabel:  context.l10n.challengeDesafioDiario,
        );
        if (!mounted) return;

        if (shouldContinue == true) {
          await _startGame(restore: true, savedData: savedData);
          return;
        } else {
          await DailyChallengeStorage.clearGameState();
        }
      }
    }

    final boardData = isRecovery
        ? await DailyChallengeService.loadDailyBoardForDate(
            DateTime(
              int.parse(widget.recoveryDate!.split('-')[0]),
              int.parse(widget.recoveryDate!.split('-')[1]),
              int.parse(widget.recoveryDate!.split('-')[2]),
            ),
          )
        : await DailyChallengeService.loadDailyBoard();
    if (!mounted) return;

    await ref.read(gameProvider.notifier).initDaily(boardData);
    if (!isRecovery) {
      await DailyChallengeStorage.saveBoardId(boardData.id);
    }

    _setupGameOverListener();
    if (!mounted) return;
    setState(() { _loading = false; });
  }

  Future<void> _startGame({required bool restore, required Map<String, dynamic> savedData}) async {
    final boardData = await DailyChallengeService.loadDailyBoard();
    if (!mounted) return;

    await ref.read(gameProvider.notifier).initDaily(boardData);

    try {
       final session = GameSession.restore(
         boardId: savedData['boardId'] as String,
         difficulty: savedData['difficulty'] as String,
         initialBoard: (savedData[ 'initialBoard'] as List).cast<int>(),
         currentBoard: (savedData[ 'currentBoard'] as List).cast<int>(),
         solution: (savedData['solution'] as List).cast<int>(),
         fixedCells: Set<int>.from((savedData[ 'fixedCells'] as List).cast<int>()),
         notes: (savedData['notes'] as Map<String, dynamic>).map(
           (k, v) => MapEntry(int.parse(k), Set<int>.from((v as List).cast<int>())),
         ),
         mistakes: savedData['mistakes'] as int,
         hintsUsed: savedData[ 'hintsUsed'] as int? ?? 0,
         retries: savedData['retries'] as int? ?? 0,
         continuesUsed: savedData[ 'continuesUsed'] as int? ?? 0,
         elapsed: Duration(milliseconds: savedData['elapsed'] as int),
         paused: savedData['paused'] as bool,
         status: GameStatus.values[savedData['status'] as int],
       );
      final restored = GameState(
        session: session,
        isLoading: false,
        correctStreak: savedData[ 'correctStreak'] as int? ?? 0,
        maxCombo: savedData[ 'maxCombo'] as int? ?? 0,
        usedHints: savedData[ 'hintsUsed'] as int? ?? 0,
        remainingHints: savedData[ 'remainingHints'] as int? ?? 3,
        cellTimeMs: (savedData[ 'cellTimeMs'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(int.parse(k), v as int)),
        noteUsageCount: savedData[ 'noteUsageCount'] as int? ?? 0,
        totalMoves: savedData[ 'totalMoves'] as int? ?? 0,
        correctMoves: savedData[ 'correctMoves'] as int? ?? 0,
        advancedNotesEnabled: savedData[ 'advancedNotesEnabled'] as bool? ?? false,
        advancedNotesUnlockedForRun: savedData[ 'advancedNotesUnlockedForRun'] as bool? ?? false,
        manualNotes: savedData[ 'manualNotes'] != null
            ? (savedData[ 'manualNotes'] as Map<String, dynamic>).map(
                (k, v) => MapEntry(int.parse(k), Set<int>.from((v as List).cast<int>())),
              )
            : null,
        completedWithAutocomplete: savedData[ 'completedWithAutocomplete'] as bool? ?? false,
        autoCompleteUsed: savedData[ 'autoCompleteUsed'] as int? ?? 0,
      );
      await ref.read(gameProvider.notifier).restoreGame(restored.withBoosters(savedData));
    } catch (_) {
      // if restore fails, already have fresh board from initDaily
    }

    _setupGameOverListener();
    if (!mounted) return;
    setState(() { _loading = false; });
  }

  void _setupGameOverListener() {
    _gameOverSub?.cancel();
    _gameOverSub = ref.read(gameProvider.notifier).gameOverEvent.listen((won) async {
      if (!mounted) return;
      if (won) {
        ref.read(rewardGateProvider.notifier).hold();
        unawaited(QuestGranter.noteWin(DateTime.now()));
        final isRecovery = widget.recoveryDate != null;
        if (isRecovery) {
          final recoveryDate = DateTime.parse(widget.recoveryDate!);
          TrophyCollection.markDate(recoveryDate);
        } else {
          DailyChallengeStorage.markCompleted();
          TrophyCollection.markDate(DateTime.now());
          await ref.read(streakProvider.notifier).onDailyWin();
        }
        if (!mounted) return;
        await celebrateWin(context);
        if (!mounted) return;
        context.pushReplacement('/victory', extra: 'daily');
      } else {
        await offerRevive(context, ref);
      }
    });
  }

  @override
  void dispose() {
    _gameOverSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(context.l10n.challengeCargandoDesafioDiario,
                  style: TextStyle(color: Colors.white54, fontSize: 14)),
            ],
          ),
        ),
      );
    }

    if (_completed) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.pop()),
          title: Text(context.l10n.challengeDesafioDiario,
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
          centerTitle: true,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: CandyPanel(
                accent: CandyColors.gold,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: double.infinity, child: Center(child: KawaiiChest(color: CandyColors.gold, size: 150))),
                    const SizedBox(height: 16),
                    FittedBox(child: CandyBanner(context.l10n.challengeDesafioCompletado, color: CandyColors.pink, fontSize: 24)),
                    const SizedBox(height: 14),
                    Text(context.l10n.challengeMananaTeEsperaUn,
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.white)),
                    const SizedBox(height: 22),
                    CandyButton(
                      label: context.l10n.challengeVolverAlMenu,
                      icon: Icons.home_rounded,
                      color: CandyColors.green,
                      height: 56,
                      expand: true,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: _exiting,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !mounted || _exiting) return;
        _handleExit(context);
      },
      child: _DailyGameContent(onExit: () => _handleExit(context)),
    );
  }

  Future<void> _handleExit(BuildContext context) async {
    final action = await showGameExitDialog(context, ref, 'daily', modeLabel:  context.l10n.challengeDesafioDiario);
    if (action == null || !mounted) return;
    await Future.microtask(() {});
    if (!mounted) return;
    switch (action) {
      case GameExitAction.save:
        ref.read(gameProvider.notifier).abandonGame();
        _exitAndPop();
      case GameExitAction.abandon:
        await DailyChallengeStorage.clearGameState();
        ref.read(gameProvider.notifier).abandonGame();
        _exitAndPop();
      case GameExitAction.cancel:
        break;
    }
  }

  void _exitAndPop() {
    if (!mounted) return;
    setState(() => _exiting = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }
}

// ── Daily Game Body ──────────────────────────────────────────────────────────

class _DailyGameContent extends ConsumerStatefulWidget {
  final VoidCallback onExit;
  const _DailyGameContent({required this.onExit});

  @override
  ConsumerState<_DailyGameContent> createState() => _DailyGameContentState();
}

class _DailyGameContentState extends ConsumerState<_DailyGameContent> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);

     ref.listen<GameState>(gameProvider, (prev, next) {
       if (next.session == null || next.status != GameStatus.playing) return;
       DailyChallengeStorage.saveGameState({
         'boardId': next.session!.boardId,
         'difficulty': next.session!.difficulty,
         'initialBoard': next.session!.initialBoard,
         'currentBoard': next.session!.currentBoard,
         'solution': next.session!.solution,
         'fixedCells': next.session!.fixedCells.toList(),
         'notes': next.session!.notes.map((k, v) => MapEntry(k.toString(), v.toList())),
         'mistakes': next.session!.mistakes,
         'retries': next.session!.retries,
         'continuesUsed': next.session!.continuesUsed,
         'elapsed': next.session!.elapsed.inMilliseconds,
         'paused': next.session!.paused,
         'status': next.session!.status.index,
         ...next.boosters,
         'correctStreak': next.correctStreak,
         'maxCombo': next.maxCombo,
         'hintsUsed': next.usedHints,
         'remainingHints': next.remainingHints,
         'cellTimeMs': next.cellTimeMs.map((k, v) => MapEntry(k.toString(), v)),
         'noteUsageCount': next.noteUsageCount,
         'totalMoves': next.totalMoves,
         'correctMoves': next.correctMoves,
         'advancedNotesEnabled': next.advancedNotesEnabled,
         'advancedNotesUnlockedForRun': next.advancedNotesUnlockedForRun,
         'manualNotes': next.manualNotes?.map((k, v) => MapEntry(k.toString(), v.toList())),
         'completedWithAutocomplete': next.completedWithAutocomplete,
         'autoCompleteUsed': next.autoCompleteUsed,
       });
     });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: GameAreaLayout.maxContentWidth(context),
            ),
            child: state.isLoading || state.session == null
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      Column(
                        children: [
                          Expanded(
                            child: GameAreaLayout(
                              header: GameCheer(
                                child: GameScoreboard(
                                header: _DailyHeader(
                                  state: state,
                                  onExit: widget.onExit,
                                ),
                                stats: SessionStatsBarWidget(
                                  stats: state.sessionStats,
                                  mode: settings.assistMode,
                                ),
                              ),
                              ),
                              board: const BoardAreaWidget(),
                              controls: ControlsAreaWidget(
                                showAutoComplete: false,
                                onAutoComplete: () => ref
                                    .read(gameProvider.notifier)
                                    .autoComplete(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (state.isPaused)
                        PauseOverlayWidget(
                          difficulty: 'daily',
                          onRestart: () => _restartDaily(context, ref),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _restartDaily(BuildContext context, WidgetRef ref) async {
    final boardData = await DailyChallengeService.loadDailyBoard();
    if (!context.mounted) return;
    await DailyChallengeStorage.clearGameState();
    await ref.read(gameProvider.notifier).initDaily(boardData);
  }
}

class _DailyHeader extends StatelessWidget {
  final GameState state;
  final VoidCallback onExit;

  const _DailyHeader({required this.state, required this.onExit});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
    final diff = DailyChallengeService.currentDifficulty?.toUpperCase() ?? '???';
    final boardId = DailyChallengeService.currentBoardId ?? '';

    return GameHud(
      eyebrow:  context.l10n.challengeDesafioDiario,
      title: difficultyLabel(diff),
      caption: '$dateStr · $boardId',
      color: CandyColors.blue,
      clock: GameClock(text: _fmtTime(state.elapsedSeconds)),
      onExit: onExit,
    );
  }

  String _fmtTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
          '${m.toString().padLeft(2, '0')}:'
          '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
