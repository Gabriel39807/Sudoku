import 'package:flutter/material.dart';
import 'package:flutter_app/features/learning/data/lesson_catalog.dart';
import 'package:flutter_app/features/learning/domain/lesson.dart';
import 'package:flutter_app/features/learning/presentation/lesson_board_widget.dart';
import 'package:flutter_app/features/learning/presentation/lesson_screen.dart';
import 'package:flutter_app/features/progression/data/progression_storage.dart';
import 'package:flutter_app/features/progression/domain/player_level.dart';
import 'package:flutter_app/features/rewards/presentation/reward_overlay_widget.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // One lesson away from level 5.
    var player = const PlayerLevel();
    while (PlayerLevel.addXp(player, 1).level < 5) {
      player = PlayerLevel.addXp(player, 1);
    }
    await ProgressionStorage.savePlayerLevel(player);
  });

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Saving takes real time, more of it when the whole suite is running.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await wait(tester);
    }
    expect(finder, findsWidgets);
  }

  Future<void> press(WidgetTester tester, String label) async {
    final button = find.widgetWithText(CandyButton, label);
    expect(button, findsOneWidget, reason: label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await wait(tester);
  }

  testWidgets('a level gained in a lesson is shown after the lesson result', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: navigator,
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('academy'))),
        GoRoute(path: '/lesson', builder: (context, state) => const LessonScreen()),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => Stack(
          children: [child!, RewardOverlayWidget(navigatorKey: navigator)],
        ),
      ),
    ));
    router.push('/lesson', extra: 'naked_single');
    await wait(tester);

    final lesson = LessonTechniqueRegistry.byId('naked_single')!;
    await press(tester, 'VER DEMOSTRACIÓN');
    for (var i = 1; i < lesson.demonstration.length; i++) {
      await press(tester, 'SIGUIENTE');
    }
    await press(tester, 'IR A LA PRÁCTICA');

    final board = tester.widget<LessonBoardWidget>(find.byType(LessonBoardWidget));
    final exercise = lesson.exercises.firstWhere((e) => identical(e.boardValues, board.boardValues));
    expect(exercise.type, PracticeType.tapCell);
    board.onCellTap!((exercise.correctAnswer as List<int>).first);
    await waitFor(tester, find.text('VOLVER A LA ACADEMIA'));

    // The lesson result comes first, alone.
    expect(find.text('VOLVER A LA ACADEMIA'), findsOneWidget);
    expect(find.byType(RewardSummaryDialog), findsNothing);

    await press(tester, 'VOLVER A LA ACADEMIA');
    await waitFor(tester, find.byType(RewardSummaryDialog));
    expect(find.byType(RewardSummaryDialog), findsOneWidget);
    expect(find.textContaining('Nivel 5'), findsWidgets);
  });
}
