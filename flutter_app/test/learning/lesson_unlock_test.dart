import 'package:flutter_app/features/learning/application/learning_provider.dart';
import 'package:flutter_app/features/learning/data/lesson_catalog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('lessons stay locked unless the test build asks to open them', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(unlockAllLessonsProvider), isFalse);
    final notifier = container.read(learningProvider.notifier);
    expect(notifier.isUnlocked('sue_de_coq'), isFalse);
  });

  test('test unlock opens every lesson without writing progress', () async {
    final container = ProviderContainer(
      overrides: [unlockAllLessonsProvider.overrideWithValue(true)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(learningProvider.notifier);
    for (final lesson in LessonTechniqueRegistry.all()) {
      expect(notifier.isUnlocked(lesson.id), isTrue, reason: lesson.id);
    }
    expect(notifier.isUnlocked('no_such_lesson'), isFalse);
    expect(notifier.completedCount, 0);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });
}
