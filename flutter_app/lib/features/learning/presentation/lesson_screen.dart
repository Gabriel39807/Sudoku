import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/lesson.dart';
import '../domain/lesson_category.dart';
import '../data/lesson_catalog.dart';
import '../application/learning_provider.dart';
import 'lesson_board_widget.dart';
import '../../../shared/widgets/game_modal_card.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/achievement.dart';

enum _LessonPhase { explanation, demonstration, practice }

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  LessonTechnique? _lesson;
  _LessonPhase _phase = _LessonPhase.explanation;
  int _demoStep = 0;
  bool _practiceDone = false;

  // Current exercise (randomly selected from exercises list)
  LessonExercise? _currentExercise;

  // Interactive state
  final Set<int> _selectedCells = {};
  final Set<int> _selectedValues = {};
  bool _showFeedback = false;
  bool _feedbackIsCorrect = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lessonId = GoRouterState.of(context).extra as String?;
    if (lessonId != null && _lesson == null) {
      _lesson = LessonTechniqueRegistry.byId(lessonId);
    }
  }

  // ── Phase transitions ───────────────────────────────────────────

  void _goToDemonstration() {
    setState(() {
      _phase = _LessonPhase.demonstration;
      _demoStep = 0;
    });
  }

  void _goToPractice() {
    setState(() {
      _phase = _LessonPhase.practice;
      _selectedCells.clear();
      _selectedValues.clear();
      _showFeedback = false;
      _feedbackIsCorrect = false;
      _practiceDone = false;
      _currentExercise = _randomExercise();
    });
  }

  void _onDemoNext() {
    final steps = _lesson!.demonstration;
    if (_demoStep < steps.length - 1) {
      setState(() => _demoStep++);
    }
  }

  void _onDemoPrev() {
    if (_demoStep > 0) {
      setState(() => _demoStep--);
    }
  }

  void _onDemoComplete() {
    _goToPractice();
  }

  LessonExercise? _randomExercise() {
    if (_lesson == null || _lesson!.exercises.isEmpty) return null;
    final exs = List<LessonExercise>.from(_lesson!.exercises);
    exs.shuffle(math.Random());
    return exs.first;
  }

  // ── Practice interaction ────────────────────────────────────────

  void _onCellTap(int idx) {
    if (_practiceDone || _currentExercise == null) return;
    final ex = _currentExercise!;
    if (ex.type != PracticeType.tapCell && ex.type != PracticeType.tapCells) return;

    setState(() {
      if (ex.type == PracticeType.tapCell) {
        _selectedCells.clear();
        _selectedCells.add(idx);
        _validatePractice();
      } else {
        if (_selectedCells.contains(idx)) {
          _selectedCells.remove(idx);
        } else {
          _selectedCells.add(idx);
        }
      }
    });
  }

  void _onValueTap(int value) {
    if (_practiceDone || _currentExercise == null) return;
    if (_currentExercise!.type != PracticeType.tapCandidate) return;

    setState(() {
      if (_selectedValues.contains(value)) {
        _selectedValues.remove(value);
      } else {
        _selectedValues.add(value);
      }
    });
  }

  void _confirmSelection() {
    _validatePractice();
  }

  void _validatePractice() {
    if (_currentExercise == null) return;
    final ex = _currentExercise!;
    bool correct;

    switch (ex.type) {
      case PracticeType.tapCell:
        final answers = (ex.correctAnswer as List<int>?) ?? [];
        correct = _selectedCells.intersection(answers.toSet()).isNotEmpty;
      case PracticeType.tapCells:
        final answers = (ex.correctAnswer as List<int>?) ?? [];
        correct = _selectedCells.length == answers.length &&
            _selectedCells.containsAll(answers);
      case PracticeType.tapCandidate:
        final answers = (ex.correctAnswer as List<int>?) ?? [];
        correct = _selectedValues.length == answers.length &&
            _selectedValues.containsAll(answers);
      case PracticeType.tapCandidates:
      case PracticeType.findError:
      case PracticeType.completeStep:
      case PracticeType.identifyPattern:
        correct = true;
    }

    setState(() {
      _showFeedback = true;
      _feedbackIsCorrect = correct;
    });

    if (correct) {
      _completeLesson();
    }
  }

  void _resetPractice() {
    setState(() {
      _selectedCells.clear();
      _selectedValues.clear();
      _showFeedback = false;
      _feedbackIsCorrect = false;
      _practiceDone = false;
    });
  }

  // ── Lesson completion ───────────────────────────────────────────

  Future<void> _completeLesson() async {
    if (_lesson == null) return;
    setState(() => _practiceDone = true);

    final alreadyDone = ref.read(learningProvider.notifier).isCompleted(_lesson!.id);
    final xpAlreadyAwarded = ref.read(learningProvider.notifier).isXpAwarded(_lesson!.id);
    final firstTime = !alreadyDone;

    await ref.read(learningProvider.notifier).markPracticed(_lesson!.id);
    await ref.read(learningProvider.notifier).completeLesson(
      _lesson!.id,
      awardXp: !xpAlreadyAwarded,
    );

    int xpEarned = 0;
    List<String> newlyUnlocked = [];

    if (!xpAlreadyAwarded) {
      xpEarned = _lesson!.category.xpReward;
      await ref.read(playerLevelProvider.notifier).addXp(xpEarned);

      final completed = ref.read(learningProvider.notifier).completedCount;
      final achievementsToCheck = <String, int>{
        'lesson_1': completed,
        'lesson_10': completed,
        'lesson_25': completed,
        'lesson_40': completed,
        'lesson_55': completed,
        'all_lessons': completed,
      };
      final learningState = ref.read(learningProvider);
      final catMap = <String, LessonCategory>{
        'category_beginner': LessonCategory.beginner,
        'category_intermediate': LessonCategory.intermediate,
        'category_advanced': LessonCategory.advanced,
        'category_expert': LessonCategory.expert,
        'category_master': LessonCategory.master,
      };
      for (final entry in catMap.entries) {
        final catTechs = LessonTechniqueRegistry.byCategory(entry.value);
        final catDone = catTechs.where(
          (t) => learningState[t.id]?.completed ?? false,
        ).length;
        if (catDone >= catTechs.length) {
          achievementsToCheck[entry.key] = catDone;
        }
      }
      newlyUnlocked = await ref.read(achievementsProvider.notifier)
          .checkBatch(achievementsToCheck);
    }

    if (!mounted) return;
    _showCompletionDialog(firstTime, xpEarned, newlyUnlocked);
  }

  void _showCompletionDialog(
      bool firstTime, int xp, List<String> newAchievements) {
    final lesson = _lesson!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => GameModalCard(
        onClose: () {
          Navigator.pop(ctx);
          Navigator.pop(context);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              firstTime ? Icons.auto_stories : Icons.replay,
              size: 48,
              color: firstTime ? Colors.greenAccent : Colors.amber,
            ),
            const SizedBox(height: 12),
            Text(
              firstTime ? '¡Técnica Dominada!' : 'Técnica Practicada',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              lesson.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            if (firstTime && xp > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '+$xp XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent,
                  ),
                ),
              ),
            ],
            if (!firstTime) ...[
              const SizedBox(height: 8),
              Text(
                'Repetición de práctica — sin XP adicional',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ],
            if (newAchievements.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...newAchievements.map((id) {
                final a = AchievementRegistry.byId(id);
                if (a == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events, size: 16,
                          color: Colors.amber),
                      const SizedBox(width: 6),
                      Text(a.title,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber)),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: const Text('VOLVER A LA ACADEMIA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Academia')),
        body: const Center(child: Text('Lección no encontrada')),
      );
    }

    final lesson = _lesson!;
    final catColor = Color(lesson.category.color);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: switch (_phase) {
        _LessonPhase.explanation => _buildExplanationPhase(lesson, catColor),
        _LessonPhase.demonstration =>
            _buildDemonstrationPhase(lesson, catColor),
        _LessonPhase.practice => _buildPracticePhase(lesson, catColor),
      },
    );
  }

  // ── Phase 1: Explanation ────────────────────────────────────────

  Widget _buildExplanationPhase(LessonTechnique lesson, Color catColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                lesson.category.label,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800,
                  letterSpacing: 1.5, color: catColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            lesson.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(
            lesson.explanation.isNotEmpty ? lesson.explanation : lesson.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14, color: Colors.white.withValues(alpha: 0.7), height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 240, height: 50,
              child: ElevatedButton.icon(
                onPressed: _goToDemonstration,
                icon: const Icon(Icons.play_arrow, size: 20),
                label: const Text('VER DEMOSTRACIÓN'),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ── Phase 2: Demonstration ──────────────────────────────────────

  Widget _buildDemonstrationPhase(LessonTechnique lesson, Color catColor) {
    final steps = lesson.demonstration;
    if (steps.isEmpty) return const SizedBox.shrink();

    final step = steps[_demoStep.clamp(0, steps.length - 1)];
    final isLast = _demoStep >= steps.length - 1;
    final totalSteps = steps.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'DEMOSTRACIÓN · $_demoStep/$totalSteps',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  color: catColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          LessonBoardWidget(
            boardValues: step.boardValues,
            candidates: step.candidates,
            highlights: step.highlights,
            eliminations: step.eliminations,
            arrows: step.arrows,
            size: MediaQuery.of(context).size.width - 64,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.touch_app, size: 16, color: catColor),
                    const SizedBox(width: 8),
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: catColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  step.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (_demoStep > 0)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _onDemoPrev,
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('ANTERIOR'),
                  ),
                ),
              if (_demoStep > 0) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLast ? _onDemoComplete : _onDemoNext,
                  icon: Icon(
                    isLast ? Icons.check : Icons.arrow_forward,
                    size: 16,
                  ),
                  label: Text(isLast ? 'IR A LA PRÁCTICA' : 'SIGUIENTE'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ── Phase 3: Practice ───────────────────────────────────────────

  Widget _buildPracticePhase(LessonTechnique lesson, Color catColor) {
    final ex = _currentExercise;
    if (ex == null) {
      return const Center(child: Text('No hay ejercicios disponibles'));
    }
    final hasBoard = ex.type == PracticeType.tapCell ||
        ex.type == PracticeType.tapCells ||
        ex.boardValues.any((v) => v != 0) ||
        ex.candidates.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'PRÁCTICA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  color: catColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Question
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Text(
              ex.question,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Board (if used in this practice)
          if (hasBoard) ...[
            LessonBoardWidget(
              boardValues: ex.boardValues,
              candidates: ex.candidates,
              highlights: ex.highlights,
              eliminations: ex.eliminations,
              size: MediaQuery.of(context).size.width - 64,
              interactive: ex.type == PracticeType.tapCell ||
                  ex.type == PracticeType.tapCells,
              selectedCells: _selectedCells,
              allowedTargets: ex.allowedTargets,
              onCellTap: _onCellTap,
            ),
            const SizedBox(height: 16),
          ],

          // Multi-select confirm button (tapCells mode)
          if (ex.type == PracticeType.tapCells) ...[
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: _selectedCells.isEmpty ? null : _confirmSelection,
                icon: const Icon(Icons.check, size: 16),
                label: const Text('CONFIRMAR'),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Candidate value buttons (tapCandidate mode)
          if (ex.type == PracticeType.tapCandidate) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(9, (i) {
                final val = i + 1;
                final selected = _selectedValues.contains(val);
                return GestureDetector(
                  onTap: () => _onValueTap(val),
                  child: AnimatedContainer(
                    duration: 200.ms,
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected
                          ? catColor.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? catColor.withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$val',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                          color: selected ? Colors.white : Colors.white54,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: _selectedValues.isEmpty ? null : _confirmSelection,
                icon: const Icon(Icons.check, size: 16),
                label: const Text('CONFIRMAR'),
              ),
            ),
          ],

          // Feedback
          if (_showFeedback) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _feedbackIsCorrect
                    ? Colors.greenAccent.withValues(alpha: 0.1)
                    : Colors.redAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _feedbackIsCorrect
                      ? Colors.greenAccent.withValues(alpha: 0.3)
                      : Colors.redAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _feedbackIsCorrect
                            ? Icons.check_circle
                            : Icons.error,
                        size: 18,
                        color: _feedbackIsCorrect
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _feedbackIsCorrect ? '¡Correcto!' : 'Incorrecto',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _feedbackIsCorrect
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                  if (!_feedbackIsCorrect) ...[
                    const SizedBox(height: 8),
                    Text(
                      ex.feedbackIncorrect,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _resetPractice,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('INTENTAR DE NUEVO'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Correct feedback summary
          if (_practiceDone && _feedbackIsCorrect) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.greenAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                ex.feedbackCorrect,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}


