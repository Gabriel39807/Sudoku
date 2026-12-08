import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/learning_progress.dart';
import '../domain/lesson_category.dart';
import '../data/lesson_catalog.dart';
import '../data/lesson_storage.dart';

/// Opens every lesson in a test build:
/// `flutter build apk --debug --dart-define=UNLOCK_LESSONS=true`.
/// Always false in release, so it cannot reach the store.
final unlockAllLessonsProvider = Provider<bool>(
  (ref) => kDebugMode && const bool.fromEnvironment('UNLOCK_LESSONS'),
);

class LearningNotifier extends Notifier<Map<String, LessonProgress>> {
  /// Completes when the save has been read; updates wait for it so they never
  /// overwrite the stored progress with an empty map.
  late Future<void> _ready;

  @override
  Map<String, LessonProgress> build() {
    _ready = _load();
    return {};
  }

  Future<void> _load() async {
    state = await LessonStorage.loadProgress();
  }

  int get completedCount =>
      state.values.where((p) => p.completed).length;

  int get totalCount => LessonTechniqueRegistry.all().length;

  double get progressRatio =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  bool isCompleted(String lessonId) =>
      state[lessonId]?.completed ?? false;

  bool isXpAwarded(String lessonId) =>
      state[lessonId]?.xpAwarded ?? false;

  bool isUnlocked(String lessonId) {
    final lesson = LessonTechniqueRegistry.byId(lessonId);
    if (lesson == null) return false;
    if (ref.read(unlockAllLessonsProvider)) return true;
    if (lesson.category == LessonCategory.beginner) return true;
    final catIndex = lesson.category.index;
    final prevProgress = state.values.where((p) {
      final l = LessonTechniqueRegistry.byId(p.lessonId);
      return l != null && l.category.index < catIndex;
    });
    final prevTotal = LessonTechniqueRegistry.all()
        .where((l) => l.category.index < catIndex)
        .length;
    if (prevTotal == 0) return true;
    return prevProgress.where((p) => p.completed).length >=
        (prevTotal * 0.8).ceil();
  }

  Future<void> markViewed(String lessonId) async {
    await _ready;
    final current = state[lessonId];
    state = {
      ...state,
      lessonId: LessonProgress(
        lessonId: lessonId,
        timesViewed: (current?.timesViewed ?? 0) + 1,
        completed: current?.completed ?? false,
        completedAt: current?.completedAt,
        timesPracticed: current?.timesPracticed ?? 0,
        xpAwarded: current?.xpAwarded ?? false,
      ),
    };
    await LessonStorage.saveProgress(state);
  }

  /// Marks lesson as practiced (increments counter).
  Future<void> markPracticed(String lessonId) async {
    await _ready;
    final current = state[lessonId];
    state = {
      ...state,
      lessonId: LessonProgress(
        lessonId: lessonId,
        completed: current?.completed ?? false,
        completedAt: current?.completedAt,
        timesViewed: current?.timesViewed ?? 0,
        timesPracticed: (current?.timesPracticed ?? 0) + 1,
        xpAwarded: current?.xpAwarded ?? false,
      ),
    };
    await LessonStorage.saveProgress(state);
  }

  /// Completes lesson. Does NOT award XP — caller must check [xpAwarded].
  Future<void> completeLesson(String lessonId, {bool awardXp = false}) async {
    await _ready;
    final current = state[lessonId];
    state = {
      ...state,
      lessonId: LessonProgress(
        lessonId: lessonId,
        completed: true,
        completedAt: current?.completedAt ?? DateTime.now(),
        timesViewed: current?.timesViewed ?? 0,
        timesPracticed: (current?.timesPracticed ?? 0) + 1,
        xpAwarded: (current?.xpAwarded ?? false) || awardXp,
      ),
    };
    await LessonStorage.saveProgress(state);
    await LessonStorage.saveCompletedCount(completedCount);
  }

  Future<void> reload() async {
    state = await LessonStorage.loadProgress();
  }
}

final learningProvider =
    NotifierProvider<LearningNotifier, Map<String, LessonProgress>>(
  LearningNotifier.new,
);
