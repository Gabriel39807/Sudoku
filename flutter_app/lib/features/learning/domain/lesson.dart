import 'lesson_category.dart';

/// A Sudoku solving technique lesson with premium 8-stage flow.
class LessonTechnique {
  final String id;
  final String name;
  final String description;
  final String whatItSolves;
  final String whenToUse;
  final LessonCategory category;
  final int orderInCategory;

  /// Phase 1: extremely short intro text (2-3 lines max).
  final String explanation;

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
    required this.name,
    required this.description,
    required this.whatItSolves,
    required this.whenToUse,
    required this.category,
    required this.orderInCategory,
    this.explanation = '',
    this.conceptCards = const [],
    this.demonstration = const [],
    this.exercises = const [],
    this.masteryThreshold = 3,
  });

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
  final String title;
  final String description;
  final IconType icon;

  const ConceptCard({
    required this.title,
    required this.description,
    this.icon = IconType.lightbulb,
  });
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
  final String title;
  final String description;
  final List<CellHighlight> highlights;
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;

  const LessonStep({
    required this.title,
    required this.description,
    this.highlights = const [],
    required this.boardValues,
    this.candidates = const {},
    this.eliminations = const [],
    this.arrows = const [],
  });
}

/// One interactive exercise for Phase 3, with optional progressive hints.
class LessonExercise {
  final String id;
  final PracticeType type;
  final String question;
  final List<int> boardValues;
  final Map<int, Set<int>> candidates;
  final List<CellHighlight> highlights;
  final List<CellElimination> eliminations;
  final List<BoardArrow> arrows;
  final dynamic correctAnswer;
  final String feedbackCorrect;
  final String feedbackIncorrect;
  final List<int> allowedTargets;
  final List<ProgressiveHint> hints;

  const LessonExercise({
    this.id = '',
    required this.type,
    required this.question,
    this.boardValues = const [],
    this.candidates = const {},
    this.highlights = const [],
    this.eliminations = const [],
    this.arrows = const [],
    required this.correctAnswer,
    this.feedbackCorrect = '¡Correcto!',
    this.feedbackIncorrect = 'Intenta de nuevo.',
    this.allowedTargets = const [],
    this.hints = const [],
  });
}

/// A progressive hint level for when the player gets stuck.
class ProgressiveHint {
  final String text;

  /// Cells to highlight when this hint is shown.
  final List<int>? highlightCells;

  /// Candidates to highlight when this hint is shown.
  final Map<int, Set<int>>? highlightCandidates;

  /// Arrows to show when this hint is shown.
  final List<BoardArrow>? arrows;

  const ProgressiveHint({
    required this.text,
    this.highlightCells,
    this.highlightCandidates,
    this.arrows,
  });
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


