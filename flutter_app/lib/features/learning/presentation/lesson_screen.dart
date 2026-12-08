import '../../economy/application/quest_granter.dart';
import '../../rewards/application/reward_queue_provider.dart';
import '../../rewards/presentation/reward_overlay_widget.dart';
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
import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/game_modal_card.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/achievement.dart';
import '../../../l10n/l10n.dart';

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

    // What the lesson unlocks waits until its result is closed.
    final gate = ref.read(rewardGateProvider.notifier)..hold();

    final alreadyDone = ref.read(learningProvider.notifier).isCompleted(_lesson!.id);
    final xpAlreadyAwarded = ref.read(learningProvider.notifier).isXpAwarded(_lesson!.id);
    final firstTime = !alreadyDone;

    await ref.read(learningProvider.notifier).markPracticed(_lesson!.id);
    await ref.read(learningProvider.notifier).completeLesson(
      _lesson!.id,
      awardXp: !xpAlreadyAwarded,
    );
    // Some pieces hide in the Academy.
    await ref.read(questGranterProvider).sync();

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

    if (!mounted) {
      gate.release();
      return;
    }
    final leave = await _showCompletionDialog(firstTime, xpEarned, newlyUnlocked);
    if (leave != true || !mounted) {
      gate.release();
      return;
    }
    await showHeldRewards(context, ref);
    if (mounted) Navigator.pop(context);
  }

  /// True when the player asks to go back to the Academy.
  Future<bool?> _showCompletionDialog(
      bool firstTime, int xp, List<String> newAchievements) {
    final lesson = _lesson!;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => GameModalCard(
        onClose: () => Navigator.pop(ctx, true),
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
              firstTime ? context.l10n.learningTecnicaDominada : context.l10n.learningTecnicaPracticada,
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
                child: Text(context.l10n.learningXp(xp),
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
              Text(context.l10n.learningRepeticionDePracticaSin,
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
              child: CandyButton(
                label: context.l10n.learningVolverALaAcademia,
                expand: true,
                onPressed: () => Navigator.pop(ctx, true),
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
        appBar: AppBar(title: Text(context.l10n.menuAcademia)),
        body: Center(child: Text(context.l10n.learningLeccionNoEncontrada)),
      );
    }

    final lesson = _lesson!;
    final catColor = Color(lesson.category.color);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.name,
            style: TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: CandySheet(
          child: SizedBox.expand(
            child: switch (_phase) {
              _LessonPhase.explanation =>
                _buildExplanationPhase(lesson, catColor),
              _LessonPhase.demonstration =>
                _buildDemonstrationPhase(lesson, catColor),
              _LessonPhase.practice => _buildPracticePhase(lesson, catColor),
            },
          ),
        ),
      ),
    );
  }

  /// Scrollable column of a phase, kept readable on wide screens. A short one
  /// is centred, and the [footer] stays on screen however long the page is.
  Widget _phasePage(List<Widget> children, {Widget? footer}) {
    const maxWidth = BoxConstraints(maxWidth: 720);
    final padding = EdgeInsets.fromLTRB(10, 16, 10, footer == null ? 32 : 12);
    final page = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minHeight: (box.maxHeight - padding.vertical).clamp(0, double.infinity)),
          child: Center(
            child: ConstrainedBox(
              constraints: maxWidth,
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    );
    if (footer == null) return page;
    return Column(
      children: [
        Expanded(child: page),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
          child: Center(child: ConstrainedBox(constraints: maxWidth, child: footer)),
        ),
      ],
    );
  }

  Widget _text(String value, {double size = 16}) => Text(
        value,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w500,
          color: Colors.white,
          height: 1.45,
        ),
      );

  Widget _panel(Color accent, Widget child) => SizedBox(
        width: double.infinity,
        child: CandyPanel(accent: accent, tinted: true, child: child),
      );

  // ── Phase 1: Explanation ────────────────────────────────────────

  Widget _buildExplanationPhase(LessonTechnique lesson, Color catColor) {
    return _phasePage([
      CandyBanner(lesson.category.label.toUpperCase(), color: catColor),
      const SizedBox(height: 20),
      Text(
        lesson.name,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: CandyFonts.display,
          fontSize: 32,
          height: 1.15,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: candyTextShadow,
        ),
      ),
      const SizedBox(height: 18),
      _panel(
        catColor,
        _text(
          lesson.explanation.isNotEmpty ? lesson.explanation : lesson.description,
          size: 18,
        ),
      ),
      const SizedBox(height: 24),
      CandyButton(
        label: context.l10n.learningVerDemostracion,
        icon: Icons.play_arrow,
        height: 58,
        onPressed: _goToDemonstration,
      ),
    ]);
  }

  // ── Phase 2: Demonstration ──────────────────────────────────────

  Widget _buildDemonstrationPhase(LessonTechnique lesson, Color catColor) {
    final steps = lesson.demonstration;
    if (steps.isEmpty) return const SizedBox.shrink();

    final step = steps[_demoStep.clamp(0, steps.length - 1)];
    final isLast = _demoStep >= steps.length - 1;

    // The board gives up height so the banner, the step text and the buttons fit.
    return LayoutBuilder(builder: (context, box) => _phasePage([
      CandyBanner(context.l10n.learningDemostracion(_demoStep + 1, steps.length),
        color: catColor,
        fontSize: 16,
      ),
      const SizedBox(height: 14),
      LessonBoardWidget(
        boardValues: step.boardValues,
        candidates: step.candidates,
        highlights: step.highlights,
        eliminations: step.eliminations,
        arrows: step.arrows,
        size: math.min(LessonBoardWidget.sizeFor(MediaQuery.sizeOf(context)),
            math.max(240, box.maxHeight - 260)),
      ),
      const SizedBox(height: 14),
      _panel(
        catColor,
        Column(
          children: [
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: CandyColors.gold,
              ),
            ),
            const SizedBox(height: 4),
            _text(step.description),
          ],
        ),
      ),
    ], footer: Row(
        children: [
          if (_demoStep > 0) ...[
            Expanded(
              child: CandyButton(
                label: context.l10n.learningAnterior,
                icon: Icons.arrow_back,
                color: CandyColors.blue,
                expand: true,
                onPressed: _onDemoPrev,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: CandyButton(
              label: isLast ? context.l10n.learningIrALaPractica : context.l10n.campaignSiguiente,
              icon: isLast ? Icons.check : Icons.arrow_forward,
              expand: true,
              onPressed: isLast ? _onDemoComplete : _onDemoNext,
            ),
          ),
        ],
      )));
  }

  // ── Phase 3: Practice ───────────────────────────────────────────

  Widget _buildPracticePhase(LessonTechnique lesson, Color catColor) {
    final ex = _currentExercise;
    if (ex == null) {
      return Center(child: Text(context.l10n.learningNoHayEjerciciosDisponibles));
    }
    final hasBoard = ex.type == PracticeType.tapCell ||
        ex.type == PracticeType.tapCells ||
        ex.boardValues.any((v) => v != 0) ||
        ex.candidates.isNotEmpty;

    return _phasePage([
      CandyBanner(context.l10n.learningPractica, color: catColor, fontSize: 16),
      const SizedBox(height: 14),

      // Question
      _panel(catColor, _text(ex.question, size: 17)),
      const SizedBox(height: 16),

      // Board (if used in this practice)
      if (hasBoard) ...[
        LessonBoardWidget(
          boardValues: ex.boardValues,
          candidates: ex.candidates,
          highlights: ex.highlights,
          eliminations: ex.eliminations,
          size: LessonBoardWidget.sizeFor(MediaQuery.sizeOf(context)),
          interactive: ex.type == PracticeType.tapCell ||
              ex.type == PracticeType.tapCells,
          selectedCells: _selectedCells,
          allowedTargets: ex.allowedTargets,
          onCellTap: _onCellTap,
        ),
        const SizedBox(height: 16),
      ],

      // Candidate value buttons (tapCandidate mode)
      if (ex.type == PracticeType.tapCandidate) ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(9, (i) => _valueKey(i + 1, catColor)),
        ),
        const SizedBox(height: 16),
      ],

      // Multi-select confirm button
      if (ex.type == PracticeType.tapCells ||
          ex.type == PracticeType.tapCandidate)
        CandyButton(
          label: context.l10n.learningConfirmar,
          icon: Icons.check,
          onPressed: (ex.type == PracticeType.tapCells
                      ? _selectedCells
                      : _selectedValues)
                  .isEmpty
              ? null
              : _confirmSelection,
        ),

      // Feedback
      if (_showFeedback) ...[
        const SizedBox(height: 16),
        _panel(
          _feedbackIsCorrect ? CandyColors.green : CandyColors.red,
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _feedbackIsCorrect ? Icons.check_circle : Icons.error,
                    size: 26,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _feedbackIsCorrect ? context.l10n.learningCorrecto : context.l10n.learningIncorrecto,
                    style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _text(_feedbackIsCorrect
                  ? ex.feedbackCorrect
                  : ex.feedbackIncorrect),
              if (!_feedbackIsCorrect) ...[
                const SizedBox(height: 10),
                CandyButton(
                  label: context.l10n.learningIntentarDeNuevo,
                  icon: Icons.refresh,
                  color: CandyColors.orange,
                  onPressed: _resetPractice,
                ),
              ],
            ],
          ),
        ),
      ],
    ]);
  }

  Widget _valueKey(int value, Color color) {
    final selected = _selectedValues.contains(value);
    return GestureDetector(
      onTap: () => _onValueTap(value),
      child: AnimatedContainer(
        duration: 200.ms,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? CandyColors.gold : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 4)),
          ],
        ),
        child: Center(
          child: Text(
            '$value',
            style: TextStyle(
              fontFamily: CandyFonts.display,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2A0F66),
            ),
          ),
        ),
      ),
    );
  }
}
