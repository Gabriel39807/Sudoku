import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/presentation/streak_button.dart';
import 'package:flutter_app/features/challenge/presentation/streak_hub_modal.dart';
import 'package:flutter_app/features/wheel/presentation/roulette_modal.dart';
import 'package:flutter_app/features/wheel/presentation/widgets/wheel_painter.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every shadow on screen. Re-blurring one on each frame is what made these
/// screens lag, so while idle they must not change.
List<BoxShadow> _shadows(WidgetTester tester) => [
      for (final box in tester.widgetList<DecoratedBox>(find.byType(DecoratedBox)))
        if (box.decoration case final BoxDecoration d) ...?d.boxShadow,
    ];

Future<void> _openFrom(WidgetTester tester, void Function(BuildContext) open) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(900, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) =>
              TextButton(onPressed: () => open(context), child: const Text('abrir')),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

Future<void> _expectStillShadows(WidgetTester tester) async {
  final before = _shadows(tester);
  await tester.pump(const Duration(milliseconds: 700));
  expect(_shadows(tester), before);
}

void main() {
  testWidgets('the streak button animates without re-blurring shadows', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(child: StreakButton(streak: 30, completedToday: true, onTap: () {})),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await _expectStillShadows(tester);
    await _close(tester);
  });

  testWidgets('the streak hub animates without re-blurring shadows', (tester) async {
    await _openFrom(tester, showStreakHub);
    await _expectStillShadows(tester);
    await _close(tester);
  });

  testWidgets('the roulette does not blur the screen behind it', (tester) async {
    await _openFrom(tester, showRouletteModal);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.widgetWithText(CandyBanner, 'RULETA'), findsOneWidget);
    await _expectStillShadows(tester);
    await _close(tester);
  });

  testWidgets('the wheel is painted once and only rotated', (tester) async {
    await _openFrom(tester, showRouletteModal);
    CustomPainter? painter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<WheelPainter>()
        .single;
    final first = painter();
    await tester.pump(const Duration(milliseconds: 500));
    expect(identical(painter(), first), isTrue);
    await _close(tester);
  });

  for (final size in [const Size(1138, 711), const Size(360, 740)]) {
    testWidgets('the roulette fits ${size.width.toInt()} px', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await _openFrom(tester, showRouletteModal);
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }
}
