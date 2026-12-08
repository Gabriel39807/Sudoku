import '../../../core/audio/audio_catalog.dart';
import '../../../l10n/catalog/catalog.dart';
import 'dart:async';
import 'dart:math' as dart_math;
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../economy/domain/look_unlocks.dart';
import '../../economy/domain/consumable_type.dart';
import '../../campaign/domain/campaign_star_rules.dart';
import '../domain/game_state.dart';
import '../domain/game_session_context.dart';
import '../domain/note_helpers.dart';
import '../data/board_repository.dart';
import '../data/game_autosave.dart';
import '../../hint/data/hint_service.dart';
import '../../settings/domain/settings_model.dart';
import '../../settings/application/settings_provider.dart';
import '../../stats/application/stats_provider.dart';
import '../../stats/data/stats_service.dart';
import '../../stats/data/stats_storage.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/achievement.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/daily_mission.dart';
import '../../progression/domain/level_up_grant.dart';
import '../../progression/data/progression_storage.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../rewards/application/reward_queue_provider.dart';
import '../../stats/domain/game_result.dart';
import '../data/save/global_saved_game.dart';
import '../../../shared/rarity.dart';
import '../../../shared/vibration_helper.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/application/daily_streak_bonus_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../economy/domain/game_reward_calculator.dart';
import '../../campaign/domain/sudoku_variant.dart';
import '../../campaign/domain/adventure_content.dart';
import '../../campaign/domain/campaign_level.dart';
import '../../campaign/domain/campaign_level_rules.dart';
import '../../campaign/application/campaign_provider.dart';
import '../../campaign/application/adventure_provider.dart';
import '../../campaign/data/campaign_autosave.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/audio/audio_events.dart';

class GameNotifier extends Notifier<GameState> {
  Timer? _timer;
  GameSessionContext? _currentContext;
  int _campaignLevel = 0;
  SudokuVariant? _campaignVariant;
  int _overlayPauseCount = 0;
  int _lastEarnedXp = 0;
  GameReward? _lastReward;
  CampaignResult? _lastCampaignResult;
  PerfectStreakResult? _lastPerfectStreak;
  List<LevelUpGrant> _lastLevelUps = [];
  List<DailyMission> _lastCompletedMissions = [];

  GameSessionContext? get currentContext => _currentContext;
  int get lastEarnedXp => _lastEarnedXp;

  /// What the last won game paid (gems, tokens and XP), or null before a win.
  GameReward? get lastReward => _lastReward;

  /// What the last won campaign level did (stars of that play, what it paid,
  /// the best result), or null when the last win was not a campaign level.
  CampaignResult? get lastCampaignResult => _lastCampaignResult;

  /// What the last won normal or daily game did to the perfect-win streak, or
  /// null when it was a campaign level (the campaign does not feed that streak).
  PerfectStreakResult? get lastPerfectStreak => _lastPerfectStreak;

  /// Levels gained by the last won game (its XP and the missions it completed),
  /// each with what it paid.
  List<LevelUpGrant> get lastLevelUps => List.unmodifiable(_lastLevelUps);

  /// Daily missions the last won game completed (already paid).
  List<DailyMission> get lastCompletedMissions => List.unmodifiable(_lastCompletedMissions);
  int get campaignLevel => _campaignLevel;
  SudokuVariant? get campaignVariant => _campaignVariant;

  void pauseTimer() { _timer?.cancel(); }

  void resumeTimer() {
    final session = state.session;
    if (session == null || session.status != GameStatus.playing) return;
    if (_overlayPauseCount > 0) return;
    _startTimer();
  }

  void onOverlayOpen() {
    if (_overlayPauseCount == 0) pauseTimer();
    _overlayPauseCount++;
    onOverlayOpenHook?.call();
  }

  void onOverlayClose() {
    if (_overlayPauseCount == 0) return;
    _overlayPauseCount--;
    if (_overlayPauseCount == 0) resumeTimer();
    onOverlayCloseHook?.call();
  }

  VoidCallback? onOverlayOpenHook;
  VoidCallback? onOverlayCloseHook;

  final _rowCompleted = StreamController<int>.broadcast();
  final _colCompleted = StreamController<int>.broadcast();
  final _blockCompleted = StreamController<int>.broadcast();
  final _digitCompleted = StreamController<int>.broadcast();
  final _comboEvent = StreamController<int>.broadcast();
  final _levelUpEvent = StreamController<int>.broadcast();
  final _achievementEvent = StreamController<String>.broadcast();
  final _backgroundUnlockEvent = StreamController<String>.broadcast();
  final _gameOverEvent = StreamController<bool>.broadcast();
  final _levelRewardEvent = StreamController<String>.broadcast();

  Stream<int> get rowCompleted => _rowCompleted.stream;
  Stream<int> get colCompleted => _colCompleted.stream;
  Stream<int> get blockCompleted => _blockCompleted.stream;
  Stream<int> get digitCompleted => _digitCompleted.stream;
  Stream<int> get comboEvent => _comboEvent.stream;
  Stream<int> get levelUpEvent => _levelUpEvent.stream;
  Stream<String> get achievementEvent => _achievementEvent.stream;
  Stream<String> get backgroundUnlockEvent => _backgroundUnlockEvent.stream;
  Stream<bool> get gameOverEvent => _gameOverEvent.stream;
  Stream<String> get levelRewardEvent => _levelRewardEvent.stream;

  @override
  GameState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _rowCompleted.close(); _colCompleted.close(); _blockCompleted.close();
      _digitCompleted.close(); _comboEvent.close(); _levelUpEvent.close();
      _achievementEvent.close(); _backgroundUnlockEvent.close(); _gameOverEvent.close(); _levelRewardEvent.close();
    });
    return const GameState(isLoading: false);
  }

  bool get _isClassic => _mode == AssistMode.classic;
  bool get _isExpert => _mode == AssistMode.expert;
  bool get _isExtreme => _mode == AssistMode.extreme;
  bool get _isCampaignContext => _currentContext?.mode == GameMode.campaign;
  bool get _isDailyContext => _currentContext?.mode == GameMode.daily;

  AssistMode get _mode => ref.read(settingsProvider).assistMode;

  /// The mode the game is paid by: the least demanding one used so far (the
  /// enum goes from classic to extreme).
  AssistMode get _lowestMode {
    final used = state.rewardMode;
    return used == null || _mode.index < used.index ? _mode : used;
  }

  void _noteAssistMode() => state = state.copyWith(rewardMode: _lowestMode);

  /// Limits of the campaign level being played (null outside the campaign).
  /// Derived from the level number, so a restored game gets them again.
  CampaignLevelRules? get _levelRules =>
      _isCampaignContext ? CampaignLevelRules.forLevel(_campaignLevel) : null;

  /// Mistakes after which the game is lost.
  int get _maxMistakes {
    final rules = _levelRules;
    if (rules != null) return rules.maxMistakes ?? 999;
    if (_isExtreme) return 1;
    if (_isClassic) return 999;
    return 3;
  }

  bool get _canUseHints {
    final rules = _levelRules;
    if (rules != null) return rules.allowHints;
    if (_isExpert || _isExtreme) return false;
    return true;
  }

  bool get _canPause {
    final rules = _levelRules;
    if (rules != null) return rules.allowPause;
    return !_isExtreme;
  }

  bool get _canUseNotes => _levelRules?.allowNotes ?? true;
  bool get _canUseAdvancedNotes => _levelRules?.allowAdvancedNotes ?? true;

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<void> init(String difficulty) async {
    final diff = difficulty.toLowerCase();
    _timer?.cancel();
    _overlayPauseCount = 0;
    _currentContext = null;
    _campaignLevel = 0;
    state = const GameState(isLoading: true);

    try {
      final boardData = await BoardRepository.loadRandomBoard(diff);
      final session = GameSession.create(
        boardId: boardData.id,
        difficulty: diff,
        puzzleFlat: boardData.puzzleFlat,
        solutionFlat: boardData.solutionFlat,
      );
      _currentContext = GameSessionContext(
        mode: GameMode.normal,
        difficulty: diff,
        boardId: boardData.id,
        dataset: diff,
        origin: 'GameScreen',
      );
      final maxHints = _canUseHints ? HintService.maxHintsFor(diff) : 0;
      state = GameState(
        session: session,
        isLoading: false,
        remainingHints: maxHints,
        advancedNotesEnabled: false,
        completedDigits: _computeCompletedDigits(session),
      );
      await HintService.resetCurrentGame();
      await StatsService.onGameStart(diff);
      await _reloadStats();
      await GameAutosave.clear();
      _startTimer();
    } catch (e, st) {
      dev.log('[GameProvider] init ERROR for "$diff": $e\n$st');
      _currentContext = null;
      state = GameState(isLoading: false, errorMessage: 'Error loading board for $diff.');
    }
  }

  /// Starts a campaign level. With [deferStart] the clock does not run until
  /// [resumeTimer] is called (the boss intro is shown first).
  Future<void> initCampaign(int level, SudokuVariant variant, {bool deferStart = false}) async {
    _timer?.cancel();
    _overlayPauseCount = 0;
    _currentContext = null;
    _campaignLevel = level;
    _campaignVariant = variant;
    state = const GameState(isLoading: true);
    await CampaignAutosave.clear();

    try {
      final boardData = await BoardRepository.loadCampaignBoard(
        BoardRepository.campaignStageForLevel(level),
        BoardRepository.levelIndexInStage(level),
      );
      final session = GameSession.create(
        boardId: boardData.id,
        difficulty: 'campaign_$level',
        config: variant.config,
        puzzleFlat: boardData.puzzleFlat,
        solutionFlat: boardData.solutionFlat,
      );
      final stageIdx = CampaignStage.fromLevel(level).datasetStage;
      _currentContext = GameSessionContext(
        mode: GameMode.campaign,
        difficulty: 'campaign_$level',
        boardId: boardData.id,
        dataset: 'campaign_stage_$stageIdx',
        origin: 'CampaignGameScreen',
        progress: level,
      );
      final maxHints = _canUseHints ? EconomyConfig.campaignFreeHints : 0;
      state = GameState(
        session: session,
        isLoading: false,
        remainingHints: maxHints,
        advancedNotesEnabled: false,
        completedDigits: _computeCompletedDigits(session),
        rules: CampaignLevelRules.forLevel(level),
      );
      await GameAutosave.clear();
      await StatsService.onGameStart('campaign_$level');
      if (!deferStart) _startTimer();
    } catch (e, st) {
      dev.log('[GameProvider] initCampaign ERROR: $e\n$st');
      _currentContext = null;
      state = GameState(isLoading: false, errorMessage: 'Error loading campaign level $level.');
    }
  }

  Future<void> restoreCampaign() async {
    _timer?.cancel();
    _overlayPauseCount = 0;
    _currentContext = null;
    state = const GameState(isLoading: true);

    try {
      final restored = await CampaignAutosave.restore();
      if (restored == null) {
        state = GameState(isLoading: false, errorMessage: 'No hay ninguna partida guardada.');
        return;
      }
      _campaignLevel = restored.level;
      _campaignVariant = restored.variant;
      final level = restored.level;

      final stageIdx = CampaignStage.fromLevel(level).datasetStage;
      _currentContext = GameSessionContext(
        mode: GameMode.campaign,
        difficulty: 'campaign_$level',
        boardId: restored.state.session!.boardId,
        dataset: 'campaign_stage_$stageIdx',
        origin: 'CampaignGameScreen',
        progress: level,
      );
      // Saves of unlimited hints (-1) get the free ones of today.
      final saved = restored.state.remainingHints;
      final maxHints = !_canUseHints ? 0 : (saved < 0 ? EconomyConfig.campaignFreeHints : saved);
      state = restored.state.copyWith(
        // Not saved: without it the keypad offers digits already complete.
        completedDigits: _computeCompletedDigits(restored.state.session!),
        isLoading: false,
        remainingHints: maxHints,
        advancedNotesEnabled: false,
        rules: CampaignLevelRules.forLevel(level),
      );
      _startTimer();
    } catch (e, st) {
      dev.log('[GameProvider] restoreCampaign ERROR: $e\n$st');
      _currentContext = null;
      state = GameState(isLoading: false, errorMessage: tr('No se pudo recuperar la partida guardada.'));
    }
  }

  Future<void> initDaily(BoardData boardData) async {
    _timer?.cancel();
    _overlayPauseCount = 0;
    _currentContext = null;
    state = const GameState(isLoading: true);

    try {
      final session = GameSession.create(
        boardId: boardData.id,
        difficulty: 'daily',
        puzzleFlat: boardData.puzzleFlat,
        solutionFlat: boardData.solutionFlat,
      );
      _currentContext = GameSessionContext(
        mode: GameMode.daily,
        difficulty: 'daily',
        boardId: boardData.id,
        dataset: boardData.difficulty,
        origin: 'DailyChallengeScreen',
      );
      state = GameState(
        session: session,
        isLoading: false,
        remainingHints: 3,
        advancedNotesEnabled: false,
        completedDigits: _computeCompletedDigits(session),
      );
      await HintService.resetCurrentGame();
      _startTimer();
    } catch (e) {
      _currentContext = null;
      state = const GameState(isLoading: false);
    }
  }

  void restartCurrentBoard() {
    final session = state.session;
    if (session == null) return;
    _timer?.cancel();
    _overlayPauseCount = 0;

    final newSession = session.copyWith(
      retries: session.retries + 1,
      hintsUsed: 0,
      currentBoard: List<int>.from(session.initialBoard),
      notes: {},
      elapsed: Duration.zero,
      status: GameStatus.playing,
    );
    final maxHints = _canUseHints ? HintService.maxHintsFor(session.difficulty) : 0;
    state = GameState(
      session: newSession,
      isLoading: false,
      remainingHints: maxHints,
      advancedNotesEnabled: false,
      completedDigits: _computeCompletedDigits(newSession),
    );
    unawaited(HintService.resetCurrentGame());
    unawaited(GameAutosave.clear());
    _startTimer();
  }

  Future<void> restoreGame(GameState savedState) async {
    _timer?.cancel();
    _overlayPauseCount = 0;
    final session = savedState.session;
    state = savedState.copyWith(
      isLoading: false,
      completedDigits: session == null ? null : _computeCompletedDigits(session),
    );
    final maxHints = _canUseHints ? HintService.maxHintsFor(savedState.difficulty) : 0;
    state = state.copyWith(remainingHints: maxHints);
    if (_currentContext == null) {
      _currentContext = GameSessionContext(
        mode: GameMode.savedGame,
        difficulty: savedState.difficulty,
        boardId: savedState.boardId,
        dataset: savedState.difficulty,
        origin: 'GameScreen.restore',
      );
    }
    await _reloadStats();
    _startTimer();
  }

  // ── Timer ────────────────────────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      _tick(const Duration(milliseconds: 100));
    });
  }

  /// Advances the game clock by [step] (the timer calls it every 100 ms).
  /// Frozen time (see [freezeClock]) does not count; a countdown that reaches
  /// zero ends the game.
  void _tick(Duration step) {
    final s = state.session;
    if (s == null || s.status != GameStatus.playing || s.paused) return;
    var counted = step.inMilliseconds;
    if (state.freezeMs > 0) {
      final frozen = state.freezeMs < counted ? state.freezeMs : counted;
      state = state.copyWith(freezeMs: state.freezeMs - frozen);
      counted -= frozen;
      if (counted == 0) return;
    }
    final config = s.config;
    final cellMs = Map<int, int>.from(state.cellTimeMs);
    final r = state.selectedRow;
    final c = state.selectedCol;
    if (r != null && c != null && s.currentBoard[r * config.boardSize + c] == 0) {
      final idx = r * config.boardSize + c;
      cellMs[idx] = (cellMs[idx] ?? 0) + counted;
    }
    state = state.copyWith(
      session: s.copyWith(elapsed: s.elapsed + Duration(milliseconds: counted)),
      cellTimeMs: cellMs,
    );
    final left = state.countdownRemaining;
    if (left != null && left <= 0) {
      _endGame(state.session!.copyWith(status: GameStatus.lost), state,
          reason: DefeatReason.timeUp);
    }
  }

  /// Test hook: moves the clock without waiting.
  @visibleForTesting
  void advanceClock(Duration d) => _tick(d);

  // ── Hooks for the consumables ────────────────────────────────────────────
  //
  // The mistake rules live in one place: [_handleNumber] first spends a
  // mistake shield if there is one, then asks [_maxMistakes] (which reads
  // `CampaignLevelRules` in the campaign). The consumables only have to call
  // the three methods below.

  /// Error shield: the next [count] mistakes do not count (and cannot end the
  /// game, not even a perfect boss). The caller spends the consumable.
  void addMistakeShield([int count = 1]) {
    state = state.copyWith(mistakeShields: state.mistakeShields + count);
  }

  /// Freeze time: the clock (and the countdown of a time attack boss) stops for
  /// [duration] of play. Use `EconomyConfig.timeFreezeSeconds` for the item.
  void freezeClock(Duration duration) {
    state = state.copyWith(freezeMs: state.freezeMs + duration.inMilliseconds);
  }

  /// Revive: continues a game that was just lost. A defeat by mistakes goes
  /// back one mistake (the wrong digit stays on the board); a time out gets
  /// `EconomyConfig.reviveExtraSeconds` more seconds. Returns false when the
  /// game is not lost. The caller spends the consumable. Stats and the
  /// perfect-win streak already counted the defeat; reviving does not undo them.
  bool revive() {
    final session = state.session;
    if (session == null || session.status != GameStatus.lost) return false;
    final reason = state.defeatReason ?? DefeatReason.mistakes;
    final revived = session.copyWith(
      status: GameStatus.playing,
      mistakes: reason == DefeatReason.mistakes && session.mistakes > 0
          ? session.mistakes - 1
          : session.mistakes,
    );
    state = state.copyWith(
      session: revived,
      clearDefeatReason: true,
      timeBonusSeconds: reason == DefeatReason.timeUp
          ? state.timeBonusSeconds + EconomyConfig.reviveExtraSeconds
          : state.timeBonusSeconds,
    );
    _startTimer();
    _autosave();
    return true;
  }

  // ── Consumables ──────────────────────────────────────────────────────────

  bool _spendingBooster = false;

  Future<bool> useErrorShield() => _spendBooster(
        ConsumableType.errorShield,
        canApply: () =>
            state.status == GameStatus.playing &&
            state.mistakeShields == 0 &&
            state.shieldsUsed < EconomyConfig.maxErrorShieldsPerGame,
        apply: () {
          addMistakeShield();
          state = state.copyWith(shieldsUsed: state.shieldsUsed + 1);
        },
      );

  Future<bool> useTimeFreeze() => _spendBooster(
        ConsumableType.timeFreeze,
        canApply: () =>
            state.status == GameStatus.playing &&
            state.freezeMs == 0 &&
            state.freezesUsed < EconomyConfig.maxTimeFreezesPerGame,
        apply: () {
          freezeClock(const Duration(seconds: EconomyConfig.timeFreezeSeconds));
          state = state.copyWith(freezesUsed: state.freezesUsed + 1);
        },
      );

  Future<bool> useRevive() => _spendBooster(
        ConsumableType.revive,
        canApply: () =>
            state.status == GameStatus.lost && state.revivesUsed < EconomyConfig.maxRevivesPerGame,
        apply: () {
          revive();
          state = state.copyWith(revivesUsed: state.revivesUsed + 1);
        },
      );

  /// The revive a rewarded ad pays for: same limit per game, no stock spent.
  bool reviveForAd() {
    if (_spendingBooster ||
        state.status != GameStatus.lost ||
        state.revivesUsed >= EconomyConfig.maxRevivesPerGame) {
      return false;
    }
    revive();
    state = state.copyWith(revivesUsed: state.revivesUsed + 1);
    _autosave();
    return true;
  }

  /// Takes one unit from the wallet and applies it. Nothing is spent when the
  /// effect cannot be applied or another one is still being spent.
  Future<bool> _spendBooster(
    ConsumableType type, {
    required bool Function() canApply,
    required void Function() apply,
  }) async {
    if (_spendingBooster || !canApply()) return false;
    _spendingBooster = true;
    try {
      if (!await ref.read(walletProvider.notifier).consumeConsumable(type)) return false;
      apply();
      _autosave();
      return true;
    } finally {
      _spendingBooster = false;
    }
  }

  // ── Helpers de tracking ──────────────────────────────────────────────────

  Map<int, int> _computeCompletedDigits(GameSession session) {
    final config = session.config;
    final counts = <int, int>{};
    for (var i = 1; i <= config.digits; i++) counts[i] = 0;
    for (var i = 0; i < config.totalCells; i++) {
      final val = session.currentBoard[i];
      if (val != 0 && val == session.solution[i]) counts[val] = counts[val]! + 1;
    }
    return counts;
  }

  Set<int> _computeCompletedRows(GameSession session) {
    final config = session.config;
    final size = config.boardSize;
    final rows = <int>{};
    for (var r = 0; r < size; r++) {
      var complete = true;
      for (var c = 0; c < size; c++) {
        if (session.currentBoard[r * size + c] != session.solution[r * size + c]) {
          complete = false; break;
        }
      }
      if (complete) rows.add(r);
    }
    return rows;
  }

  Set<int> _computeCompletedCols(GameSession session) {
    final config = session.config;
    final size = config.boardSize;
    final cols = <int>{};
    for (var c = 0; c < size; c++) {
      var complete = true;
      for (var r = 0; r < size; r++) {
        if (session.currentBoard[r * size + c] != session.solution[r * size + c]) {
          complete = false; break;
        }
      }
      if (complete) cols.add(c);
    }
    return cols;
  }

  Set<int> _computeCompletedBlocks(GameSession session) {
    final config = session.config;
    final size = config.boardSize;
    final sw = config.subgridWidth;
    final sh = config.subgridHeight;
    final bpr = config.blocksPerRow;
    final blocks = <int>{};
    for (var br = 0; br < config.blocksPerCol; br++) {
      for (var bc = 0; bc < bpr; bc++) {
        final blockIdx = br * bpr + bc;
        var complete = true;
        for (var dr = 0; dr < sh; dr++) {
          for (var dc = 0; dc < sw; dc++) {
            final r = br * sh + dr;
            final c = bc * sw + dc;
            if (session.currentBoard[r * size + c] != session.solution[r * size + c]) {
              complete = false; break;
            }
          }
          if (!complete) break;
        }
        if (complete) blocks.add(blockIdx);
      }
    }
    return blocks;
  }

  void _applyBoardChange(GameSession session, GameState oldState, {List<Move>? undoStack}) {
    final newDigits = _computeCompletedDigits(session);
    final newRows = _computeCompletedRows(session);
    final newCols = _computeCompletedCols(session);
    final newBlocks = _computeCompletedBlocks(session);
    // What was complete is read from the previous board: after opening or
    // restoring a game the stored sets are still empty.
    final before = oldState.session;
    final oldDigits = before == null ? oldState.completedDigits : _computeCompletedDigits(before);
    final oldRows = before == null ? oldState.completedRows : _computeCompletedRows(before);
    final oldCols = before == null ? oldState.completedCols : _computeCompletedCols(before);
    final oldBlocks = before == null ? oldState.completedBlocks : _computeCompletedBlocks(before);
    var eventId = oldState.animationEventId;
    final config = session.config;

    for (var d = 1; d <= config.digits; d++) {
      if ((oldDigits[d] ?? 0) < config.boardSize && (newDigits[d] ?? 0) >= config.boardSize) {
        eventId++; _digitCompleted.add(d);
        unawaited(ref.read(audioServiceProvider).play(AudioEvent.digitCompleted));
      }
    }
    for (final r in newRows) {
      if (!oldRows.contains(r)) {
        eventId++; _rowCompleted.add(r);
        unawaited(ref.read(audioServiceProvider).play(AudioEvent.rowCompleted));
      }
    }
    for (final c in newCols) {
      if (!oldCols.contains(c)) {
        eventId++; _colCompleted.add(c);
        unawaited(ref.read(audioServiceProvider).play(AudioEvent.columnCompleted));
      }
    }
    for (final b in newBlocks) {
      if (!oldBlocks.contains(b)) {
        eventId++; _blockCompleted.add(b);
        unawaited(ref.read(audioServiceProvider).play(AudioEvent.subgridCompleted));
      }
    }

    state = oldState.copyWith(
      session: session,
      undoStack: undoStack ?? oldState.undoStack,
      completedDigits: newDigits,
      completedRows: newRows,
      completedCols: newCols,
      completedBlocks: newBlocks,
      animationEventId: eventId,
    );

    final locked = state.lockedNumber;
    if (locked != null && (newDigits[locked] ?? 0) >= config.boardSize) {
      // Circular search: locked+1 → digits, then 1 → locked-1
      for (var d = locked + 1; d <= config.digits; d++) {
        if ((newDigits[d] ?? 0) < config.boardSize) {
          state = state.copyWith(lockedNumber: d);
          return;
        }
      }
      for (var d = 1; d < locked; d++) {
        if ((newDigits[d] ?? 0) < config.boardSize) {
          state = state.copyWith(lockedNumber: d);
          return;
        }
      }
      state = state.copyWith(clearLockedNumber: true);
    }
  }

  // ── User inputs ──────────────────────────────────────────────────────────

  void selectCell(int row, int col) {
    if (!_canInput) return;
    final locked = state.lockedNumber;
    if (state.selectedRow == row && state.selectedCol == col) {
      if (locked == null) state = state.clearSelection();
    } else {
      state = state.select(row, col);
    }
    final session = state.session;
    if (session == null) return;
    final config = session.config;
    final idx = row * config.boardSize + col;
    final cellValue = session.currentBoard[idx];
    if (cellValue != 0) {
      final completed = state.completedDigits;
      if ((completed[cellValue] ?? 0) < config.boardSize && state.lockedNumber != cellValue) {
        state = state.copyWith(lockedNumber: cellValue);
      } else if ((completed[cellValue] ?? 0) >= config.boardSize && state.lockedNumber == cellValue) {
        // Circular search: cellValue+1 → digits, then 1 → cellValue-1
        for (var d = cellValue + 1; d <= config.digits; d++) {
          if ((completed[d] ?? 0) < config.boardSize) {
            state = state.copyWith(lockedNumber: d);
            return;
          }
        }
        for (var d = 1; d < cellValue; d++) {
          if ((completed[d] ?? 0) < config.boardSize) {
            state = state.copyWith(lockedNumber: d);
            return;
          }
        }
        state = state.copyWith(clearLockedNumber: true);
      }
      return;
    }
    if (locked == null) return;
    if (session.fixedCells.contains(idx)) return;
    inputNumber(locked);
  }

  void inputNumber(int number) {
    if (!_canInput) return;
    final r = state.selectedRow;
    final c = state.selectedCol;
    if (r == null || c == null) return;
    final session = state.session!;
    final config = session.config;
    final idx = r * config.boardSize + c;
    if (session.fixedCells.contains(idx)) return;
    final oldValue = session.currentBoard[idx];
    if (oldValue != 0 && oldValue == session.solution[idx]) return;
    if (state.pencilMode) _handlePencil(session, idx, r, c, number);
    else _handleNumber(session, idx, r, c, number);
  }

  void _handlePencil(GameSession session, int idx, int r, int c, int number) {
    final oldState = state;
    final newNotes = Map<int, Set<int>>.from(session.notes);
    final cellNotes = Set<int>.from(newNotes[idx] ?? {});
    if (cellNotes.contains(number)) {
      cellNotes.remove(number);
      unawaited(ref.read(audioServiceProvider).play(AudioEvent.noteRemoved));
    } else if (_isNoteAllowed(session.currentBoard, idx, number, session.config)) {
      cellNotes.add(number);
      unawaited(ref.read(audioServiceProvider).play(AudioEvent.notePlaced));
    } else {
      return;
    }
    newNotes[idx] = cellNotes;
    final oldNotes = Set<int>.from(session.notes[idx] ?? {});
    final move = Move(row: r, col: c, oldValue: session.currentBoard[idx], newValue: session.currentBoard[idx], oldNotes: oldNotes, newNotes: Set<int>.from(cellNotes), timestamp: DateTime.now());
    state = oldState.copyWith(
      session: session.copyWith(notes: newNotes),
      undoStack: [...oldState.undoStack, move],
      noteUsageCount: oldState.noteUsageCount + 1,
    );
    _autosave();
  }

  bool _isNoteAllowed(List<int> board, int idx, int number, BoardConfig config) {
    final size = config.boardSize;
    final sw = config.subgridWidth;
    final sh = config.subgridHeight;
    final row = idx ~/ size;
    final col = idx % size;
    final br = row ~/ sh;
    final bc = col ~/ sw;
    for (var c = 0; c < size; c++) { if (board[row * size + c] == number) return false; }
    for (var r = 0; r < size; r++) { if (board[r * size + col] == number) return false; }
    for (var dr = 0; dr < sh; dr++) {
      for (var dc = 0; dc < sw; dc++) {
        if (board[(br * sh + dr) * size + (bc * sw + dc)] == number) return false;
      }
    }
    return true;
  }

  void _handleNumber(GameSession session, int idx, int r, int c, int number) {
    _noteAssistMode();
    final oldState = state;
    final oldValue = session.currentBoard[idx];
    final newValue = oldValue == number ? 0 : number;
    final newBoard = List<int>.from(session.currentBoard);
    newBoard[idx] = newValue;
    final settings = ref.read(settingsProvider);
    var updatedNotes = Map<int, Set<int>>.from(session.notes);
    updatedNotes.remove(idx);
    var newStreak = oldState.correctStreak;
    var newMaxCombo = oldState.maxCombo;
    var newCorrect = oldState.correctMoves;
    var newTotal = oldState.totalMoves + 1;

    if (newValue != 0) {
      if (newValue == session.solution[idx]) {
        newStreak++; newCorrect++;
        if (newStreak > newMaxCombo) newMaxCombo = newStreak;
        _comboEvent.add(newStreak);
        unawaited(ref.read(audioServiceProvider).play(placedSound(newStreak)));
        updatedNotes = NoteHelpers.afterNumberPlacement(
          updatedNotes, idx, newValue, settings.autoCandidates && oldState.advancedNotesEnabled, newBoard, session.solution, config: session.config,
        );
      } else {
        newStreak = 0; _comboEvent.add(0);
        _vibrateOnError(settings);
        unawaited(ref.read(audioServiceProvider).play(AudioEvent.numberWrong));
        if (oldState.mistakeShields > 0) {
          // An error shield absorbs the mistake: it does not count.
          state = oldState.copyWith(
            session: session.copyWith(currentBoard: newBoard, notes: updatedNotes),
            undoStack: [...oldState.undoStack, _makeMove(r, c, oldValue, newValue, session, {})],
            correctStreak: newStreak, maxCombo: newMaxCombo, totalMoves: newTotal, correctMoves: newCorrect,
            mistakeShields: oldState.mistakeShields - 1,
          );
          _autosave(); return;
        }
        final newMistakes = session.mistakes + 1;
        if (newMistakes >= _maxMistakes) {
          _endGame(
            session.copyWith(mistakes: newMistakes, status: GameStatus.lost, currentBoard: newBoard),
            // The fatal mistake is a move too: it counts against the accuracy.
            oldState.copyWith(correctStreak: newStreak, maxCombo: newMaxCombo, totalMoves: newTotal, correctMoves: newCorrect),
            reason: DefeatReason.mistakes,
            move: _makeMove(r, c, oldValue, newValue, oldState.session!, {}),
          );
          return;
        }
        state = oldState.copyWith(
          session: session.copyWith(mistakes: newMistakes, currentBoard: newBoard, notes: updatedNotes),
          undoStack: [...oldState.undoStack, _makeMove(r, c, oldValue, newValue, session, {})],
          correctStreak: newStreak, maxCombo: newMaxCombo, totalMoves: newTotal, correctMoves: newCorrect,
        );
        _autosave(); return;
      }
    }
    final updatedSession = session.copyWith(currentBoard: newBoard, notes: updatedNotes);
    _applyBoardChange(updatedSession, oldState.copyWith(correctStreak: newStreak, maxCombo: newMaxCombo, totalMoves: newTotal, correctMoves: newCorrect),
        undoStack: [...oldState.undoStack, _makeMove(r, c, oldValue, newValue, session, {})]);
    _autosave();
    if (newValue != 0) unawaited(_checkWin());
  }

  /// Ends the game as a defeat. [move] is the move that caused it, when there
  /// is one (a time out has none).
  void _endGame(GameSession session, GameState oldState, {required DefeatReason reason, Move? move}) {
    _timer?.cancel();
    _overlayPauseCount = 0;
    state = oldState.copyWith(
      session: session.copyWith(continuesUsed: session.continuesUsed + 1),
      clearLockedNumber: true,
      undoStack: move == null ? oldState.undoStack : [...oldState.undoStack, move],
      defeatReason: reason,
    );
    final defeatMode = _isCampaignContext
        ? GameMode.campaign
        : _isDailyContext
            ? GameMode.daily
            : GameMode.normal;

    // A lost normal or daily game ends the perfect-win streak.
    if (!_isCampaignContext) {
      unawaited(ref
          .read(adventureProvider.notifier)
          .recordPerfectStreakResult(won: false, perfect: false));
    }

    if (_isCampaignContext) {
      CampaignAutosave.clear();
    } else if (defeatMode.isClassic) {
      _timer?.cancel();
      _overlayPauseCount = 0;
      GameAutosave.clear();
      unawaited(GlobalSaveStorage.delete());
      ref.invalidate(globalSavedGameProvider);
      unawaited(_recordGamePlayed());
    }

    final defeatResult = GameResult(
      mode: defeatMode,
      difficulty: session.difficulty,
      won: false,
      mistakes: session.mistakes,
      elapsedSeconds: session.elapsed.inSeconds,
      hintsUsed: session.hintsUsed,
      maxCombo: state.maxCombo,
      perfect: false,
      totalNoteUsage: state.noteUsageCount,
      xpEarned: 0,
      boardId: session.boardId,
      campaignLevel: _isCampaignContext ? _campaignLevel : null,
      campaignStars: null,
      isCampaignBoss: null,
    );
    unawaited(StatsService.recordGameResult(defeatResult));
    _gameOverEvent.add(false);
  }

  Move _makeMove(int r, int c, int oldV, int newV, GameSession s, Set<int> oldN) {
    final config = s.config;
    return Move(
      row: r, col: c, oldValue: oldV, newValue: newV,
      oldNotes: Set<int>.from(s.notes[r * config.boardSize + c] ?? oldN),
      newNotes: {}, timestamp: DateTime.now(),
    );
  }

  void _vibrateOnError(SettingsModel settings) {
    if (!settings.vibrateOnError || _isExpert) return;
    unawaited(VibrationHelper.vibrateError());
  }

  void undo() {
    if (!_canInput || state.undoStack.isEmpty) return;
    final oldState = state;
    final newStack = List<Move>.from(oldState.undoStack);
    final last = newStack.removeLast();
    final session = oldState.session!;
    final config = session.config;
    final size = config.boardSize;
    final idx = last.row * size + last.col;
    final newBoard = List<int>.from(session.currentBoard);
    newBoard[idx] = last.oldValue;
    final newNotes = Map<int, Set<int>>.from(session.notes);
    if (last.oldNotes.isEmpty) newNotes.remove(idx);
    else newNotes[idx] = Set<int>.from(last.oldNotes);
    _applyBoardChange(session.copyWith(currentBoard: newBoard, notes: newNotes), oldState, undoStack: newStack);
    _autosave();
  }

  void erase() {
    if (!_canInput) return;
    final oldState = state;
    final r = oldState.selectedRow;
    final c = oldState.selectedCol;
    if (r == null || c == null) return;
    final session = oldState.session!;
    final config = session.config;
    final size = config.boardSize;
    final idx = r * size + c;
    if (session.fixedCells.contains(idx)) return;
    if (session.currentBoard[idx] != 0 && session.currentBoard[idx] == session.solution[idx]) return;
    if (session.currentBoard[idx] == 0 && (session.notes[idx]?.isEmpty ?? true)) return;
    final move = _makeMove(r, c, session.currentBoard[idx], 0, session, session.notes[idx] ?? {});
    final newBoard = List<int>.from(session.currentBoard);
    newBoard[idx] = 0;
    final newNotes = Map<int, Set<int>>.from(session.notes);
    newNotes.remove(idx);
    _applyBoardChange(session.copyWith(currentBoard: newBoard, notes: newNotes), oldState, undoStack: [...oldState.undoStack, move]);
    _autosave();
  }

  void togglePencil() {
    if (!_canInput || !_canUseNotes) return;
    state = state.copyWith(pencilMode: !state.pencilMode);
  }

  Future<bool> toggleAdvancedNotes() async {
    if (state.session == null || state.status != GameStatus.playing) return false;
    if (!_canUseAdvancedNotes) return false;
    final enabling = !state.advancedNotesEnabled;
    if (enabling) {
      if (!state.advancedNotesUnlockedForRun) {
        final wallet = ref.read(walletProvider);
        if (wallet.advancedNoteConsumables <= 0) return false;
        await ref.read(walletProvider.notifier).consumeAdvancedNote();
        state = state.copyWith(advancedNotesUnlockedForRun: true);
      }
      final session = state.session!;
      final candidates = NoteHelpers.computeAllCandidates(session.currentBoard, session.solution, config: session.config);
      final merged = Map<int, Set<int>>.from(candidates);
      for (final e in session.notes.entries) {
        if (e.value.isNotEmpty) {
          final existing = merged[e.key] ?? <int>{};
          merged[e.key] = {...existing, ...e.value};
        }
      }
      state = state.copyWith(
        advancedNotesEnabled: true,
        manualNotes: Map<int, Set<int>>.from(session.notes),
        session: session.copyWith(notes: merged),
      );
    } else {
      final session = state.session!;
      final saved = state.manualNotes;
      state = state.copyWith(
        advancedNotesEnabled: false,
        manualNotes: null,
        session: saved != null ? session.copyWith(notes: saved) : session,
      );
    }
    _autosave();
    return true;
  }

  Future<HintResult> useHint() async {
    if (!_canInput || !_canUseHints) return HintResult.ignored;
    final r = state.selectedRow;
    final c = state.selectedCol;
    if (r == null || c == null) return HintResult.noSelection;
    final session = state.session!;
    final idx = r * session.config.boardSize + c;
    if (session.fixedCells.contains(idx) || session.currentBoard[idx] != 0) return HintResult.ignored;
    // A bought hint is only spent once there is a cell to reveal.
    if (state.remainingHints == 0) {
      if (state.boughtHintsUsed >= EconomyConfig.maxBoughtHintsPerGame) return HintResult.limitReached;
      if (!await ref.read(walletProvider.notifier).consumeHint()) return HintResult.noHints;
      state = state.copyWith(boughtHintsUsed: state.boughtHintsUsed + 1);
    }
    _noteAssistMode();
    _revealCell(session, idx, r, c);
    unawaited(_recordHintUsed(session.difficulty));
    return HintResult.applied;
  }

  void toggleLockedNumber(int number) {
    if (!_canInput) return;
    state = state.lockedNumber == number
        ? state.copyWith(clearLockedNumber: true)
        : state.copyWith(lockedNumber: number);
  }

  void clearLockedNumber() { state = state.copyWith(clearLockedNumber: true); }

  void saveToGlobalSlot() {
    final session = state.session;
    if (session == null || session.status != GameStatus.playing) return;
     final game = GlobalSavedGame(
       difficulty: session.difficulty, boardId: session.boardId,
       initialBoard: List<int>.from(session.initialBoard),
       currentBoard: List<int>.from(session.currentBoard),
       solution: List<int>.from(session.solution),
       fixedCells: Set<int>.from(session.fixedCells),
       notes: Map.from(session.notes),
       mistakes: session.mistakes, elapsedSeconds: session.elapsed.inSeconds,
       hintsUsed: state.usedHints,
       retries: session.retries,
       continuesUsed: session.continuesUsed,
       remainingHints: state.remainingHints,
       correctStreak: state.correctStreak, maxCombo: state.maxCombo,
       totalMoves: state.totalMoves, correctMoves: state.correctMoves,
       noteUsageCount: state.noteUsageCount, advancedNotesEnabled: state.advancedNotesEnabled,
       boosters: state.boosters,
       advancedNotesUnlockedForRun: state.advancedNotesUnlockedForRun,
       cellTimeMs: Map<int, int>.from(state.cellTimeMs),
      manualNotes: state.manualNotes != null ? Map<int, Set<int>>.from(state.manualNotes!) : null,
      completedWithAutocomplete: state.completedWithAutocomplete, autoCompleteUsed: state.autoCompleteUsed,
      savedAt: DateTime.now(),
    );
    unawaited(GlobalSaveStorage.save(game));
    ref.invalidate(globalSavedGameProvider);
  }

  /// Full game teardown — resets EVERYTHING (used on app exit, full quit).
  void abandonGame() {
    _timer?.cancel();
    _overlayPauseCount = 0;
    _campaignLevel = 0;
    _campaignVariant = null;
    final session = state.session;
    _currentContext = null;
    state = const GameState();
    if (session != null && session.status == GameStatus.playing) {
      unawaited(StatsService.onGameExit(session.difficulty, session.elapsed.inSeconds));
    }
    GameAutosave.clear();
    CampaignAutosave.clear();
  }

  /// Sets isLoading to true (used before route transitions so the new route
  /// shows a loading spinner instead of a blank frame).
  void startLoading() {
    state = state.copyWith(isLoading: true);
  }

  /// Leaves a campaign level keeping it: unlike [abandonGame], the save stays
  /// and it does not count as an abandoned game.
  Future<void> leaveCampaignSaved() async {
    final session = state.session;
    final variant = _campaignVariant;
    if (session == null || variant == null || !_isCampaignContext) return;
    _timer?.cancel();
    _overlayPauseCount = 0;
    final snapshot = state.copyWith(session: session.copyWith(paused: false));
    final level = _campaignLevel;
    _currentContext = null;
    state = const GameState();
    await CampaignAutosave.save(snapshot, level, variant);
  }

  /// Lightweight session cleanup for navigating between campaign levels.
  /// ONLY clears the current session — does NOT reset global game state.
  void finishSession() {
    _timer?.cancel();
    _overlayPauseCount = 0;
    _currentContext = null;
    state = state.copyWith(
      clearSession: true,
      clearSelection: true,
      clearLockedNumber: true,
      pencilMode: false,
      isLoading: false,
    );
    GameAutosave.clear();
    CampaignAutosave.clear();
  }

  void _revealCell(GameSession session, int idx, int r, int c) {
    final oldState = state;
    final config = session.config;
    final newBoard = List<int>.from(session.currentBoard);
    var newNotes = NoteHelpers.eliminateNumber(session.notes, idx, session.solution[idx], config: config);
    final oldNotes = Set<int>.from(session.notes[idx] ?? {});
    newBoard[idx] = session.solution[idx];
    newNotes.remove(idx);
    final move = _makeMove(r, c, session.currentBoard[idx], session.solution[idx], session, oldNotes);
    unawaited(ref.read(audioServiceProvider).play(AudioEvent.hintShown));
    // One hint = one count, kept equal in the state and in the session. The
    // counter of free hints stops at 0 (-1 means unlimited) so that a hint paid
    // from the wallet does not turn the rest of the game into free hints.
    final used = oldState.usedHints + 1;
    final remaining = oldState.remainingHints > 0 ? oldState.remainingHints - 1 : oldState.remainingHints;
    state = oldState.copyWith(usedHints: used, remainingHints: remaining);
    _applyBoardChange(session.copyWith(currentBoard: newBoard, notes: newNotes, hintsUsed: used), state, undoStack: [...oldState.undoStack, move]);
    _autosave();
    unawaited(_checkWin());
  }

  void togglePause() {
    if (!_canPause) return;
    final session = state.session;
    if (session == null || session.status != GameStatus.playing) return;
    final wasPaused = session.paused;
    state = state.copyWith(session: session.copyWith(paused: !wasPaused), pauseCount: wasPaused ? state.pauseCount : state.pauseCount + 1);
    _autosave();
  }

  // ── Auto Complete ────────────────────────────────────────────────────────

  void autoComplete() {
    if (!_canInput) return;
    final session = state.session;
    if (session == null) return;
    final oldState = state;
    final config = session.config;
    final newBoard = List<int>.from(session.currentBoard);
    final newNotes = Map<int, Set<int>>.from(session.notes);
    for (var i = 0; i < config.totalCells; i++) {
      if (newBoard[i] == 0) { newBoard[i] = session.solution[i]; newNotes.remove(i); }
    }
    final updatedSession = session.copyWith(currentBoard: newBoard, notes: newNotes);
    _applyBoardChange(updatedSession, oldState, undoStack: oldState.undoStack);
    state = state.copyWith(completedWithAutocomplete: true, autoCompleteUsed: oldState.autoCompleteUsed + 1);
    _autosave();
    unawaited(_checkWin());
  }

  // ── Win / Loss ───────────────────────────────────────────────────────────

  Future<void> _checkWin() async {
    final session = state.session;
    if (session == null) return;
    final complete = session.currentBoard.asMap().entries.every(
      (e) => e.value != 0 && e.value == session.solution[e.key],
    );
    if (!complete) return;
    _timer?.cancel();
    _overlayPauseCount = 0;
    await GameAutosave.clear();
    state = state.copyWith(session: session.copyWith(status: GameStatus.won), clearLockedNumber: true);
    unawaited(ref.read(audioServiceProvider).play(AudioEvent.puzzleCompleted));

    _lastLevelUps = [];
    _lastCompletedMissions = [];
    _lastCampaignResult = null;
    _lastPerfectStreak = null;

    // Campaign levels pay with their own tables (CampaignRewardCalculator), not
    // with the calculator of normal games, and they do not use the first win of
    // the day: that bonus is for normal and daily games.
    if (_isCampaignContext) {
      await _settleCampaignWin(session);
      return;
    }

    // The reward is computed once, by a pure calculator.
    final hasFirstWin = await ProgressionStorage.hasClaimedFirstWinToday();
    if (!hasFirstWin) {
      await ProgressionStorage.markFirstWinClaimed();
    }
    final streakBonus = ref.read(dailyStreakBonusProvider);
    await ref.read(adventureProvider.notifier).ready;
    final reward = GameRewardCalculator.compute(
      GameRewardInput(
        difficulty: session.difficulty,
        errors: state.errors,
        hints: state.usedHints,
        autoCompleted: state.completedWithAutocomplete,
        elapsedSeconds: state.elapsedSeconds,
        maxCombo: state.maxCombo,
        assisted: state.boosterAssisted,
        assistMode: _lowestMode,
        timeFrozen: state.freezesUsed > 0,
        xpDifficulty: _isDailyContext ? _currentContext!.dataset : null,
        perfectStreak: ref.read(adventureProvider).perfectStreak.currentStreak,
        firstWinOfDay: !hasFirstWin,
        dailyStreakGemBonus: streakBonus.gemFraction,
        dailyStreakXpBonus: streakBonus.xpFraction,
      ),
      dart_math.Random(),
    );

    _lastReward = reward;
    _lastEarnedXp = reward.xp;

    // The gems above used the streak the player had before this game; now the
    // game is recorded: a perfect win extends it, any other win ends it.
    _lastPerfectStreak = await ref
        .read(adventureProvider.notifier)
        .recordPerfectStreakResult(won: true, perfect: reward.perfect);

    await ref.read(walletProvider.notifier).addGems(reward.gems);
    await ref.read(walletProvider.notifier).addTokens(reward.tokens);
    final levelUps = await ref.read(playerLevelProvider.notifier).addXp(reward.xp);
    _enqueueLevelUpRewards(levelUps);
    if (levelUps > 0) {
      unawaited(ref.read(audioServiceProvider).play(AudioEvent.levelUp));
      final newLevel = ref.read(playerLevelProvider).level;
      final newBgIds = ref.read(cosmeticInventoryProvider.notifier).checkNewUnlocksAtLevel(newLevel);
      _enqueueBackgroundUnlocks(newBgIds);
      for (final id in newBgIds) _backgroundUnlockEvent.add(id);
    }
    await _updateMissions(state);
    unawaited(GlobalSaveStorage.delete());
    ref.invalidate(globalSavedGameProvider);
    final winResult = GameResult(
      mode: _isDailyContext ? GameMode.daily : GameMode.normal,
      difficulty: session.difficulty,
      won: true,
      mistakes: session.mistakes,
      elapsedSeconds: session.elapsed.inSeconds,
      hintsUsed: session.hintsUsed,
      maxCombo: state.maxCombo,
      perfect: session.mistakes == 0 && session.hintsUsed == 0 && !state.completedWithAutocomplete && !state.boosterAssisted,
      completedWithAutocomplete: state.completedWithAutocomplete,
      totalNoteUsage: state.noteUsageCount,
      xpEarned: _lastEarnedXp,
      boardId: session.boardId,
    );
    await StatsService.recordGameResult(winResult);
    // After recording, so this win and its missions already count.
    await _checkAchievements();
    _gameOverEvent.add(true);
  }

  /// Campaign win: credits the level through the campaign notifier (which pays
  /// the first clear in full and a replay only the improvement), then updates
  /// missions, achievements and stats like any other win.
  Future<void> _settleCampaignWin(GameSession session) async {
    _lastReward = null;
    await CampaignAutosave.clear();
    final campaignResult = await ref.read(campaignProvider.notifier).completeLevel(
      _campaignLevel,
      session.elapsed.inSeconds,
      session.mistakes,
      aids: RunAids(
        revived: state.revivesUsed > 0,
        shield: state.shieldsUsed > 0,
        hint: state.usedHints > 0,
        frozen: state.freezesUsed > 0,
      ),
    );
    _lastCampaignResult = campaignResult;
    // The XP of the result is what the campaign really credited (zero on a
    // replay that did not improve).
    _lastEarnedXp = campaignResult.paid.xp;

    if (campaignResult.levelsGained > 0) {
      _enqueueLevelUpRewards(campaignResult.levelsGained);
      _enqueueBackgroundUnlocks(campaignResult.unlockedBgIds);
    }

    await _updateMissions(state);
    unawaited(GlobalSaveStorage.delete());
    ref.invalidate(globalSavedGameProvider);

    final campResult = GameResult(
      mode: GameMode.campaign,
      difficulty: session.difficulty,
      won: true,
      mistakes: session.mistakes,
      elapsedSeconds: session.elapsed.inSeconds,
      hintsUsed: session.hintsUsed,
      maxCombo: state.maxCombo,
      perfect: session.mistakes == 0 && session.hintsUsed == 0 && !state.completedWithAutocomplete && !state.boosterAssisted,
      completedWithAutocomplete: state.completedWithAutocomplete,
      totalNoteUsage: state.noteUsageCount,
      xpEarned: _lastEarnedXp,
      boardId: session.boardId,
      campaignLevel: _campaignLevel,
      campaignStars: campaignResult.stars,
      isCampaignBoss: campaignResult.isBoss,
    );
    await StatsService.recordGameResult(campResult);
    await _checkAchievements();

    _gameOverEvent.add(true);
  }

  /// Shows what each level gained really paid (the grants the player-level
  /// notifier saved) and the cosmetics of the milestones.
  void _enqueueLevelUpRewards(int levelUps) {
    if (levelUps <= 0) return;
    final grants = ref.read(playerLevelProvider.notifier).lastGrants;
    _lastLevelUps.addAll(grants);
    final queue = ref.read(rewardQueueProvider.notifier);
    for (final grant in grants) {
      final level = grant.level;
      _levelUpEvent.add(level);

      queue.enqueue(UnlockReward(
        id: 'level_up_$level',
        type: RewardType.levelUp,
        rarity: level >= 25
            ? Rarity.legendary
            : level >= 15
                ? Rarity.epic
                : level >= 5
                    ? Rarity.rare
                    : Rarity.common,
        title: trf('¡Nivel {level}!', {'level': level}),
        cosmeticId: 'level_up_$level',
        metadata: {'level': level, 'lines': [...grant.summaryLines, ...LookUnlocks.announcementsAt(level)]},
      ));

      for (final milestone in LevelRewardRegistry.unlockedAt(level)) {
        _levelRewardEvent.add(milestone.id);
      }
      for (final cosmetic in grant.cosmetics) {
        queue.enqueue(_cosmeticReward(cosmetic, level));
      }
    }
  }

  UnlockReward _cosmeticReward(GrantedCosmetic cosmetic, int level) {
    return UnlockReward(
      id: 'level_reward_${cosmetic.id}',
      type: switch (cosmetic.kind) {
        MilestoneCosmeticKind.avatar => RewardType.avatar,
        MilestoneCosmeticKind.frame => RewardType.frame,
        MilestoneCosmeticKind.background => RewardType.background,
      },
      rarity: cosmetic.rarity,
      title: cosmetic.name,
      description: 'Recompensa del nivel $level',
      cosmeticId: cosmetic.id,
      metadata: cosmetic.assetPath == null ? null : {'assetPath': cosmetic.assetPath},
    );
  }

  void _enqueueBackgroundUnlocks(List<String> bgIds) {
    final queue = ref.read(rewardQueueProvider.notifier);
    for (final id in bgIds) {
      final bg = BackgroundCatalog.byId(id);
      if (bg != null) {
        queue.enqueue(UnlockReward.fromBackground(bg));
      }
    }
  }

  void _enqueueAchievements(List<String> achievementIds) {
    final queue = ref.read(rewardQueueProvider.notifier);
    for (final id in achievementIds) {
      final achievement = AchievementRegistry.byId(id);
      if (achievement == null) continue;
      final rarity = achievement.target >= 500
          ? Rarity.legendary
          : achievement.target >= 250
              ? Rarity.epic
              : achievement.target >= 100
                  ? Rarity.rare
                  : Rarity.common;
      queue.enqueue(UnlockReward(
        id: 'achievement_$id',
        type: RewardType.achievement,
        rarity: rarity,
        title: achievement.title,
        description: achievement.description,
        cosmeticId: id,
      ));
    }
  }

  Future<void> _checkAchievements() async {
    final achievementsToCheck = await _computeAchievements(state);
    final newlyUnlocked = await ref.read(achievementsProvider.notifier).checkBatch(achievementsToCheck);
    if (newlyUnlocked.isNotEmpty) {
      unawaited(ref.read(audioServiceProvider).play(AudioEvent.achievementUnlocked));
    }
    _enqueueAchievements(newlyUnlocked);
    for (final id in newlyUnlocked) {
      _achievementEvent.add(id);
    }
  }

  Future<Map<String, int>> _computeAchievements(GameState state) async {
    // Read from storage: the provider may not have loaded (or be reloading),
    // which counted zero wins.
    final stats = await StatsStorage.loadStats();
    final wins = stats.gamesWon;
    final diffWins = Map<String, int>.from(stats.winsByDifficulty);
    final easyWins = diffWins['easy'] ?? 0;
    final interWins = diffWins['intermediate'] ?? 0;
    final hardWins = diffWins['hard'] ?? 0;
    final expertWins = diffWins['expert'] ?? 0;
    final evilWins = diffWins['evil'] ?? 0;
    final mythicWins = diffWins['mythic'] ?? 0;
    final perfects = stats.perfectVictories;
    final combos = state.maxCombo;
    final hintsTotal = stats.hintsUsed;
    final winsNoHints = wins - (stats.victoriesWithHints);
    final bestStreak = stats.bestWinStreak;
    final errorsState = state.errors;
    final diff = state.difficulty;
    final elapsed = state.elapsedSeconds;
    final lost = stats.gamesLost;
    final totalMissions = await ProgressionStorage.loadTotalMissionsCompleted();
    final modesPlayed = [easyWins, interWins, hardWins, expertWins, evilWins, mythicWins].where((c) => c > 0).length;
    final achievementsMap = ref.read(achievementsProvider);
    final unlockedCount = achievementsMap.values.where((a) => a.unlocked).length;
    final totalAchievements = AchievementRegistry.all().length;

    return {
      'wins_1': wins, 'wins_10': wins, 'wins_50': wins, 'wins_100': wins, 'wins_250': wins, 'wins_500': wins, 'wins_1000': wins,
      'perfect_1': perfects, 'perfect_10': perfects, 'perfect_25': perfects, 'perfect_50': perfects, 'perfect_100': perfects,
      'easy_10': easyWins, 'easy_50': easyWins, 'easy_100': easyWins,
      'intermediate_10': interWins, 'intermediate_50': interWins,
      'hard_5': hardWins, 'hard_25': hardWins, 'hard_75': hardWins,
      'expert_1': expertWins, 'expert_10': expertWins, 'expert_50': expertWins,
      'evil_1': evilWins, 'evil_10': evilWins, 'evil_25': evilWins,
      'mythic_1': mythicWins, 'mythic_10': mythicWins, 'mythic_25': mythicWins,
      'time_easy_5m': (diff == 'easy' && elapsed < 300) ? 1 : 0,
      'time_intermediate_8m': (diff == 'intermediate' && elapsed < 480) ? 1 : 0,
      'time_hard_10m': (diff == 'hard' && elapsed < 600) ? 1 : 0,
      'time_expert_12m': (diff == 'expert' && elapsed < 720) ? 1 : 0,
      'combo_5': combos, 'combo_10': combos, 'combo_20': combos, 'combo_50': combos,
      'perfect_streak_5': state.errors == 0 && state.usedHints == 0 && !state.completedWithAutocomplete ? 1 : 0,
      'win_streak_10': bestStreak,
      'hints_10': hintsTotal, 'hints_50': hintsTotal, 'hints_100': hintsTotal,
      'no_hints_10': winsNoHints, 'no_hints_50': winsNoHints,
      'lost_10': lost,
      'expert_no_errors': (diff == 'expert' && errorsState == 0) ? 1 : 0,
      'mythic_no_errors': (diff == 'mythic' && errorsState == 0) ? 1 : 0,
      'missions_1': totalMissions, 'missions_25': totalMissions, 'missions_100': totalMissions,
      'all_modes': modesPlayed, 'all_achievements': unlockedCount >= totalAchievements ? 1 : 0,
    };
  }

  Future<void> _updateMissions(GameState state) async {
    final config = state.session?.config ?? BoardConfig.normal9;
    final empty = state.session?.currentBoard.where((v) => v == 0).length ?? 0;
    final solved = config.totalCells - empty;
    final deltas = <String, int>{'play_three': 1, 'solve_50': solved};
    if (state.difficulty == 'easy') deltas['complete_easy'] = 1;
    if (state.difficulty == 'expert') deltas['complete_expert'] = 1;
    if (state.errors == 0 && state.usedHints == 0 && !state.completedWithAutocomplete) {
      deltas['perfect_win'] = 1;
    }
    if (state.usedHints == 0) deltas['no_hints'] = 1;
    if (state.errors == 0) deltas['zero_errors'] = 1;
    if (state.maxCombo >= 3) deltas['three_combos'] = 1;
    // One update for the whole game: the notifier pays every mission it
    // completes (gems, tokens and XP) once.
    final result = await ref.read(missionsProvider.notifier).updateProgressBatch(deltas);
    await _afterMissionPayout(result);
  }

  /// A lost game still counts as a game played for the "play three" mission.
  Future<void> _recordGamePlayed() async {
    final result = await ref.read(missionsProvider.notifier).updateProgress('play_three', 1);
    await _afterMissionPayout(result);
  }

  Future<void> _afterMissionPayout(MissionBatchResult result) async {
    _lastCompletedMissions.addAll(result.completed);
    if (result.completed.isNotEmpty) {
      final current = await ProgressionStorage.loadTotalMissionsCompleted();
      await ProgressionStorage.saveTotalMissionsCompleted(current + result.completed.length);
    }
    if (result.levelsGained > 0) {
      unawaited(ref.read(audioServiceProvider).play(AudioEvent.levelUp));
      _enqueueLevelUpRewards(result.levelsGained);
    }
  }

  Future<void> _recordHintUsed(String diff) async {
    await HintService.persistCurrentGameHintUsed(state.usedHints);
    await StatsService.onHintUsed(diff);
  }

  Future<void> _reloadStats() async {
    await ref.read(statsProvider.notifier).reload();
  }

  void _autosave() {
    if (state.status != GameStatus.playing) return;
    if (_isDailyContext) return;
    if (_isCampaignContext) {
      unawaited(CampaignAutosave.save(state, _campaignLevel, _campaignVariant!));
      return;
    }
    unawaited(GameAutosave.save(state));
  }

  bool get _canInput {
    if (_isExtreme && state.isPaused) return false;
    final s = state.session;
    return s != null && s.status == GameStatus.playing && !s.paused;
  }

  bool get hintsEnabled => _canUseHints;
  bool get pauseEnabled => _canPause;
}

final gameProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
