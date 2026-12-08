import 'lesson_category.dart';
import '../../../l10n/catalog/catalog.dart';

/// A Sudoku solving technique lesson with premium 8-stage flow.
class LessonTechnique {
  final String id;
  final String _name;
  String get name => tr(_name);
  final String _description;
  String get description => tr(_description);
  final String _whatItSolves;
  String get whatItSolves => tr(_whatItSolves);
  final String _whenToUse;
  String get whenToUse => tr(_whenToUse);
  final LessonCategory category;
  final int orderInCategory;

  /// Phase 1: extremely short intro text (2-3 lines max).
  final String _explanation;
  String get explanation => tr(_explanation);

  /// Phase 2: concept cards — 6 visual sections (what, when, advantage, look for, mistakes, tip).
  final List<ConceptCard> conceptCards;

  /// Phase 3: guided demonstration steps with board highlights.
  final List<LessonStep> demonstration;

  /// Phase 4: practice exercises — one randomly selected each attempt.
  final List<LessonExercise> exercises;

  /// How many unique exercises needed for mastery (default 3).
  final int masteryThreshold;

  const LessonTechnique({
    required this.id,
    required String name,
    required String description,
    required String whatItSolves,
    required String whenToUse,
    required this.category,
    required this.orderInCategory,
    String explanation = '',
    this.conceptCards = const [],
    this.demonstration = const [],
    this.exercises = const [],
    this.masteryThreshold = 3,
  }) : _name = name, _description = description, _whatItSolves = whatItSolves, _whenToUse = whenToUse, _explanation = explanation;

  /// A copy of [base] that keeps its Spanish source texts, so the copy is
  /// translated when it is read and not frozen in the language of the moment.
  LessonTechnique.from(LessonTechnique base)
      : id = base.id,
        _name = base._name,
        _description = base._description,
        _whatItSolves = base._whatItSolves,
        _whenToUse = base._whenToUse,
        category = base.category,
        orderInCategory = base.orderInCategory,
        _explanation = base._explanation,
        conceptCards = base.conceptCards,
        demonstration = base.demonstration,
        exercises = base.exercises,
        masteryThreshold = base.masteryThreshold;

  bool get hasInteractiveBoard =>
      demonstration.isNotEmpty ||
      exercises.any((s) =>
          s.type == PracticeType.tapCell ||
          s.type == PracticeType.tapCells ||
          s.type == PracticeType.tapCandidate ||
          s.type == PracticeType.tapCandidates);

  bool get hasExercises => exercises.isNotEmpty;
}

/// One of 6 concept cards explaining the technique.
class ConceptCard {
  final String _title;

  String get title => tr(_title);
  final String _description;
  String get description => tr(_description);
  final IconType icon;

  const ConceptCard({
    required String title,
    required String description,
    this.icon = IconType.lightbulb,
  }) : _title = title, _description = description;
}

/// Icon types for concept cards.
enum IconType {
  lightbulb,
  search,
  star,
  visibility,
  warning,
  tipsAndUpdates,
}

/// One step in the guided demonstration.
class LessonStep {
  final String _title;

  String get title => tr(_title);
  final String _description;
  String get description => tr(_description);
  final List<CellHighlight> highlights;
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;

  const LessonStep({
    required String title,
    required String description,
    this.highlights = const [],
    required this.boardValues,
    this.candidates = const {},
    this.eliminations = const [],
    this.arrows = const [],
  }) : _title = title, _description = description;
}

/// One interactive exercise for Phase 3, with optional progressive hints.
class LessonExercise {
  final String id;
  final PracticeType type;
  final String _question;

  /// Names that fill the blanks of the question, translated when it is read.
  final Map<String, String> questionArgs;
  String get question => questionArgs.isEmpty
      ? tr(_question)
      : trf(_question, {for (final e in questionArgs.entries) e.key: tr(e.value)});
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellHighlight> highlights;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;
  final dynamic correctAnswer;
  final String _feedbackCorrect;
  String get feedbackCorrect => tr(_feedbackCorrect);
  final String _feedbackIncorrect;
  String get feedbackIncorrect => tr(_feedbackIncorrect);
  final List<int> allowedTargets;
  final List<ProgressiveHint> hints;

  const LessonExercise({
    this.id = '',
    required this.type,
    required String question,
    this.questionArgs = const {},
    this.boardValues = const [],
    this.candidates = const {},
    this.highlights = const [],
    this.eliminations = const [],
    this.arrows = const [],
    required this.correctAnswer,
    String feedbackCorrect = '¡Correcto!',
    String feedbackIncorrect = 'Intenta de nuevo.',
    this.allowedTargets = const [],
    this.hints = const [],
  })  : _question = question,
        _feedbackCorrect = feedbackCorrect,
        _feedbackIncorrect = feedbackIncorrect;
}

/// A progressive hint level for when the player gets stuck.
class ProgressiveHint {
  final String _text;
  String get text => tr(_text);

  /// Cells to highlight when this hint is shown.
  final List<int>? highlightCells;

  /// Candidates to highlight when this hint is shown.
  final Map<int, Set<int>>? highlightCandidates;

  /// Arrows to show when this hint is shown.
  final List<BoardArrow>? arrows;

  const ProgressiveHint({
    required String text,
    this.highlightCells,
    this.highlightCandidates,
    this.arrows,
  }) : _text = text;
}

/// Types of interactive exercise.
enum PracticeType {
  tapCell,
  tapCells,
  tapCandidate,
  tapCandidates,
  identifyPattern,
  findError,
  completeStep,
}

class CellHighlight {
  final int cellIndex;
  final String color;

  const CellHighlight({required this.cellIndex, required this.color});
}

class CellElimination {
  final int cellIndex;
  final int candidate;

  const CellElimination({required this.cellIndex, required this.candidate});
}

class BoardArrow {
  final int fromIndex;
  final int? toIndex;

  const BoardArrow({required this.fromIndex, this.toIndex});
}


