import 'defeat_reason.dart';
import 'game_session.dart';
import 'note_helpers.dart';
import 'session_stats.dart';
import '../../campaign/domain/campaign_level_rules.dart';
import '../../campaign/domain/sudoku_variant.dart';
import '../../settings/domain/settings_model.dart';

export 'defeat_reason.dart';
export 'game_session.dart' show GameSession;

enum GameStatus { playing, won, lost }

enum HintResult { applied, noSelection, ignored, noHints, limitReached }


class SudokuCell {
  final int row;
  final int col;
  final int value;
  final int solution;
  final bool isFixed;
  final Set<int> notes;
  final bool noteConflict;

  const SudokuCell({
    required this.row,
    required this.col,
    required this.value,
    required this.solution,
    this.isFixed = false,
    this.notes = const {},
    this.noteConflict = false,
  });

  bool get isError => value != 0 && value != solution;
  bool get isEmpty => value == 0;

  SudokuCell copyWith({int? value, Set<int>? notes, bool? noteConflict}) =>
      SudokuCell(
        row: row,
        col: col,
        value: value ?? this.value,
        solution: solution,
        isFixed: isFixed,
        notes: notes ?? this.notes,
        noteConflict: noteConflict ?? this.noteConflict,
      );
}

class Move {
  final int row;
  final int col;
  final int oldValue;
  final int newValue;
  final DateTime timestamp;
  final Set<int> oldNotes;
  final Set<int> newNotes;

  const Move({
    required this.row,
    required this.col,
    required this.oldValue,
    required this.newValue,
    required this.timestamp,
    required this.oldNotes,
    required this.newNotes,
  });
}

class GameState {
  final GameSession? session;

  final int? selectedRow;
  final int? selectedCol;
  final bool pencilMode;
  final bool advancedNotesEnabled;
  final List<Move> undoStack;
  final bool isLoading;
  final int remainingHints;
  final int usedHints;
  final int? lockedNumber;
  final bool completedWithAutocomplete;

  final Map<int, int> completedDigits;

  final Set<int> completedRows;
  final Set<int> completedCols;
  final Set<int> completedBlocks;

  final int animationEventId;

  final int correctStreak;
  final int maxCombo;
  final int pauseCount;

  final int totalMoves;
  final int correctMoves;

  final Map<int, int> cellTimeMs;
  final int noteUsageCount;
  final int autoCompleteUsed;
  final int restartCount;
  final Map<int, Set<int>>? manualNotes;
  final bool advancedNotesUnlockedForRun;
  final String? errorMessage;

  /// Limits of the campaign level being played (mistakes, hints, notes,
  /// countdown, fog and the boss mechanics). Null outside the campaign.
  final CampaignLevelRules? rules;

  /// Set when the game was lost.
  final DefeatReason? defeatReason;

  /// Milliseconds of "freeze time" left: the clock does not run while it lasts.
  final int freezeMs;

  /// Mistakes the player can still make without them counting (error shield).
  final int mistakeShields;

  /// Seconds added to the countdown (a revive after a time out).
  final int timeBonusSeconds;

  /// What was used in this game: they limit it and lower the score.
  final int shieldsUsed;
  final int freezesUsed;
  final int revivesUsed;
  final int boughtHintsUsed;

  /// Least demanding assist mode used in any move of this game.
  final AssistMode? rewardMode;

  /// A shield or a revive means the game was not won clean.
  bool get boosterAssisted => shieldsUsed > 0 || revivesUsed > 0;

  /// Seconds left on the countdown of a time attack boss, or null when the
  /// level has none.
  int? get countdownRemaining {
    final limit = rules?.timeLimitSeconds;
    if (limit == null) return null;
    final left = limit + timeBonusSeconds - elapsedSeconds;
    return left < 0 ? 0 : left;
  }

  List<List<SudokuCell>> get board {
    if (session == null) return _emptyBoard();
    final cfg = session!.config;
    final size = cfg.boardSize;

    final conflicts = advancedNotesEnabled
        ? NoteHelpers.findConflicts(session!.notes, session!.currentBoard, config: cfg)
        : <int, Set<int>>{};
    return List.generate(size, (r) {
      return List.generate(size, (c) {
        final idx = r * size + c;
        final val = session!.currentBoard[idx];
        final sol = session!.solution[idx];
        final notes = session!.notes[idx] ?? const {};
        final cellConflicts = conflicts[idx];
        final hasConflict = advancedNotesEnabled &&
            cellConflicts != null &&
            cellConflicts.intersection(notes).isNotEmpty;
        return SudokuCell(
          row: r,
          col: c,
          value: val,
          solution: sol,
          isFixed: session!.fixedCells.contains(idx),
          notes: notes,
          noteConflict: hasConflict,
        );
      });
    });
  }

  bool get errorsVisible => true;

  String get boardId => session?.boardId ?? '';
  String get difficulty => session?.difficulty ?? '';
  int get errors => session?.mistakes ?? 0;
  int get hintsUsed => session?.hintsUsed ?? 0;
  int get retries => session?.retries ?? 0;
  int get continuesUsed => session?.continuesUsed ?? 0;
  int get elapsedSeconds => session?.elapsed.inSeconds ?? 0;
  bool get isPaused => session?.paused ?? false;
  GameStatus get status => session?.status ?? GameStatus.playing;

  SessionStats get sessionStats {
    final cfg = session?.config ?? BoardConfig.normal9;
    final total = cfg.totalCells;
    final remaining = session == null ? total : session!.currentBoard.where((v) => v == 0).length;
    final filled = total - remaining;
    return SessionStats(
      elapsedSeconds: elapsedSeconds,
      errors: errors,
      remainingCells: remaining,
      completionPercent: session == null ? 0.0 : filled / total * 100.0,
      remainingHints: remainingHints,
      currentStreak: correctStreak,
      currentCombo: correctStreak,
      accuracy: totalMoves == 0 ? 1.0 : correctMoves / totalMoves,
      totalMoves: totalMoves,
      correctMoves: correctMoves,
    );
  }

  const GameState({
    this.session,
    this.selectedRow,
    this.selectedCol,
    this.pencilMode = false,
    this.advancedNotesEnabled = false,
    this.undoStack = const [],
    this.isLoading = false,
    this.remainingHints = 3,
    this.usedHints = 0,
    this.lockedNumber,
    this.completedWithAutocomplete = false,
    this.completedDigits = const {},
    this.completedRows = const {},
    this.completedCols = const {},
    this.completedBlocks = const {},
    this.animationEventId = 0,
    this.correctStreak = 0,
    this.maxCombo = 0,
    this.pauseCount = 0,
    this.totalMoves = 0,
    this.correctMoves = 0,
    this.cellTimeMs = const {},
    this.noteUsageCount = 0,
    this.autoCompleteUsed = 0,
    this.restartCount = 0,
    this.manualNotes,
    this.advancedNotesUnlockedForRun = false,
    this.errorMessage,
    this.rules,
    this.defeatReason,
    this.freezeMs = 0,
    this.mistakeShields = 0,
    this.timeBonusSeconds = 0,
    this.shieldsUsed = 0,
    this.freezesUsed = 0,
    this.revivesUsed = 0,
    this.boughtHintsUsed = 0,
    this.rewardMode,
  });

  factory GameState.loading(String difficulty) =>
      const GameState(isLoading: true);

  /// What consumables gave this game, for the saved games. Without it, closing
  /// the app would lose an item the player already spent.
  Map<String, int> get boosters => {
        'mistakeShields': mistakeShields,
        'freezeMs': freezeMs,
        'timeBonusSeconds': timeBonusSeconds,
        'shieldsUsed': shieldsUsed,
        'freezesUsed': freezesUsed,
        'revivesUsed': revivesUsed,
        'boughtHintsUsed': boughtHintsUsed,
        if (rewardMode != null) 'rewardMode': rewardMode!.index,
      };

  /// This state with the [boosters] of a saved game; old saves have none.
  GameState withBoosters(Map<String, dynamic> saved) => copyWith(
        mistakeShields: saved['mistakeShields'] as int? ?? 0,
        freezeMs: saved['freezeMs'] as int? ?? 0,
        timeBonusSeconds: saved['timeBonusSeconds'] as int? ?? 0,
        shieldsUsed: saved['shieldsUsed'] as int? ?? 0,
        freezesUsed: saved['freezesUsed'] as int? ?? 0,
        revivesUsed: saved['revivesUsed'] as int? ?? 0,
        boughtHintsUsed: saved['boughtHintsUsed'] as int? ?? 0,
        rewardMode: saved['rewardMode'] == null
            ? null
            : AssistMode.values[saved['rewardMode'] as int],
      );

  GameState copyWith({
    AssistMode? rewardMode,
    GameSession? session,
    bool clearSession = false,
    int? selectedRow,
    int? selectedCol,
    bool clearSelection = false,
    bool? pencilMode,
    bool? advancedNotesEnabled,
    List<Move>? undoStack,
    bool? isLoading,
    int? remainingHints,
    int? usedHints,
    int? lockedNumber,
    bool clearLockedNumber = false,
    bool? completedWithAutocomplete,
    Map<int, int>? completedDigits,
    Set<int>? completedRows,
    Set<int>? completedCols,
    Set<int>? completedBlocks,
    int? animationEventId,
    int? correctStreak,
    int? maxCombo,
    int? pauseCount,
    int? totalMoves,
    int? correctMoves,
    Map<int, int>? cellTimeMs,
    int? noteUsageCount,
    int? autoCompleteUsed,
    Map<int, Set<int>>? manualNotes,
    bool? advancedNotesUnlockedForRun,
    String? errorMessage,
    CampaignLevelRules? rules,
    DefeatReason? defeatReason,
    bool clearDefeatReason = false,
    int? freezeMs,
    int? mistakeShields,
    int? timeBonusSeconds,
    int? shieldsUsed,
    int? freezesUsed,
    int? revivesUsed,
    int? boughtHintsUsed,
  }) {
    return GameState(
      rewardMode: rewardMode ?? this.rewardMode,
      session: clearSession ? null : (session ?? this.session),
      selectedRow: clearSelection ? null : (selectedRow ?? this.selectedRow),
      selectedCol: clearSelection ? null : (selectedCol ?? this.selectedCol),
      pencilMode: pencilMode ?? this.pencilMode,
      advancedNotesEnabled: advancedNotesEnabled ?? this.advancedNotesEnabled,
      undoStack: undoStack ?? this.undoStack,
      isLoading: isLoading ?? this.isLoading,
      remainingHints: remainingHints ?? this.remainingHints,
      usedHints: usedHints ?? this.usedHints,
      lockedNumber: clearLockedNumber
          ? null
          : (lockedNumber ?? this.lockedNumber),
      completedWithAutocomplete:
          completedWithAutocomplete ?? this.completedWithAutocomplete,
      completedDigits: completedDigits ?? this.completedDigits,
      completedRows: completedRows ?? this.completedRows,
      completedCols: completedCols ?? this.completedCols,
      completedBlocks: completedBlocks ?? this.completedBlocks,
      animationEventId: animationEventId ?? this.animationEventId,
      correctStreak: correctStreak ?? this.correctStreak,
      maxCombo: maxCombo ?? this.maxCombo,
      pauseCount: pauseCount ?? this.pauseCount,
      totalMoves: totalMoves ?? this.totalMoves,
      correctMoves: correctMoves ?? this.correctMoves,
      cellTimeMs: cellTimeMs ?? this.cellTimeMs,
      noteUsageCount: noteUsageCount ?? this.noteUsageCount,
      autoCompleteUsed: autoCompleteUsed ?? this.autoCompleteUsed,
      manualNotes: manualNotes ?? this.manualNotes,
      advancedNotesUnlockedForRun:
          advancedNotesUnlockedForRun ?? this.advancedNotesUnlockedForRun,
      errorMessage: errorMessage ?? this.errorMessage,
      rules: rules ?? this.rules,
      defeatReason: clearDefeatReason ? null : (defeatReason ?? this.defeatReason),
      freezeMs: freezeMs ?? this.freezeMs,
      mistakeShields: mistakeShields ?? this.mistakeShields,
      timeBonusSeconds: timeBonusSeconds ?? this.timeBonusSeconds,
      shieldsUsed: shieldsUsed ?? this.shieldsUsed,
      freezesUsed: freezesUsed ?? this.freezesUsed,
      revivesUsed: revivesUsed ?? this.revivesUsed,
      boughtHintsUsed: boughtHintsUsed ?? this.boughtHintsUsed,
    );
  }

  GameState clearSelection() => copyWith(clearSelection: true);
  GameState select(int row, int col) =>
      copyWith(selectedRow: row, selectedCol: col);

  List<List<SudokuCell>> _emptyBoard() {
    final size = session?.config.boardSize ?? 9;
    return List.generate(
      size,
      (r) => List.generate(
        size,
        (c) => SudokuCell(row: r, col: c, value: 0, solution: 0),
      ),
    );
  }
}
