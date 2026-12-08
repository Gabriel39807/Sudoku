import '../../../l10n/l10n.dart';
import '../domain/lesson.dart';
import '../domain/lesson_category.dart';
import '../domain/technique_finder.dart';
import 'lesson_builder.dart';

/// Board data for visual demos + interactive practice.
class _BoardDef {
  final List<int> board;
  final Map<int, Set<int>> cand;
  final List<CellHighlight> hl;
  final List<BoardArrow> arrows;
  final List<CellElimination> elims;
  final List<int> cells;  // answer for tapCells exercise
  final List<int> values; // answer for tapCandidate exercise

  const _BoardDef({
    required this.board,
    this.cand = const {},
    this.hl = const [],
    this.arrows = const [],
    this.elims = const [],
    required this.cells,
    required this.values,
  });
}

/// A lesson that builds its boards the first time it is opened: searching the
/// positions is too slow to do for every lesson when the academy opens.
// The late fields override the base ones on purpose, to stay lazy.
// ignore_for_file: overridden_fields
class _GeneratedTechnique extends LessonTechnique {
  final TechniqueKind kind;

  _GeneratedTechnique(LessonTechnique base, this.kind) : super.from(base);

  // The texts are written for the language of the moment, so each language has
  // its own copy; building one is slow (it searches real positions), so it is kept.
  final _steps = <String, List<LessonStep>>{};
  final _exercises = <String, List<LessonExercise>>{};

  @override
  List<LessonStep> get demonstration =>
      _steps.putIfAbsent(currentL10n.localeName, () => LessonBuilder.demonstration(kind));

  @override
  List<LessonExercise> get exercises =>
      _exercises.putIfAbsent(currentL10n.localeName, () => LessonBuilder.exercises(kind));

  @override
  bool get hasInteractiveBoard => true;

  @override
  bool get hasExercises => true;
}

/// Registry of all 65 techniques with exercise bank (3-phase).
class LessonTechniqueRegistry {
  // ══════════════════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════════════════

  static LessonExercise _ex({
    required PracticeType type,
    required String question,
    List<int> board = const [],
    Map<int, Set<int>> candidates = const {},
    List<CellHighlight> highlights = const [],
    List<CellElimination> eliminations = const [],
    List<BoardArrow> arrows = const [],
    required dynamic answer,
    String correct = '',
    String incorrect = '',
    List<int>? allowed,
    Map<String, String> args = const {},
  }) =>
      LessonExercise(
        type: type,
        question: question,
        questionArgs: args,
        boardValues: board,
        candidates: candidates,
        highlights: highlights,
        eliminations: eliminations,
        arrows: arrows,
        correctAnswer: answer,
        feedbackCorrect: correct.isEmpty ? '¡Correcto!' : correct,
        feedbackIncorrect: incorrect.isEmpty ? 'Intenta de nuevo.' : incorrect,
        allowedTargets: allowed ?? const [],
      );

  // ══════════════════════════════════════════════════════════════════
  // SHARED BOARDS WITH DEMO + PRACTICE DATA
  // ══════════════════════════════════════════════════════════════════

  static const _cb = [
    5,3,0,0,7,0,0,0,0,
    6,0,0,1,9,5,0,0,0,
    0,9,8,0,0,0,0,6,0,
    8,0,0,0,6,0,0,0,3,
    4,0,0,8,0,3,0,0,1,
    7,0,0,0,2,0,0,0,6,
    0,6,0,0,0,0,2,8,0,
    0,0,0,4,1,9,0,0,5,
    0,0,0,0,8,0,0,7,9,
  ];

  static const _empty = [
    0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,
  ];

  static final _bdNakedSingle = _BoardDef(
    board: _cb, cand: {40: {3, 6}},
    hl: [CellHighlight(cellIndex: 40, color: 'warning')],
    arrows: [], elims: [CellElimination(cellIndex: 40, candidate: 3)],
    cells: [40], values: [6],
  );

  static final _bdHiddenSingle = _BoardDef(
    board: _cb,
    hl: [CellHighlight(cellIndex: 0, color: 'info'), CellHighlight(cellIndex: 13, color: 'info'), CellHighlight(cellIndex: 75, color: 'info'), CellHighlight(cellIndex: 3, color: 'success')],
    arrows: [BoardArrow(fromIndex: 0, toIndex: 3), BoardArrow(fromIndex: 13, toIndex: 3), BoardArrow(fromIndex: 75, toIndex: 3)],
    cells: [3], values: [5],
  );

  static final _bdNakedPair = _BoardDef(
    board: _cb,
    cand: {3: {1, 4}, 5: {1, 4}, 2: {1, 2, 4, 8}, 6: {1, 2, 4, 8, 9}},
    hl: [CellHighlight(cellIndex: 3, color: 'warning'), CellHighlight(cellIndex: 5, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 3, toIndex: 5)],
    elims: [CellElimination(cellIndex: 2, candidate: 1), CellElimination(cellIndex: 2, candidate: 4), CellElimination(cellIndex: 6, candidate: 1), CellElimination(cellIndex: 6, candidate: 4)],
    cells: [3, 5], values: [1, 4],
  );

  static final _bdXWing = _BoardDef(
    board: _cb,
    cand: {11: {2, 3, 4}, 14: {3, 4, 8}, 56: {1, 3, 4, 5}, 59: {3, 5, 7}},
    hl: [CellHighlight(cellIndex: 11, color: 'warning'), CellHighlight(cellIndex: 14, color: 'warning'), CellHighlight(cellIndex: 56, color: 'warning'), CellHighlight(cellIndex: 59, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 11, toIndex: 14), BoardArrow(fromIndex: 56, toIndex: 59), BoardArrow(fromIndex: 11, toIndex: 56), BoardArrow(fromIndex: 14, toIndex: 59)],
    elims: [CellElimination(cellIndex: 2, candidate: 3), CellElimination(cellIndex: 4, candidate: 3), CellElimination(cellIndex: 6, candidate: 3), CellElimination(cellIndex: 7, candidate: 3)],
    cells: [11, 14, 56, 59], values: [3],
  );

  static final _bdXYWing = _BoardDef(
    board: _empty, cand: {2: {1, 8}, 29: {1, 5}, 32: {5, 8}},
    hl: [CellHighlight(cellIndex: 29, color: 'primary'), CellHighlight(cellIndex: 2, color: 'info'), CellHighlight(cellIndex: 32, color: 'info')],
    arrows: [BoardArrow(fromIndex: 29, toIndex: 2), BoardArrow(fromIndex: 29, toIndex: 32)],
    cells: [2, 29, 32], values: [8],
  );

  static final _bdSkyscraper = _BoardDef(
    board: _empty, cand: {18: {5, 7}, 21: {7, 9}, 45: {2, 7}, 50: {7, 8}},
    hl: [CellHighlight(cellIndex: 18, color: 'primary'), CellHighlight(cellIndex: 21, color: 'primary'), CellHighlight(cellIndex: 45, color: 'primary'), CellHighlight(cellIndex: 50, color: 'primary')],
    arrows: [BoardArrow(fromIndex: 21, toIndex: 45), BoardArrow(fromIndex: 21, toIndex: 18), BoardArrow(fromIndex: 50, toIndex: 45)],
    elims: [CellElimination(cellIndex: 21, candidate: 7), CellElimination(cellIndex: 21, candidate: 7)],
    cells: [18, 21, 45, 50], values: [7],
  );

  static final _bdNakedTriple = _BoardDef(
    board: _empty, cand: {0: {1, 4, 7}, 1: {1, 4}, 2: {4, 7}, 3: {1, 2, 3, 5}, 4: {2, 3, 5, 6}},
    hl: [CellHighlight(cellIndex: 0, color: 'warning'), CellHighlight(cellIndex: 1, color: 'warning'), CellHighlight(cellIndex: 2, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 0, toIndex: 1), BoardArrow(fromIndex: 1, toIndex: 2)],
    cells: [0, 1, 2], values: [1, 4, 7],
  );

  static final _bdYWing = _BoardDef(
    board: _empty, cand: {0: {2, 5}, 9: {2, 8}, 18: {5, 8}},
    hl: [CellHighlight(cellIndex: 0, color: 'primary'), CellHighlight(cellIndex: 9, color: 'info'), CellHighlight(cellIndex: 18, color: 'info')],
    arrows: [BoardArrow(fromIndex: 0, toIndex: 9), BoardArrow(fromIndex: 0, toIndex: 18)],
    cells: [0, 9, 18], values: [8],
  );

  static final _bdSwordfish = _BoardDef(
    board: _empty,
    cand: {1: {2, 6}, 4: {2, 5}, 7: {2, 9}, 28: {2, 3}, 31: {2, 7}, 34: {2, 4}, 55: {2, 1}, 58: {2, 8}, 61: {2, 6}},
    hl: [CellHighlight(cellIndex: 1, color: 'warning'), CellHighlight(cellIndex: 4, color: 'warning'), CellHighlight(cellIndex: 7, color: 'warning'), CellHighlight(cellIndex: 28, color: 'warning'), CellHighlight(cellIndex: 31, color: 'warning'), CellHighlight(cellIndex: 34, color: 'warning'), CellHighlight(cellIndex: 55, color: 'warning'), CellHighlight(cellIndex: 58, color: 'warning'), CellHighlight(cellIndex: 61, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 1, toIndex: 28), BoardArrow(fromIndex: 28, toIndex: 55), BoardArrow(fromIndex: 4, toIndex: 31), BoardArrow(fromIndex: 31, toIndex: 58), BoardArrow(fromIndex: 7, toIndex: 34), BoardArrow(fromIndex: 34, toIndex: 61)],
    cells: [1, 4, 7, 28, 31, 34, 55, 58, 61], values: [2],
  );

  static final _bdPointingPairs = _BoardDef(
    board: _empty, cand: {9: {4, 7}, 10: {4, 5}, 11: {4, 8}},
    hl: [CellHighlight(cellIndex: 9, color: 'warning'), CellHighlight(cellIndex: 10, color: 'warning'), CellHighlight(cellIndex: 11, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 9, toIndex: 10), BoardArrow(fromIndex: 10, toIndex: 11)],
    cells: [9, 10, 11], values: [4],
  );

  static final _bdBoxLine = _BoardDef(
    board: _empty, cand: {27: {6, 7}, 36: {6, 9}, 45: {6, 8}},
    hl: [CellHighlight(cellIndex: 27, color: 'warning'), CellHighlight(cellIndex: 36, color: 'warning'), CellHighlight(cellIndex: 45, color: 'warning')],
    arrows: [BoardArrow(fromIndex: 27, toIndex: 36), BoardArrow(fromIndex: 36, toIndex: 45)],
    cells: [27, 36, 45], values: [6],
  );

  static final _bdRemotePairs = _BoardDef(
    board: _empty, cand: {0: {3, 7}, 10: {3, 7}, 20: {3, 7}, 30: {3, 7}},
    hl: [CellHighlight(cellIndex: 0, color: 'warning'), CellHighlight(cellIndex: 10, color: 'info'), CellHighlight(cellIndex: 20, color: 'warning'), CellHighlight(cellIndex: 30, color: 'info')],
    arrows: [BoardArrow(fromIndex: 0, toIndex: 10), BoardArrow(fromIndex: 10, toIndex: 20), BoardArrow(fromIndex: 20, toIndex: 30)],
    cells: [0, 10, 20, 30], values: [3, 7],
  );

  static final _allBoardDefs = <String, _BoardDef>{
    'naked_single': _bdNakedSingle,
    'hidden_single': _bdHiddenSingle,
    'naked_pair': _bdNakedPair,
    'x_wing': _bdXWing,
    'xy_wing': _bdXYWing,
    'skyscraper': _bdSkyscraper,
    'naked_triple': _bdNakedTriple,
    'y_wing': _bdYWing,
    'swordfish': _bdSwordfish,
    'pointing_pairs': _bdPointingPairs,
    'box_line': _bdBoxLine,
    'remote_pairs': _bdRemotePairs,
  };

  /// 3 visual demo steps from a [_BoardDef].
  static List<LessonStep> _demo3(_BoardDef b) => [
    LessonStep(title: 'Identifica el patrón', description: 'Observa las celdas destacadas en el tablero.', boardValues: b.board, candidates: b.cand, highlights: b.hl),
    LessonStep(title: 'Conexión del patrón', description: 'Así se relacionan las celdas entre sí.', boardValues: b.board, candidates: b.cand, highlights: b.hl, arrows: b.arrows),
    LessonStep(title: 'Resultado', description: 'Estos candidatos pueden eliminarse.', boardValues: b.board, candidates: b.cand, eliminations: b.elims, highlights: b.hl),
  ];

  /// Interactive practice exercises (tapCells + tapCandidate) from a [_BoardDef].
  static List<LessonExercise> _practiceExs(_BoardDef b, String name) => [
    _ex(
      type: PracticeType.tapCells,
      question: 'Toca las celdas que forman el patrón de {name}.',
      args: {'name': name},
      board: b.board, candidates: b.cand, highlights: b.hl,
      answer: b.cells, allowed: b.cells,
      correct: '¡Correcto! Has identificado las celdas del patrón.',
      incorrect: 'Observa bien las celdas destacadas en la demostración.',
    ),
    _ex(
      type: PracticeType.tapCandidate,
      question: b.values.length > 1
          ? '¿Qué números se eliminan con {name}? Tócalos.'
          : '¿Qué número se elimina con {name}? Tócalo.',
      args: {'name': name},
      board: b.board, candidates: b.cand, highlights: b.hl,
      answer: b.values,
      correct: b.values.length > 1
          ? '¡Correcto! Los números se eliminan correctamente.'
          : '¡Correcto! El número se elimina correctamente.',
      incorrect: 'Revisa qué candidatos elimina esta técnica.',
    ),
  ];

  static List<LessonExercise> _practiceFrom(String key, String name) =>
      _practiceExs(_allBoardDefs[key]!, name);

  // ══════════════════════════════════════════════════════════════════
  // TECHNIQUE LIST
  // ══════════════════════════════════════════════════════════════════

  /// Lessons whose practice comes from real, verified puzzle positions.
  static const coveredKinds = <String, TechniqueKind>{
    'full_house': TechniqueKind.fullHouse,
    'last_remaining_cell': TechniqueKind.fullHouse,
    'counting_1to9': TechniqueKind.fullHouse,
    'naked_single': TechniqueKind.nakedSingle,
    'pencil_marks_intro': TechniqueKind.nakedSingle,
    'hidden_single': TechniqueKind.hiddenSingle,
    'cross_hatching': TechniqueKind.hiddenSingle,
    'scanning': TechniqueKind.hiddenSingle,
    'lone_number': TechniqueKind.hiddenSingle,
    'pointing_pairs': TechniqueKind.pointing,
    'locked_candidates': TechniqueKind.pointing,
    'box_line_reduction': TechniqueKind.claiming,
    'box_line_reduction_basic': TechniqueKind.claiming,
    'intersection_removal': TechniqueKind.claiming,
    'naked_pair': TechniqueKind.nakedPair,
    'hidden_pair': TechniqueKind.hiddenPair,
    'naked_triple': TechniqueKind.nakedTriple,
    'hidden_triple': TechniqueKind.hiddenTriple,
    'naked_quad': TechniqueKind.nakedQuad,
    'hidden_quad': TechniqueKind.hiddenQuad,
    'x_wing_basic': TechniqueKind.xWing,
    'x_wing_advanced': TechniqueKind.xWing,
    'swordfish_basic': TechniqueKind.swordfish,
    'swordfish': TechniqueKind.swordfish,
    'jellyfish': TechniqueKind.jellyfish,
    'y_wing_basic': TechniqueKind.xyWing,
    'xy_wing': TechniqueKind.xyWing,
    'xyz_wing': TechniqueKind.xyzWing,
    'skyscraper': TechniqueKind.skyscraper,
    'string_kite': TechniqueKind.stringKite,
    'turbot_fish': TechniqueKind.turbotFish,
    'empty_rectangle': TechniqueKind.emptyRectangle,
    'w_wing': TechniqueKind.wWing,
    'remote_pairs': TechniqueKind.remotePairs,
    'simple_coloring': TechniqueKind.coloringTrap,
    'simple_coloring_advanced': TechniqueKind.coloringWrap,
    'xy_chain': TechniqueKind.xyChain,
    'x_cycle': TechniqueKind.xCycle,
    'nishio': TechniqueKind.nishio,
    'bowman_bingo': TechniqueKind.bowmanBingo,
    'trial_and_error': TechniqueKind.trialAndError,
    'forcing_chain': TechniqueKind.forcingChain,
    'dynamic_forcing_chains': TechniqueKind.dynamicForcing,
    'template': TechniqueKind.template,
    'pattern_overlay': TechniqueKind.patternOverlay,
    'als_basics': TechniqueKind.alsBasics,
    'als_xz': TechniqueKind.alsXz,
    'aic_basics': TechniqueKind.aicBasics,
    'aic_full': TechniqueKind.aicFull,
    'nice_loops_basics': TechniqueKind.niceLoopBasics,
    'nice_loops_full': TechniqueKind.niceLoopFull,
    'unique_rectangle': TechniqueKind.uniqueRectangle,
    'bug_plus_one': TechniqueKind.bugPlusOne,
    'finned_x_wing': TechniqueKind.finnedXWing,
    'wxyz_wing': TechniqueKind.wxyzWing,
    'multiple_colors': TechniqueKind.multipleColors,
    'grouped_x_cycles': TechniqueKind.groupedChain,
    'grouped_aic': TechniqueKind.groupedAic,
    'death_blossom': TechniqueKind.deathBlossom,
    'kraken_fish': TechniqueKind.krakenFish,
    'sue_de_coq': TechniqueKind.sueDeCoq,
    'mug': TechniqueKind.mug,
    'gurths_symmetrical': TechniqueKind.gurth,
  };

  static final List<LessonTechnique> _all = List.unmodifiable([
    for (final lesson in _written) _withRealPractice(lesson),
  ]);

  static List<LessonTechnique> all() => _all;

  static LessonTechnique _withRealPractice(LessonTechnique lesson) {
    final kind = coveredKinds[lesson.id];
    if (kind == null) return lesson;
    return _GeneratedTechnique(lesson, kind);
  }

  static List<LessonTechnique> get _written => [
    _nakedSingle,
    _hiddenSingle,
    _fullHouse,
    _lastRemainingCell,
    _crossHatching,
    _scanning,
    _loneNumber,
    _pencilMarksIntro,
    _counting1to9,
    _boxLineReductionBasic,
    _nakedPair,
    _hiddenPair,
    _pointingPairs,
    _boxLineReduction,
    _nakedTriple,
    _hiddenTriple,
    _xWingBasic,
    _swordfishBasic,
    _lockedCandidates,
    _intersectionRemoval,
    _nakedQuad,
    _hiddenQuad,
    _yWingBasic,
    _simpleColoring,
    _remotePairs,
    _xWingAdvanced,
    _swordfish,
    _jellyfish,
    _xyWing,
    _xyzWing,
    _wWing,
    _skyscraper,
    _stringKite,
    _emptyRectangle,
    _turbotFish,
    _simpleColoringAdvanced,
    _multipleColors,
    _aicBasics,
    _niceLoopsBasics,
    _groupedXCycles,
    _uniqueRectangle,
    _bugPlusOne,
    _finnedXWing,
    _wxyzWing,
    _aicFull,
    _niceLoopsFull,
    _xyChain,
    _xCycle,
    _groupedAIC,
    _alsBasics,
    _alsXZ,
    _deathBlossom,
    _forcingChain,
    _dynamicForcingChains,
    _sueDeCoq,
    _nishio,
    _bowmanBingo,
    _template,
    _patternOverlay,
    _trialAndError,
    _krakenFish,
    _exocet,
    _skLoop,
    _mug,
    _gurthsSymmetrical,
  ];

  static LessonTechnique? byId(String id) {
    try {
      return all().firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<LessonTechnique> byCategory(LessonCategory cat) =>
      all().where((t) => t.category == cat).toList();

  // ══════════════════════════════════════════════════════════════════
  // BEGINNER
  // ══════════════════════════════════════════════════════════════════

  static final _nakedSingle = LessonTechnique(
    id: 'naked_single',
    name: 'Celda Visible (Naked Single)',
    description: 'Cuando una celda tiene un solo candidato, ese número debe ir ahí.',
    whatItSolves: 'Determina el único valor posible de una celda.',
    whenToUse: 'Apenas completas las notas. Si ves un solo candidato, colócalo.',
    category: LessonCategory.beginner,
    orderInCategory: 1,
    explanation:
        'La técnica más básica. Después de anotar candidatos, algunas celdas '
        'quedan con un SOLO candidato. Ese número va ahí obligatoriamente.',
    demonstration: _demoNakedSingle(),
    exercises: [
      _ex(
        type: PracticeType.tapCell,
        question: '¿Qué celda tiene un solo candidato posible? Tócala.',
        board: _cb, candidates: {40: {3, 6}},
        highlights: [CellHighlight(cellIndex: 40, color: 'warning')],
        answer: [40],
        allowed: [40],
        correct: '¡Correcto! La celda (4,4) solo puede ser 6.',
        incorrect: 'Busca la celda que tiene un solo candidato marcado.',
      ),
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué número debe ir en la celda destacada? Tócalo.',
        board: _cb, candidates: {40: {6}},
        highlights: [CellHighlight(cellIndex: 40, color: 'primary')],
        answer: [6],
        correct: '¡Es 6! El 3 fue eliminado por la fila.',
        incorrect: 'Revisa los candidatos de la celda.',
      ),
    ],
  );

  static final _hiddenSingle = LessonTechnique(
    id: 'hidden_single',
    name: 'Oculto (Hidden Single)',
    description: 'Un número solo puede ir en UNA celda dentro de una unidad.',
    whatItSolves: 'Coloca un número cuando es la única posición posible.',
    whenToUse: 'Examina cada unidad. Si un número solo aparece una vez, esa es.',
    category: LessonCategory.beginner,
    orderInCategory: 2,
    explanation:
        'La celda puede tener VARIOS candidatos, pero para un número específico '
        'solo una celda en la unidad es posible.',
    demonstration: _demoHiddenSingle(),
    exercises: [
      _ex(
        type: PracticeType.tapCell,
        question: '¿En qué celda debe ir el 5 en la caja superior derecha?',
        board: _bdHiddenSingle.board,
        candidates: _bdHiddenSingle.cand,
        highlights: [CellHighlight(cellIndex: 3, color: 'warning')],
        answer: [3], allowed: [3, 4, 5, 12, 14, 21, 22, 23],
        correct: '¡Correcto! Solo la celda (0,3) puede tener el 5 en esa caja.',
        incorrect: 'Mira: el 5 ya está en fila 0 col 0, fila 1 col 5 y col 3.',
      ),
      _ex(
        type: PracticeType.tapCell,
        question: 'Toca la celda que muestra las 3 pistas que definen el Oculto.',
        board: _bdHiddenSingle.board,
        candidates: _bdHiddenSingle.cand,
        highlights: [
          CellHighlight(cellIndex: 0, color: 'info'),
          CellHighlight(cellIndex: 13, color: 'info'),
          CellHighlight(cellIndex: 75, color: 'info'),
        ],
        answer: [3], allowed: [0, 3, 13, 75],
        correct: '¡Exacto! Esas 3 pistas reducen a una sola celda posible.',
        incorrect: 'La celda que recibe las 3 pistas es la solución.',
      ),
    ],
  );

  static final _fullHouse = LessonTechnique(
    id: 'full_house',
    name: 'Casa Llena (Full House)',
    description: 'Cuando en una unidad solo queda una celda vacía, debe ser el número faltante.',
    whatItSolves: 'Completa la última celda vacía de cualquier unidad.',
    whenToUse: 'Siempre que una fila/columna/caja tenga 8 números colocados.',
    category: LessonCategory.beginner,
    orderInCategory: 3,
    explanation:
        'La técnica más obvia: 8 números colocados → el noveno es el que falta. No requiere notas.',
    demonstration: _demoFullHouse(),
    exercises: _practiceFrom('naked_single', 'Celda Visible'),
  );

  static final _lastRemainingCell = LessonTechnique(
    id: 'last_remaining_cell',
    name: 'Última Celda (Last Remaining Cell)',
    description: 'Identifica qué número falta en una unidad contando lo colocado.',
    whatItSolves: 'Completa la celda con el número faltante.',
    whenToUse: 'Cuando hay muchos números colocados.',
    category: LessonCategory.beginner,
    orderInCategory: 4,
    explanation: 'Variante de Casa Llena. Cuentas mentalmente del 1 al 9 para ver cuál falta.',
    demonstration: _demo3(_bdHiddenSingle),
    exercises: _practiceFrom('hidden_single', 'Oculto'),
  );

  static final _crossHatching = LessonTechnique(
    id: 'cross_hatching',
    name: 'Cruce (Cross-Hatching)',
    description: 'Usas filas y columnas que cruzan una caja para eliminar posiciones.',
    whatItSolves: 'Reduce posiciones posibles de un número dentro de una caja.',
    whenToUse: 'Al comenzar un puzzle, especialmente en niveles fáciles.',
    category: LessonCategory.beginner,
    orderInCategory: 5,
    explanation: 'Técnica visual: miras filas y columnas que pasan por una caja. Donde ya está el número, descartas.',
    demonstration: _demo3(_bdPointingPairs),
    exercises: _practiceFrom('pointing_pairs', 'Pares Apuntadores'),
  );

  static final _scanning = LessonTechnique(
    id: 'scanning',
    name: 'Escaneo (Scanning)',
    description: 'Recorres visualmente filas y columnas buscando dónde puede ir un número.',
    whatItSolves: 'Primera pasada para colocar números con la información disponible.',
    whenToUse: 'Siempre que empieces un puzzle nuevo.',
    category: LessonCategory.beginner,
    orderInCategory: 6,
    explanation: 'Miras el tablero y buscas números que aparezcan muchas veces. No hay reglas fijas — es un hábito visual.',
    demonstration: _demo3(_bdNakedSingle),
    exercises: _practiceFrom('naked_single', 'Celda Visible'),
  );

  static final _loneNumber = LessonTechnique(
    id: 'lone_number',
    name: 'Número Solitario',
    description: 'Cuando un número aparece como único candidato de ese valor en una unidad.',
    whatItSolves: 'Variante del Oculto con notas parciales.',
    whenToUse: 'Útil con notas parciales.',
    category: LessonCategory.beginner,
    orderInCategory: 7,
    explanation: 'Similar al Oculto: si un número solo puede ir en una celda, esa celda lo contiene.',
    demonstration: _demo3(_bdHiddenSingle),
    exercises: _practiceFrom('hidden_single', 'Oculto'),
  );

  static final _pencilMarksIntro = LessonTechnique(
    id: 'pencil_marks_intro',
    name: 'Introducción a las notas',
    description: 'Anotaciones de todos los candidatos posibles para cada celda vacía.',
    whatItSolves: 'Base para todas las técnicas avanzadas.',
    whenToUse: 'Siempre que estés bloqueado.',
    category: LessonCategory.beginner,
    orderInCategory: 8,
    explanation: 'Sin notas no puedes ver patrones como pares, triples o X-Wing.',
    demonstration: _demo3(_bdNakedSingle),
    exercises: _practiceFrom('naked_single', 'Celda Visible'),
  );

  static final _counting1to9 = LessonTechnique(
    id: 'counting_1to9',
    name: 'Contar del 1 al 9',
    description: 'Para cada unidad, verifica qué números ya están colocados.',
    whatItSolves: 'Ejercicio mental para entrenar percepción de completitud.',
    whenToUse: 'Al comenzar y cuando estés bloqueado.',
    category: LessonCategory.beginner,
    orderInCategory: 9,
    explanation: 'Mentalmente repasa los números 1-9 para cada fila y columna.',
    demonstration: _demo3(_bdNakedSingle),
    exercises: _practiceFrom('naked_single', 'Celda Visible'),
  );

  static final _boxLineReductionBasic = LessonTechnique(
    id: 'box_line_reduction_basic',
    name: 'Reducción Caja-Línea Básica',
    description: 'Si un número solo puede estar en una línea dentro de una caja, se elimina del resto.',
    whatItSolves: 'Elimina candidatos en una línea basado en la posición en la caja.',
    whenToUse: 'Después de tener notas básicas.',
    category: LessonCategory.beginner,
    orderInCategory: 10,
    explanation: 'Cuando un número en una caja solo aparece en una fila, no puede estar en el resto de esa fila.',
    demonstration: _demo3(_bdBoxLine),
    exercises: _practiceFrom('box_line', 'Reducción Caja-Línea'),
  );

  // ══════════════════════════════════════════════════════════════════
  // INTERMEDIATE
  // ══════════════════════════════════════════════════════════════════

  static final _nakedPair = LessonTechnique(
    id: 'naked_pair',
    name: 'Pareja Visible (Naked Pair)',
    description: 'Dos celdas comparten los mismos DOS candidatos. Se eliminan del resto.',
    whatItSolves: 'Reduce candidatos al descubrir dos celdas que acaparan dos números.',
    whenToUse: 'Cuando dos celdas tienen notas idénticas en la misma unidad.',
    category: LessonCategory.intermediate,
    orderInCategory: 1,
    explanation: 'Si dos celdas tienen {1,4}, esos números deben ir ahí. Se eliminan del resto de la unidad.',
    demonstration: _demoNakedPair(),
    exercises: [
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las DOS celdas que forman la Pareja Visible en la fila 0.',
        board: _cb,
        candidates: {3: {1, 4}, 5: {1, 4}},
        highlights: [
          CellHighlight(cellIndex: 3, color: 'warning'),
          CellHighlight(cellIndex: 5, color: 'warning'),
        ],
        answer: [3, 5],
        correct: '¡Correcto! (0,3) y (0,5) comparten {1,4}.',
        incorrect: 'Busca dos celdas con exactamente los mismos dos candidatos.',
      ),
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué números se eliminan del resto de la fila? Tócalos.',
        board: _cb,
        candidates: {3: {1, 4}, 5: {1, 4}},
        highlights: [
          CellHighlight(cellIndex: 3, color: 'primary'),
          CellHighlight(cellIndex: 5, color: 'primary'),
        ],
        answer: [1, 4],
        correct: '¡Exacto! 1 y 4 están bloqueados en esas dos celdas.',
        incorrect: 'Son los números que comparten ambas celdas.',
      ),
    ],
  );

  static final _hiddenPair = LessonTechnique(
    id: 'hidden_pair',
    name: 'Pareja Oculta (Hidden Pair)',
    description: 'Dos números aparecen solo en las mismas dos celdas dentro de una unidad.',
    whatItSolves: 'Revela que dos celdas deben contener dos números específicos.',
    whenToUse: 'Cuando dos números tienen posiciones limitadas a las mismas dos celdas.',
    category: LessonCategory.intermediate,
    orderInCategory: 2,
    explanation: 'Al revés de la Pareja Visible: los números se limitan, no las celdas.',
    demonstration: _demo3(_bdNakedPair),
    exercises: _practiceFrom('naked_pair', 'Pareja Visible'),
  );

  static final _pointingPairs = LessonTechnique(
    id: 'pointing_pairs',
    name: 'Pares Apuntadores (Pointing Pairs)',
    description: 'Si en una caja un número solo aparece en una fila, se elimina del resto.',
    whatItSolves: 'Elimina candidatos en toda una línea fuera de la caja.',
    whenToUse: 'Inmediatamente después de notas básicas.',
    category: LessonCategory.intermediate,
    orderInCategory: 3,
    explanation: 'Un candidato confinado a una fila dentro de una caja no puede estar fuera de la caja en esa fila.',
    demonstration: [],
    exercises: [
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las 3 celdas que confinan el 4 a la fila 1 dentro de la caja.',
        board: _empty,
        candidates: {9: {4, 7}, 10: {4, 5}, 11: {4, 8}},
        highlights: [
          CellHighlight(cellIndex: 9, color: 'warning'),
          CellHighlight(cellIndex: 10, color: 'warning'),
          CellHighlight(cellIndex: 11, color: 'warning'),
        ],
        answer: [9, 10, 11],
        correct: '¡Correcto! El 4 está confinado a la fila 1 en la caja 0.',
        incorrect: 'Busca todas las celdas de la caja que contienen el mismo candidato.',
      ),
    ],
  );

  static final _boxLineReduction = LessonTechnique(
    id: 'box_line_reduction',
    name: 'Reducción Caja-Línea',
    description: 'Cuando un número en una línea solo puede estar en una caja, se elimina del resto.',
    whatItSolves: 'Limpia candidatos dentro de la caja.',
    whenToUse: 'Cuando un número en una fila está confinado a una sola caja.',
    category: LessonCategory.intermediate,
    orderInCategory: 4,
    explanation: 'Caso inverso de Pares Apuntadores. El número se elimina del resto de la caja.',
    demonstration: _demo3(_bdBoxLine),
    exercises: _practiceFrom('box_line', 'Reducción Caja-Línea'),
  );

  static final _nakedTriple = LessonTechnique(
    id: 'naked_triple',
    name: 'Trío Visible (Naked Triple)',
    description: 'Tres celdas contienen solo tres candidatos distintos.',
    whatItSolves: 'Elimina esos tres números del resto de la unidad.',
    whenToUse: 'Cuando tres celdas comparten un conjunto de tres números.',
    category: LessonCategory.intermediate,
    orderInCategory: 5,
    explanation: 'Extensión de Pareja Visible a tres celdas.',
    demonstration: [],
    exercises: [
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las TRES celdas que forman el Trío Visible.',
        board: _empty,
        candidates: {0: {1, 4, 7}, 1: {1, 4}, 2: {4, 7}},
        highlights: [
          CellHighlight(cellIndex: 0, color: 'warning'),
          CellHighlight(cellIndex: 1, color: 'warning'),
          CellHighlight(cellIndex: 2, color: 'warning'),
        ],
        answer: [0, 1, 2],
        correct: '¡Correcto! {1,4,7} están en esas tres celdas.',
        incorrect: 'Busca tres celdas que compartan los mismos números.',
      ),
    ],
  );

  static final _hiddenTriple = LessonTechnique(
    id: 'hidden_triple',
    name: 'Trío Oculto (Hidden Triple)',
    description: 'Tres números aparecen solo en las mismas tres celdas.',
    whatItSolves: 'Determina qué números van en esas tres celdas.',
    whenToUse: 'Cuando tres números tienen posiciones limitadas.',
    category: LessonCategory.intermediate,
    orderInCategory: 6,
    explanation: 'Extensión de Pareja Oculta a tres números.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _xWingBasic = LessonTechnique(
    id: 'x_wing_basic',
    name: 'X-Wing Básico',
    description: 'Cuando un candidato aparece dos veces en dos filas y las columnas coinciden.',
    whatItSolves: 'Elimina el candidato de las columnas fuera del rectángulo.',
    whenToUse: 'Cuando un número aparece dos veces en filas con columnas alineadas.',
    category: LessonCategory.intermediate,
    orderInCategory: 7,
    explanation:
        'Forma un rectángulo. Si el 3 está 2 veces en filas 1 y 6, columnas 2 y 5, '
        'se elimina del resto de columnas 2 y 5.',
    demonstration: _demoXWing(),
    exercises: [
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las 4 celdas que forman el X-Wing del 3.',
        board: _cb,
        candidates: {11: {2, 3, 4}, 14: {3, 4, 8}, 56: {1, 3, 4, 5}, 59: {3, 5, 7}},
        highlights: [
          CellHighlight(cellIndex: 11, color: 'warning'),
          CellHighlight(cellIndex: 14, color: 'warning'),
          CellHighlight(cellIndex: 56, color: 'warning'),
          CellHighlight(cellIndex: 59, color: 'warning'),
        ],
        answer: [11, 14, 56, 59],
        correct: '¡Correcto! Esas 4 celdas forman el X-Wing del 3.',
        incorrect: 'Toca las 4 celdas que forman el rectángulo.',
      ),
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué número elimina este X-Wing? Tócalo.',
        board: _cb,
        candidates: {11: {2, 3, 4}, 14: {3, 4, 8}, 56: {1, 3, 4, 5}, 59: {3, 5, 7}},
        answer: [3],
        correct: '¡Correcto! El 3 se elimina de columnas 2 y 5.',
        incorrect: 'El X-Wing elimina el número que forma el patrón.',
      ),
    ],
  );

  static final _swordfishBasic = LessonTechnique(
    id: 'swordfish_basic',
    name: 'Swordfish Básico',
    description: 'Extensión del X-Wing a tres filas y tres columnas (3×3).',
    whatItSolves: 'Elimina el candidato en las columnas afectadas.',
    whenToUse: 'Cuando X-Wing no aplica pero hay patrón de tres filas.',
    category: LessonCategory.intermediate,
    orderInCategory: 8,
    explanation: 'Igual que X-Wing pero con 3 filas y 3 columnas.',
    demonstration: _demo3(_bdSwordfish),
    exercises: [
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué candidato forma el Swordfish? Tócalo.',
        board: _empty,
        candidates: {1: {2, 6}, 4: {2, 5}, 7: {2, 9}, 28: {2, 3}, 31: {2, 7}, 34: {2, 4}, 55: {2, 1}, 58: {2, 8}, 61: {2, 6}},
        highlights: [
          CellHighlight(cellIndex: 1, color: 'warning'),
          CellHighlight(cellIndex: 4, color: 'warning'),
          CellHighlight(cellIndex: 28, color: 'warning'),
          CellHighlight(cellIndex: 55, color: 'warning'),
        ],
        answer: [2],
        correct: '¡Correcto! El 2 es el candidato del Swordfish.',
        incorrect: 'Es el único número que aparece en todas las celdas.',
      ),
    ],
  );

  static final _lockedCandidates = LessonTechnique(
    id: 'locked_candidates',
    name: 'Candidatos Bloqueados (Locked Candidates)',
    description: 'Un candidato confinado a una línea dentro de una caja.',
    whatItSolves: 'Limpia una línea fuera de la caja.',
    whenToUse: 'Cuando un número en una caja está todo en una fila.',
    category: LessonCategory.intermediate,
    orderInCategory: 9,
    explanation: 'Variante de Pares Apuntadores.',
    demonstration: _demo3(_bdPointingPairs),
    exercises: _practiceFrom('pointing_pairs', 'Pares Apuntadores'),
  );

  static final _intersectionRemoval = LessonTechnique(
    id: 'intersection_removal',
    name: 'Eliminación por Intersección',
    description: 'Combinación de técnicas para eliminar candidatos en intersecciones.',
    whatItSolves: 'Limpia candidatos desde múltiples ángulos.',
    whenToUse: 'Cuando ninguna técnica simple funciona.',
    category: LessonCategory.intermediate,
    orderInCategory: 10,
    explanation: 'Técnica híbrida que combina Pointing Pairs y Box-Line Reduction.',
    demonstration: _demo3(_bdPointingPairs),
    exercises: _practiceFrom('pointing_pairs', 'Pares Apuntadores'),
  );

  static final _nakedQuad = LessonTechnique(
    id: 'naked_quad',
    name: 'Cuarteto Visible (Naked Quad)',
    description: 'Cuatro celdas contienen solo cuatro candidatos distintos.',
    whatItSolves: 'Elimina esos cuatro números del resto.',
    whenToUse: 'Extensión de Pareja/Trío Visible.',
    category: LessonCategory.intermediate,
    orderInCategory: 11,
    explanation: '4 celdas, 4 números, eliminación en el resto de la unidad.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _hiddenQuad = LessonTechnique(
    id: 'hidden_quad',
    name: 'Cuarteto Oculto (Hidden Quad)',
    description: 'Cuatro números aparecen solo en las mismas cuatro celdas.',
    whatItSolves: 'Determina qué números van en esas cuatro celdas.',
    whenToUse: 'Cuando hay muchas notas y nada funciona.',
    category: LessonCategory.intermediate,
    orderInCategory: 12,
    explanation: 'El más difícil de detectar. Requiere escanear toda la unidad.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _yWingBasic = LessonTechnique(
    id: 'y_wing_basic',
    name: 'Ala-Y Básico (Y-Wing)',
    description: 'Tres celdas bivalor XY-XZ-YZ eliminan Z de celdas que ven ambas alas.',
    whatItSolves: 'Elimina un candidato de celdas que ven ambas puntas.',
    whenToUse: 'Cuando encuentres tres celdas bivalor en V.',
    category: LessonCategory.intermediate,
    orderInCategory: 13,
    explanation: 'Celda pivote (XY) ve dos alas (XZ e YZ). Z se elimina de donde ambas alas se ven.',
    demonstration: [],
    exercises: [
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las 3 celdas del Ala-Y: pivote (primera columna) y dos alas.',
        board: _empty,
        candidates: _bdYWing.cand,
        highlights: _bdYWing.hl,
        answer: [0, 9, 18],
        correct: '¡Correcto! Pivote {2,5}, alas {2,8} y {5,8}.',
        incorrect: 'Una celda pivote ve a las otras dos.',
      ),
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué número se elimina con este Ala-Y? Tócalo.',
        board: _empty,
        candidates: _bdYWing.cand,
        highlights: _bdYWing.hl,
        answer: [8],
        correct: '¡Correcto! El 8 está en ambas alas.',
        incorrect: 'El número que aparece en AMBAS alas se elimina.',
      ),
    ],
  );

  static final _simpleColoring = LessonTechnique(
    id: 'simple_coloring',
    name: 'Coloreo Simple (Simple Coloring)',
    description: 'Alternas colores en una cadena del mismo candidato.',
    whatItSolves: 'Si dos del mismo color se ven, ese color se elimina.',
    whenToUse: 'Cuando un candidato forma una cadena larga.',
    category: LessonCategory.intermediate,
    orderInCategory: 14,
    explanation: 'Colorea celdas alternadamente. Si dos del mismo color se ven, ese color es imposible.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _remotePairs = LessonTechnique(
    id: 'remote_pairs',
    name: 'Pares Remotos (Remote Pairs)',
    description: 'Cadena de celdas bivalor con los mismos dos candidatos.',
    whatItSolves: 'Elimina ambos candidatos de celdas que ven extremos.',
    whenToUse: 'Cuando veas una cadena de pares conectados.',
    category: LessonCategory.intermediate,
    orderInCategory: 15,
    explanation: 'Cadena de celdas {1,4}. Si la cadena es impar, los extremos se ven.',
    demonstration: [],
    exercises: [
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué par de números forman los Pares Remotos? Tócalos.',
        board: _empty,
        candidates: {0: {3, 7}, 10: {3, 7}, 20: {3, 7}, 30: {3, 7}},
        highlights: [
          CellHighlight(cellIndex: 0, color: 'warning'),
          CellHighlight(cellIndex: 10, color: 'info'),
          CellHighlight(cellIndex: 20, color: 'warning'),
          CellHighlight(cellIndex: 30, color: 'info'),
        ],
        answer: [3, 7],
        correct: '¡Correcto! {3,7} en toda la cadena.',
        incorrect: 'Mira las notas de las celdas destacadas.',
      ),
    ],
  );

  // ══════════════════════════════════════════════════════════════════
  // ADVANCED
  // ══════════════════════════════════════════════════════════════════

  static final _xWingAdvanced = LessonTechnique(
    id: 'x_wing_advanced',
    name: 'X-Wing Avanzado',
    description: 'X-Wing con múltiples eliminaciones y patrones superpuestos.',
    whatItSolves: 'Múltiples eliminaciones simultáneas.',
    whenToUse: 'Cuando domines el X-Wing básico.',
    category: LessonCategory.advanced,
    orderInCategory: 1,
    explanation: 'Variante del X-Wing con patrones más complejos.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _swordfish = LessonTechnique(
    id: 'swordfish',
    name: 'Swordfish',
    description: 'Tres filas donde un candidato aparece en tres columnas.',
    whatItSolves: 'Elimina el candidato de columnas fuera del patrón.',
    whenToUse: 'Cuando un candidato tiene presencia limitada en tres filas.',
    category: LessonCategory.advanced,
    orderInCategory: 2,
    explanation: 'Extensión del X-Wing a 3×3.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _jellyfish = LessonTechnique(
    id: 'jellyfish',
    name: 'Medusa (Jellyfish)',
    description: 'Extensión del X-Wing/Swordfish a cuatro filas (4×4).',
    whatItSolves: 'Eliminación masiva del candidato.',
    whenToUse: 'Raro pero devastador.',
    category: LessonCategory.advanced,
    orderInCategory: 3,
    explanation: '4 filas × 4 columnas. Muy raro.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _xyWing = LessonTechnique(
    id: 'xy_wing',
    name: 'Ala-XY (XY-Wing)',
    description: 'Pivote XY, alas XZ y YZ → elimina Z.',
    whatItSolves: 'Elimina Z de celdas que ven ambas alas.',
    whenToUse: 'Cuando un pivote bivalor ve dos celdas bivalor.',
    category: LessonCategory.advanced,
    orderInCategory: 4,
    explanation: 'Variante del Y-Wing. Pivote XY, ala1 XZ, ala2 YZ.',
    demonstration: _demoXYWing(),
    exercises: [
      _ex(
        type: PracticeType.tapCandidate,
        question: 'Pivote {1,5}, alas {1,8} y {5,8}. ¿Qué número se elimina? Tócalo.',
        board: _empty, candidates: _bdXYWing.cand, highlights: _bdXYWing.hl,
        answer: [8],
        correct: '¡Correcto! El 8 está en ambas alas.',
        incorrect: 'El número común en las dos alas.',
      ),
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca el pivote del Ala-XY.',
        board: _empty, candidates: _bdXYWing.cand,
        highlights: [CellHighlight(cellIndex: 29, color: 'primary')],
        answer: [29],
        correct: '¡Correcto! (3,2)={1,5} es el pivote.',
        incorrect: 'La celda que ve a las otras dos.',
      ),
    ],
  );

  static final _xyzWing = LessonTechnique(
    id: 'xyz_wing',
    name: 'Ala-XYZ (XYZ-Wing)',
    description: 'Pivote XYZ, alas XZ y YZ.',
    whatItSolves: 'Elimina Z de celdas que ven las tres celdas.',
    whenToUse: 'Cuando el Ala-XY no aplica.',
    category: LessonCategory.advanced,
    orderInCategory: 5,
    explanation: 'Variante donde el pivote tiene 3 candidatos.',
    demonstration: _demo3(_bdXYWing),
    exercises: _practiceFrom('xy_wing', 'Ala-XY'),
  );

  static final _wWing = LessonTechnique(
    id: 'w_wing',
    name: 'Ala-W (W-Wing)',
    description: 'Dos celdas con el mismo par XY conectadas por cadena X.',
    whatItSolves: 'Elimina Y de celdas que ven ambas celdas XY.',
    whenToUse: 'Cuando dos celdas bivalor idénticas están conectadas.',
    category: LessonCategory.advanced,
    orderInCategory: 6,
    explanation: 'Dos celdas {1,4} conectadas por cadena del 1.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _skyscraper = LessonTechnique(
    id: 'skyscraper',
    name: 'Rascacielos (Skyscraper)',
    description: 'Dos filas con un candidato dos veces, bases en misma columna.',
    whatItSolves: 'Elimina de la intersección de las puntas.',
    whenToUse: 'Cuando dos filas tienen dos apariciones del mismo candidato.',
    category: LessonCategory.advanced,
    orderInCategory: 7,
    explanation: 'Dos X-Wing incompletos: filas con 2 candidatos, comparten columna.',
    demonstration: _demoSkyscraper(),
    exercises: [
      _ex(
        type: PracticeType.tapCandidate,
        question: '¿Qué número elimina este Rascacielos? Tócalo.',
        board: _empty, candidates: _bdSkyscraper.cand, highlights: _bdSkyscraper.hl,
        answer: [7],
        correct: '¡Correcto! El 7 se elimina de la intersección.',
        incorrect: 'El número que forma el patrón.',
      ),
      _ex(
        type: PracticeType.tapCells,
        question: 'Toca las 4 celdas que forman el Rascacielos.',
        board: _empty, candidates: _bdSkyscraper.cand, highlights: _bdSkyscraper.hl,
        answer: [18, 21, 45, 50],
        correct: '¡Correcto! Filas 2 y 5 con el 7.',
        incorrect: 'Dos bases y dos puntas.',
      ),
    ],
  );

  static final _stringKite = LessonTechnique(
    id: 'string_kite',
    name: 'Cometa (2-String Kite)',
    description: 'Un candidato aparece dos veces en fila y columna con celda común.',
    whatItSolves: 'Elimina de la celda que ve ambas puntas.',
    whenToUse: 'Donde fila y columna comparten candidato.',
    category: LessonCategory.advanced,
    orderInCategory: 8,
    explanation: 'Patrón en forma de cometa.',
    demonstration: _demo3(_bdSkyscraper),
    exercises: _practiceFrom('skyscraper', 'Rascacielos'),
  );

  static final _emptyRectangle = LessonTechnique(
    id: 'empty_rectangle',
    name: 'Rectángulo Vacío (Empty Rectangle)',
    description: 'Un candidato en una caja forma "L" dejando esquina vacía.',
    whatItSolves: 'Elimina de la intersección de la línea y la caja.',
    whenToUse: 'Cuando un candidato ocupa todo menos una esquina.',
    category: LessonCategory.advanced,
    orderInCategory: 9,
    explanation: 'La "L" se conecta con una línea externa.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _turbotFish = LessonTechnique(
    id: 'turbot_fish',
    name: 'Pez Turbot (Turbot Fish)',
    description: 'Cadena de 5 celdas con el mismo candidato.',
    whatItSolves: 'Elimina de celda que ve ambos extremos.',
    whenToUse: 'Cuando veas cadena impar.',
    category: LessonCategory.advanced,
    orderInCategory: 10,
    explanation: 'Cadena de 5 celdas alternando filas y columnas.',
    demonstration: _demo3(_bdSkyscraper),
    exercises: _practiceFrom('skyscraper', 'Rascacielos'),
  );

  static final _simpleColoringAdvanced = LessonTechnique(
    id: 'simple_coloring_advanced',
    name: 'Coloreo Simple Avanzado',
    description: 'Cadenas de coloreo con bifurcaciones.',
    whatItSolves: 'Eliminaciones basadas en reglas de color.',
    whenToUse: 'Cuando el coloreo básico no alcanza.',
    category: LessonCategory.advanced,
    orderInCategory: 11,
    explanation: 'Cadenas complejas donde el coloreo se bifurca.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _multipleColors = LessonTechnique(
    id: 'multiple_colors',
    name: 'Colores Múltiples',
    description: 'Usas pares de colores para cadenas separadas.',
    whatItSolves: 'Identifica relaciones entre cadenas.',
    whenToUse: 'Cuando hay cadenas separadas.',
    category: LessonCategory.advanced,
    orderInCategory: 12,
    explanation: 'Pares de colores para rastrear relaciones.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _aicBasics = LessonTechnique(
    id: 'aic_basics',
    name: 'AIC — Conceptos básicos',
    description: 'Alternating Inference Chain: cadena que alterna enlaces fuertes y débiles.',
    whatItSolves: 'Fundamento de cadenas avanzadas.',
    whenToUse: 'Base teórica.',
    category: LessonCategory.advanced,
    orderInCategory: 13,
    explanation: 'Enlaces fuertes y débiles alternados. Base de XY-Chains y Nice Loops.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _niceLoopsBasics = LessonTechnique(
    id: 'nice_loops_basics',
    name: 'Nice Loops — Conceptos básicos',
    description: 'AIC que cierra sobre sí misma.',
    whatItSolves: 'Elimina candidatos por contradicción.',
    whenToUse: 'Cuando una cadena vuelve al punto de partida.',
    category: LessonCategory.advanced,
    orderInCategory: 14,
    explanation: 'AIC que termina donde empezó.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _groupedXCycles = LessonTechnique(
    id: 'grouped_x_cycles',
    name: 'X-Cycles Agrupados',
    description: 'X-Cycles que usan grupos de celdas como nodos.',
    whatItSolves: 'Ciclos flexibles.',
    whenToUse: 'Cuando los X-Cycles simples se rompen.',
    category: LessonCategory.advanced,
    orderInCategory: 15,
    explanation: 'Usa grupos como nodos.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  // ══════════════════════════════════════════════════════════════════
  // EXPERT
  // ══════════════════════════════════════════════════════════════════

  static final _uniqueRectangle = LessonTechnique(
    id: 'unique_rectangle',
    name: 'Rectángulo Único (Unique Rectangle)',
    description: 'Cuatro esquinas con el mismo par darían dos soluciones: eso no puede pasar.',
    whatItSolves: 'Usa que el puzzle tiene una sola solución.',
    whenToUse: 'Cuando tres esquinas de un rectángulo tienen el mismo par.',
    category: LessonCategory.advanced,
    orderInCategory: 16,
    explanation: 'Cuatro esquinas con el mismo par darían dos soluciones: eso no puede pasar.',
  );

  static final _bugPlusOne = LessonTechnique(
    id: 'bug_plus_one',
    name: 'BUG+1',
    description: 'Todas las celdas vacías tienen dos candidatos menos una, que tiene tres.',
    whatItSolves: 'Decide esa celda de tres candidatos.',
    whenToUse: 'Al final de un puzzle difícil.',
    category: LessonCategory.advanced,
    orderInCategory: 17,
    explanation: 'Todas las celdas vacías tienen dos candidatos menos una, que tiene tres.',
  );

  static final _finnedXWing = LessonTechnique(
    id: 'finned_x_wing',
    name: 'X-Wing con Aleta (Finned X-Wing)',
    description: 'Un X-Wing al que le sobran celdas en una caja.',
    whatItSolves: 'Elimina dentro de la caja de la aleta.',
    whenToUse: 'Cuando un X-Wing casi se forma.',
    category: LessonCategory.advanced,
    orderInCategory: 18,
    explanation: 'Un X-Wing al que le sobran celdas en una caja.',
  );

  static final _wxyzWing = LessonTechnique(
    id: 'wxyz_wing',
    name: 'Ala-WXYZ (WXYZ-Wing)',
    description: 'Un pivote y tres alas que reparten cuatro números.',
    whatItSolves: 'Elimina el número común a las alas.',
    whenToUse: 'Después del Ala-XYZ.',
    category: LessonCategory.advanced,
    orderInCategory: 19,
    explanation: 'Un pivote y tres alas que reparten cuatro números.',
  );

  static final _aicFull = LessonTechnique(
    id: 'aic_full', name: 'AIC Completo',
    description: 'AIC con todos los tipos de enlaces.',
    whatItSolves: 'Cadenas complejas.', whenToUse: 'Cuando domines AIC básico.',
    category: LessonCategory.expert, orderInCategory: 1,
    explanation: 'Enlaces fuertes, débiles y grupales.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _niceLoopsFull = LessonTechnique(
    id: 'nice_loops_full', name: 'Nice Loops Completo',
    description: 'Nice Loops con reglas completas.',
    whatItSolves: 'Eliminaciones en cadena.', whenToUse: 'Cuando AIC forma ciclo.',
    category: LessonCategory.expert, orderInCategory: 2,
    explanation: 'Reglas completas con propagación.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _xyChain = LessonTechnique(
    id: 'xy_chain', name: 'Cadena XY (XY-Chain)',
    description: 'Cadena de celdas bivalor compartiendo candidatos.',
    whatItSolves: 'Elimina número que ven ambos extremos.',
    whenToUse: 'Cuando encuentras cadena larga bivalor.',
    category: LessonCategory.expert, orderInCategory: 3,
    explanation: 'Extensión de Ala-XY a más de 3 celdas.',
    demonstration: _demo3(_bdXYWing),
    exercises: _practiceFrom('xy_wing', 'Ala-XY'),
  );

  static final _xCycle = LessonTechnique(
    id: 'x_cycle', name: 'X-Cycle',
    description: 'Cadena de un solo número que alterna enlaces fuertes y débiles.',
    whatItSolves: 'Elimina el número de celdas que ven ambas puntas.',
    whenToUse: 'Cuando un número tiene varias parejas únicas.',
    category: LessonCategory.expert, orderInCategory: 4,
    explanation: 'Al menos una de las dos puntas de la cadena es verdadera.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _groupedAIC = LessonTechnique(
    id: 'grouped_aic', name: 'AIC Agrupado (Grouped AIC)',
    description: 'AIC con grupos como nodos.',
    whatItSolves: 'Conecta patrones.', whenToUse: 'Cuando individual no conecta.',
    category: LessonCategory.expert, orderInCategory: 5,
    explanation: 'Usa grupos como nodos de la cadena.',
    demonstration: _demo3(_bdXYWing),
    exercises: _practiceFrom('xy_wing', 'Ala-XY'),
  );

  static final _alsBasics = LessonTechnique(
    id: 'als_basics', name: 'ALS — Conceptos básicos',
    description: 'Almost Locked Set: N+1 candidatos para N celdas.',
    whatItSolves: 'Fundamento de ALS-XZ y Death Blossom.',
    whenToUse: 'Cuando un grupo tiene N+1 candidatos.',
    category: LessonCategory.expert, orderInCategory: 6,
    explanation: 'Conjunto que casi forma locked set.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _alsXZ = LessonTechnique(
    id: 'als_xz', name: 'ALS-XZ',
    description: 'Dos ALS conectados por X que eliminan Z.',
    whatItSolves: 'Elimina Z de celdas que ven ambos ALS.',
    whenToUse: 'Cuando hay dos ALS que comparten candidato.',
    category: LessonCategory.expert, orderInCategory: 7,
    explanation: 'Dos ALS con candidato restringido.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _deathBlossom = LessonTechnique(
    id: 'death_blossom', name: 'Flor Mortal (Death Blossom)',
    description: 'Pivote conectado a múltiples ALS que eliminan el mismo Z.',
    whatItSolves: 'Elimina Z de celdas que ven los ALS.',
    whenToUse: 'Técnica extremadamente poderosa.',
    category: LessonCategory.expert, orderInCategory: 8,
    explanation: 'Stem conectado a múltiples ALS.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _forcingChain = LessonTechnique(
    id: 'forcing_chain', name: 'Forcing Chain',
    description: 'Pruebas un valor y sigues consecuencias hasta contradicción.',
    whatItSolves: 'Todas las opciones llevan a la misma conclusión.',
    whenToUse: 'Cuando estás bloqueado.',
    category: LessonCategory.expert, orderInCategory: 9,
    explanation: 'Para cada opción, sigues la cadena.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _dynamicForcingChains = LessonTechnique(
    id: 'dynamic_forcing_chains', name: 'Dynamic Forcing Chains',
    description: 'Forcing Chains con bifurcaciones y profundidad.',
    whatItSolves: 'Puzzles extremos.',
    whenToUse: 'Solo tras agotar todo.',
    category: LessonCategory.expert, orderInCategory: 10,
    explanation: 'Cadenas que se bifurcan.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  // ══════════════════════════════════════════════════════════════════
  // MASTER
  // ══════════════════════════════════════════════════════════════════

  static final _sueDeCoq = LessonTechnique(
    id: 'sue_de_coq',
    name: 'Sue de Coq',
    description: 'Dos celdas de una caja y una línea reparten cuatro números con dos socias.',
    whatItSolves: 'Limpia a la vez la línea y la caja.',
    whenToUse: 'Cuando dos celdas juntas suman cuatro candidatos.',
    category: LessonCategory.expert,
    orderInCategory: 11,
    explanation: 'Una socia en la línea y otra en la caja se reparten los cuatro números.',
  );

  static final _nishio = LessonTechnique(
    id: 'nishio', name: 'Nishio',
    description: 'Pruebas un candidato y sigues consecuencias. Si contradice, eliminas.',
    whatItSolves: 'Elimina candidatos por prueba lógica.',
    whenToUse: 'Último recurso antes de prueba y error.',
    category: LessonCategory.master, orderInCategory: 1,
    explanation: 'Prueba "light": eliges y ves si contradice.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _bowmanBingo = LessonTechnique(
    id: 'bowman_bingo', name: 'Bowman Bingo',
    description: 'Marcas un candidato como prueba y resuelves.',
    whatItSolves: 'Resuelve por hipótesis.',
    whenToUse: 'En puzzles extremos.',
    category: LessonCategory.master, orderInCategory: 2,
    explanation: 'Marcas visualmente y resuelves.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _template = LessonTechnique(
    id: 'template', name: 'Template (Pattern Overlay)',
    description: 'Generas todas las posiciones de un número y superpones.',
    whatItSolves: 'Celdas consistentes en todos los templates.',
    whenToUse: 'Cuando un número tiene muchas posiciones.',
    category: LessonCategory.master, orderInCategory: 3,
    explanation: 'Superposición de templates.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _patternOverlay = LessonTechnique(
    id: 'pattern_overlay', name: 'Pattern Overlay Method (POM)',
    description: 'Superpones todos los patrones de cada número.',
    whatItSolves: 'Celdas con el mismo número en todos los patrones.',
    whenToUse: 'Último recurso analítico.',
    category: LessonCategory.master, orderInCategory: 4,
    explanation: 'Versión matemática de Template.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _trialAndError = LessonTechnique(
    id: 'trial_and_error', name: 'Prueba y Error (T&E)',
    description: 'Pruebas un número. Si funciona, bien. Si no, deshaces.',
    whatItSolves: 'Resuelve cualquier puzzle.',
    whenToUse: 'Cuando todo lo demás falló.',
    category: LessonCategory.master, orderInCategory: 5,
    explanation: 'La más simple y controversial.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  static final _krakenFish = LessonTechnique(
    id: 'kraken_fish', name: 'Pez Kraken (Kraken Fish)',
    description: 'Fish con "pata" adicional.',
    whatItSolves: 'Casos donde Fish no elimina suficiente.',
    whenToUse: 'Cuando tienes un Fish parcial.',
    category: LessonCategory.master, orderInCategory: 6,
    explanation: 'X-Wing/Swordfish con celda extra conectada.',
    demonstration: _demo3(_bdSwordfish),
    exercises: _practiceFrom('swordfish', 'Swordfish'),
  );

  static final _exocet = LessonTechnique(
    id: 'exocet', name: 'Exocet',
    description: 'Patrón donde un número está forzado por una base.',
    whatItSolves: 'Reduce a dos candidatos las celdas objetivo.',
    whenToUse: 'Solo en puzzles extremadamente difíciles.',
    category: LessonCategory.master, orderInCategory: 7,
    explanation: 'Muy raro. Celda base fuerza números.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _skLoop = LessonTechnique(
    id: 'sk_loop', name: 'SK Loop',
    description: 'Loop de 16 celdas alrededor del centro.',
    whatItSolves: 'Distribuye pares en anillo.',
    whenToUse: 'Patrón simétrico.',
    category: LessonCategory.master, orderInCategory: 8,
    explanation: 'Anillo de 16 celdas.',
    demonstration: _demo3(_bdRemotePairs),
    exercises: _practiceFrom('remote_pairs', 'Pares Remotos'),
  );

  static final _mug = LessonTechnique(
    id: 'mug', name: 'MUG (Multi-Value Universal Grave)',
    description: 'Extensión del BUG a +2 candidatos por celda.',
    whatItSolves: 'Rompe patrones mortales.',
    whenToUse: 'Cuando BUG no aplica.',
    category: LessonCategory.master, orderInCategory: 9,
    explanation: 'BUG extendido a más de 2 candidatos.',
    demonstration: _demo3(_bdNakedTriple),
    exercises: _practiceFrom('naked_triple', 'Trío Visible'),
  );

  static final _gurthsSymmetrical = LessonTechnique(
    id: 'gurths_symmetrical', name: "Gurth's Symmetrical Placement",
    description: 'En puzzles simétricos (180°), los números también tienen simetría.',
    whatItSolves: 'Coloca números por simetría.',
    whenToUse: 'Solo en puzzles con simetría rotacional.',
    category: LessonCategory.master, orderInCategory: 10,
    explanation: 'Si el puzzle es simétrico, los números también.',
    demonstration: _demo3(_bdXWing),
    exercises: _practiceFrom('x_wing', 'X-Wing'),
  );

  // ══════════════════════════════════════════════════════════════════
  // DEMO BUILDERS
  // ══════════════════════════════════════════════════════════════════

  static List<LessonStep> _demoNakedSingle() => [
    const LessonStep(
      title: 'Observa la celda central',
      description: 'Celda (4,4) tiene notas: {3, 6}. ¿Cuál va?',
      boardValues: _cb,
      candidates: {40: {3, 6}},
      highlights: [CellHighlight(cellIndex: 40, color: 'warning')],
    ),
    const LessonStep(
      title: 'El 3 está eliminado',
      description: 'Fila 4 ya tiene un 3 en (4,0). Adiós candidato 3.',
      boardValues: _cb,
      candidates: {40: {6}, 36: {3}},
      highlights: [
        CellHighlight(cellIndex: 40, color: 'primary'),
        CellHighlight(cellIndex: 36, color: 'info'),
      ],
      eliminations: [CellElimination(cellIndex: 40, candidate: 3)],
    ),
    const LessonStep(
      title: 'Solo queda el 6',
      description: '¡Celda Visible! (4,4) = 6.',
      boardValues: [
        5,3,0,0,7,0,0,0,0,
        6,0,0,1,9,5,0,0,0,
        0,9,8,0,0,0,0,6,0,
        8,0,0,0,6,0,0,0,3,
        4,0,0,8,6,3,0,0,1,
        7,0,0,0,2,0,0,0,6,
        0,6,0,0,0,0,2,8,0,
        0,0,0,4,1,9,0,0,5,
        0,0,0,0,8,0,0,7,9,
      ],
      highlights: [CellHighlight(cellIndex: 40, color: 'success')],
    ),
  ];

  static List<LessonStep> _demoHiddenSingle() => [
    const LessonStep(
      title: 'Busca el 5 en caja 2',
      description: 'El número 5 debe ir en la caja superior derecha. ¿Dónde?',
      boardValues: _cb,
      highlights: [],
    ),
    const LessonStep(
      title: 'Filtrando posiciones',
      description: '5 ya está en fila 0 (col 0), fila 1 (col 5) y col 3 (fila 8).',
      boardValues: [
        5,3,0,0,7,0,0,0,0,
        6,0,0,1,9,5,0,0,0,
        0,9,8,0,0,0,0,6,0,
        8,0,0,0,6,0,0,0,3,
        4,0,0,8,0,3,0,0,1,
        7,0,0,0,2,0,0,0,6,
        0,6,0,0,0,0,2,8,0,
        0,0,0,4,1,9,0,0,5,
        0,0,0,5,8,0,0,7,9,
      ],
      highlights: [
        CellHighlight(cellIndex: 0, color: 'info'),
        CellHighlight(cellIndex: 13, color: 'info'),
        CellHighlight(cellIndex: 75, color: 'info'),
      ],
    ),
    const LessonStep(
      title: '¡Oculto!',
      description: 'Solo (0,3) es posible para el 5 en la caja 2.',
      boardValues: [
        5,3,0,5,7,0,0,0,0,
        6,0,0,1,9,5,0,0,0,
        0,9,8,0,0,0,0,6,0,
        8,0,0,0,6,0,0,0,3,
        4,0,0,8,0,3,0,0,1,
        7,0,0,0,2,0,0,0,6,
        0,6,0,0,0,0,2,8,0,
        0,0,0,4,1,9,0,0,5,
        0,0,0,5,8,0,0,7,9,
      ],
      highlights: [CellHighlight(cellIndex: 3, color: 'success')],
      arrows: [
        BoardArrow(fromIndex: 0, toIndex: 3),
        BoardArrow(fromIndex: 13, toIndex: 3),
        BoardArrow(fromIndex: 75, toIndex: 3),
      ],
    ),
  ];

  static List<LessonStep> _demoFullHouse() => [
    LessonStep(
      title: 'Fila casi completa',
      description: 'Busca una unidad con 8 números.',
      boardValues: _cb,
      highlights: [CellHighlight(cellIndex: 2, color: 'primary')],
    ),
    LessonStep(
      title: 'Contando del 1 al 9',
      description: 'Fila 0 tiene 1,2,3,5,6,7,8,9. ¡Falta el 4!',
      boardValues: _cb,
      highlights: [CellHighlight(cellIndex: 2, color: 'warning')],
      arrows: [
        BoardArrow(fromIndex: 0, toIndex: 2),
        BoardArrow(fromIndex: 1, toIndex: 2),
        BoardArrow(fromIndex: 3, toIndex: 2),
        BoardArrow(fromIndex: 4, toIndex: 2),
        BoardArrow(fromIndex: 5, toIndex: 2),
        BoardArrow(fromIndex: 6, toIndex: 2),
        BoardArrow(fromIndex: 7, toIndex: 2),
        BoardArrow(fromIndex: 8, toIndex: 2),
      ],
    ),
    LessonStep(
      title: '¡Casa Llena!',
      description: '(0,2) = 4. Fila 0 completa.',
      boardValues: [
        5,3,4,0,7,0,0,0,0,
        6,0,0,1,9,5,0,0,0,
        0,9,8,0,0,0,0,6,0,
        8,0,0,0,6,0,0,0,3,
        4,0,0,8,0,3,0,0,1,
        7,0,0,0,2,0,0,0,6,
        0,6,0,0,0,0,2,8,0,
        0,0,0,4,1,9,0,0,5,
        0,0,0,0,8,0,0,7,9,
      ],
      highlights: [CellHighlight(cellIndex: 2, color: 'success')],
    ),
  ];

  static List<LessonStep> _demoNakedPair() => [
    LessonStep(
      title: 'Dos celdas, dos candidatos',
      description: '(0,3) y (0,5) tienen {1,4}. ¡Pareja Visible!',
      boardValues: _cb,
      candidates: {3: {1, 4}, 5: {1, 4}, 2: {1, 2, 4, 8}, 6: {1, 2, 4, 8, 9}, 7: {1, 2, 4, 6, 8, 9}, 8: {1, 2, 4, 8, 9}},
      highlights: [
        CellHighlight(cellIndex: 3, color: 'warning'),
        CellHighlight(cellIndex: 5, color: 'warning'),
      ],
    ),
    LessonStep(
      title: 'Conexión de la pareja',
      description: 'Las dos celdas {1,4} están conectadas en la misma fila.',
      boardValues: _cb,
      candidates: {3: {1, 4}, 5: {1, 4}, 2: {1, 2, 4, 8}, 6: {1, 2, 4, 8, 9}, 7: {1, 2, 4, 6, 8, 9}, 8: {1, 2, 4, 8, 9}},
      highlights: [
        CellHighlight(cellIndex: 3, color: 'warning'),
        CellHighlight(cellIndex: 5, color: 'warning'),
      ],
      arrows: [BoardArrow(fromIndex: 3, toIndex: 5)],
    ),
    LessonStep(
      title: 'Eliminando 1 y 4',
      description: '1 y 4 eliminados del resto de la fila 0.',
      boardValues: _cb,
      candidates: {3: {1, 4}, 5: {1, 4}, 2: {2, 8}, 6: {2, 8, 9}, 7: {2, 6, 8, 9}, 8: {2, 8, 9}},
      highlights: [
        CellHighlight(cellIndex: 3, color: 'primary'),
        CellHighlight(cellIndex: 5, color: 'primary'),
      ],
      eliminations: [
        CellElimination(cellIndex: 2, candidate: 1),
        CellElimination(cellIndex: 2, candidate: 4),
        CellElimination(cellIndex: 6, candidate: 1),
        CellElimination(cellIndex: 6, candidate: 4),
        CellElimination(cellIndex: 7, candidate: 1),
        CellElimination(cellIndex: 7, candidate: 4),
        CellElimination(cellIndex: 8, candidate: 1),
        CellElimination(cellIndex: 8, candidate: 4),
      ],
    ),
  ];

  static List<LessonStep> _demoXWing() => [
    LessonStep(
      title: 'Patrón de X-Wing',
      description: '3 en filas 1 y 6, columnas 2 y 5. ¡Rectángulo!',
      boardValues: _cb,
      candidates: {11: {2, 3, 4}, 14: {3, 4, 8}, 56: {1, 3, 4, 5}, 59: {3, 5, 7}},
      highlights: [CellHighlight(cellIndex: 11, color: 'warning'), CellHighlight(cellIndex: 14, color: 'warning'), CellHighlight(cellIndex: 56, color: 'warning'), CellHighlight(cellIndex: 59, color: 'warning')],
    ),
    LessonStep(
      title: 'Rectángulo formado',
      description: '(1,2)-(1,5)-(6,2)-(6,5). Las 4 esquinas conectadas.',
      boardValues: _cb,
      candidates: {11: {2, 3, 4}, 14: {3, 4, 8}, 56: {1, 3, 4, 5}, 59: {3, 5, 7}},
      highlights: [CellHighlight(cellIndex: 11, color: 'warning'), CellHighlight(cellIndex: 14, color: 'warning'), CellHighlight(cellIndex: 56, color: 'warning'), CellHighlight(cellIndex: 59, color: 'warning')],
      arrows: [BoardArrow(fromIndex: 11, toIndex: 14), BoardArrow(fromIndex: 11, toIndex: 56), BoardArrow(fromIndex: 56, toIndex: 59), BoardArrow(fromIndex: 14, toIndex: 59)],
    ),
    LessonStep(
      title: 'Eliminación del 3',
      description: 'El 3 se elimina del resto de columnas 2 y 5.',
      boardValues: _cb,
      candidates: {11: {2, 4}, 14: {4, 8}, 56: {1, 4, 5}, 59: {5, 7}},
      highlights: [CellHighlight(cellIndex: 11, color: 'primary'), CellHighlight(cellIndex: 14, color: 'primary'), CellHighlight(cellIndex: 56, color: 'primary'), CellHighlight(cellIndex: 59, color: 'primary')],
      eliminations: [
        CellElimination(cellIndex: 2, candidate: 3),
        CellElimination(cellIndex: 4, candidate: 3),
        CellElimination(cellIndex: 6, candidate: 3),
        CellElimination(cellIndex: 7, candidate: 3),
      ],
    ),
  ];

  static List<LessonStep> _demoXYWing() => const [
    LessonStep(
      title: 'Tres celdas bivalor',
      description: '(0,2)={1,8}, (3,2)={1,5}, (3,5)={5,8}. ¡Ala-XY!',
      boardValues: _empty,
      candidates: {2: {1, 8}, 29: {1, 5}, 32: {5, 8}},
      highlights: [CellHighlight(cellIndex: 2, color: 'warning'), CellHighlight(cellIndex: 29, color: 'warning'), CellHighlight(cellIndex: 32, color: 'warning')],
    ),
    LessonStep(
      title: 'Pivote y alas',
      description: 'Pivote (3,2)={1,5}. Ala A={1,8}, Ala B={5,8}. 8 en ambas alas.',
      boardValues: _empty,
      candidates: {2: {1, 8}, 29: {1, 5}, 32: {5, 8}},
      highlights: [CellHighlight(cellIndex: 29, color: 'primary'), CellHighlight(cellIndex: 2, color: 'info'), CellHighlight(cellIndex: 32, color: 'info')],
      arrows: [BoardArrow(fromIndex: 29, toIndex: 2), BoardArrow(fromIndex: 29, toIndex: 32)],
    ),
    LessonStep(
      title: 'Eliminando el 8',
      description: 'Si pivote=1 → ala A=8. Si pivote=5 → ala B=8. ¡8 eliminado!',
      boardValues: _empty,
      candidates: {2: {1, 8}, 29: {1, 5}, 32: {5, 8}},
      highlights: [CellHighlight(cellIndex: 2, color: 'info'), CellHighlight(cellIndex: 32, color: 'info')],
    ),
  ];

  static List<LessonStep> _demoSkyscraper() => [
    LessonStep(
      title: 'Dos bases, dos puntas',
      description: '7 aparece 2 veces en filas 2 y 5. Bases en col 3.',
      boardValues: _empty,
      candidates: {18: {5, 7}, 21: {7, 9}, 45: {2, 7}, 50: {7, 8}},
      highlights: [CellHighlight(cellIndex: 18, color: 'warning'), CellHighlight(cellIndex: 21, color: 'warning'), CellHighlight(cellIndex: 45, color: 'warning'), CellHighlight(cellIndex: 50, color: 'warning')],
    ),
    LessonStep(
      title: 'Conexión del Rascacielos',
      description: 'Bases (2,3) y (5,3) conectadas. Puntas (2,0) y (5,8).',
      boardValues: _empty,
      candidates: {18: {5, 7}, 21: {7, 9}, 45: {2, 7}, 50: {7, 8}},
      highlights: [CellHighlight(cellIndex: 18, color: 'warning'), CellHighlight(cellIndex: 21, color: 'warning'), CellHighlight(cellIndex: 45, color: 'warning'), CellHighlight(cellIndex: 50, color: 'warning')],
      arrows: [BoardArrow(fromIndex: 21, toIndex: 18), BoardArrow(fromIndex: 21, toIndex: 50), BoardArrow(fromIndex: 50, toIndex: 18)],
    ),
    LessonStep(
      title: 'Eliminación',
      description: 'El 7 se elimina de celdas que ven ambas puntas.',
      boardValues: _empty,
      candidates: {18: {5}, 21: {9}, 45: {2}, 50: {8}},
      highlights: [CellHighlight(cellIndex: 18, color: 'primary'), CellHighlight(cellIndex: 21, color: 'primary'), CellHighlight(cellIndex: 45, color: 'primary'), CellHighlight(cellIndex: 50, color: 'primary')],
      eliminations: [CellElimination(cellIndex: 21, candidate: 7), CellElimination(cellIndex: 18, candidate: 7), CellElimination(cellIndex: 50, candidate: 7), CellElimination(cellIndex: 45, candidate: 7)],
    ),
  ];
}
