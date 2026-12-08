import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_screen.dart';
import 'package:flutter_app/features/campaign/presentation/world_background.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_app/features/learning/presentation/academy_screen.dart';
import 'package:flutter_app/features/profile/presentation/profile_screen.dart';
import 'package:flutter_app/features/progression/presentation/missions_screen.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/features/stats/presentation/achievements_screen.dart';
import 'package:flutter_app/features/stats/presentation/stats_screen.dart';
import 'package:flutter_app/features/wheel/presentation/lucky_wheel_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester tester, Widget screen, [Size size = const Size(360, 780)]) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
  // Two pumps: entry animations start on the first and finish on the second.
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

/// Every label under [of] is drawn whole, on one line.
void _expectWholeLabels(WidgetTester tester, Finder of) {
  final texts = find.descendant(of: of, matching: find.byType(RichText));
  expect(texts, findsWidgets);
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(paragraph.size.width, greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5),
        reason: paragraph.text.toPlainText());
  }
}

void main() {
  testWidgets('shop tab names are never cut', (tester) async {
    await _open(tester, const ShopScreen());
    _expectWholeLabels(tester, find.byType(TabBar));
    await _close(tester);
  });

  testWidgets('assist mode names stay on one line', (tester) async {
    await _open(tester, const SettingsScreen());
    _expectWholeLabels(tester, find.byWidgetPredicate((w) => w is SegmentedButton));
    await _close(tester);
  });

  testWidgets('the academy back button does not sit on the title', (tester) async {
    await _open(tester, const AcademyScreen());
    final back = tester.getRect(find.byType(IconButton).first);
    final title = tester.getRect(find.byKey(const Key('academy-title')));
    expect(back.overlaps(title), isFalse);
    await _close(tester);
  });

  for (final (name, screen) in <(String, Widget)>[
    ('stats', const StatsScreen()),
    ('achievements', const AchievementsScreen()),
    ('missions', const MissionsScreen()),
    ('profile', const ProfileScreen()),
    ('customization', const CustomizationScreen()),
    ('wheel', const LuckyWheelScreen()),
  ]) {
    testWidgets('$name wears the candy banner header', (tester) async {
      await _open(tester, screen);
      expect(find.descendant(of: find.byType(AppBar), matching: find.byType(CandyBanner)), findsOneWidget);
      await _close(tester);
    });
  }

  testWidgets('the wheel spins with a candy button', (tester) async {
    await _open(tester, const LuckyWheelScreen());
    expect(find.byType(CandyButton), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the wheel prize is shown on a candy panel', (tester) async {
    await _open(tester, const LuckyWheelScreen());
    // Loading and paying the prize are saved between frames: real async time.
    Future<void> wait() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    await wait();
    expect(tester.widget<CandyButton>(find.byType(CandyButton)).onPressed, isNotNull);
    await tester.tap(find.byType(CandyButton));
    await wait();
    expect(find.byType(CandyPanel), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
    await _close(tester);
  });

  testWidgets('locked worlds already show their art', (tester) async {
    await _open(tester, const CampaignScreen());
    expect(find.descendant(of: find.byKey(const Key('world-2')), matching: find.byType(WorldScenery)), findsOneWidget);
    await _close(tester);
  });
}
