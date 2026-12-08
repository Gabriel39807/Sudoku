import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/features/notifications/application/notification_controller.dart';
import 'package:flutter_app/features/notifications/application/notification_scheduler.dart';
import 'package:flutter_app/features/notifications/domain/notification_plan.dart';
import 'package:flutter_app/features/notifications/domain/notification_prefs.dart';
import 'package:flutter_app/features/notifications/presentation/notification_prompt.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Fake implements NotificationScheduler {
  int asked = 0;
  List<PlannedNotification> planned = const [];
  bool allowed = false;
  @override
  Future<bool> requestPermission() async {
    asked++;
    allowed = true;
    return true;
  }

  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<void> replaceAll(List<PlannedNotification> items) async => planned = items;
}

class _FakeWheel extends WheelNotifier {
  @override
  WheelState build() => const WheelState(status: WheelStatus.ready);
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  Widget home, {
  required _Fake fake,
  Map<String, Object> saved = const {},
  List<Override> extra = const [],
  Size size = const Size(900, 900),
}) async {
  SharedPreferences.setMockInitialValues(saved);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    notificationSchedulerProvider.overrideWithValue(fake),
    freeSpinUsedLookupProvider.overrideWithValue(() async => false),
    ...extra,
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: home),
  ));
  await tester.pump(const Duration(seconds: 1));
  return container;
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  testWidgets('the prompt offers to turn them on, and saying yes asks the system', (tester) async {
    final fake = _Fake();
    final container = await _pump(tester, Consumer(builder: (context, ref, _) {
      return Scaffold(body: TextButton(onPressed: () => showNotificationPrompt(context), child: const Text('abrir')));
    }), fake: fake);
    await tester.tap(find.text('abrir'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('¿TE AVISAMOS?'), findsOneWidget);
    expect(find.textContaining('giro gratis'), findsOneWidget);
    await tester.tap(find.text('ACTIVAR'));
    await tester.pump(const Duration(seconds: 1));
    expect(fake.asked, 1);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.enabled);
    expect(find.text('¿TE AVISAMOS?'), findsNothing);
    await _end(tester);
  });

  testWidgets('"Ahora no" closes it without asking the system', (tester) async {
    final fake = _Fake();
    final container = await _pump(tester, Builder(builder: (context) {
      return Scaffold(body: TextButton(onPressed: () => showNotificationPrompt(context), child: const Text('abrir')));
    }), fake: fake);
    await tester.tap(find.text('abrir'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Ahora no'));
    await tester.pump(const Duration(seconds: 1));
    expect(fake.asked, 0);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.declined);
    await _end(tester);
  });

  testWidgets('settings show the reminders and each one can be switched', (tester) async {
    final fake = _Fake();
    final container = await _pump(tester, const SettingsScreen(), fake: fake, saved: {'notice_decision': 'enabled'}, size: const Size(900, 2200));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('AVISOS'), findsOneWidget);
    expect(find.text('Giro gratis de la ruleta'), findsOneWidget);
    expect(find.text('Desafío diario'), findsOneWidget);
    expect(find.text('Racha en riesgo'), findsOneWidget);
    await tester.tap(find.text('Racha en riesgo'));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(notificationControllerProvider).streakRisk, isFalse);
    await _end(tester);
  });

  testWidgets('in settings, turning them on asks the system; off cancels', (tester) async {
    final fake = _Fake();
    final container = await _pump(tester, const SettingsScreen(), fake: fake, size: const Size(900, 2200));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Giro gratis de la ruleta'), findsNothing);
    await tester.tap(find.text('Recordatorios'));
    await tester.pump(const Duration(seconds: 1));
    expect(fake.asked, 1);
    expect(find.text('Giro gratis de la ruleta'), findsOneWidget);
    await tester.tap(find.text('Recordatorios'));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.declined);
    expect(fake.planned, isEmpty);
    await _end(tester);
  });

  Future<void> menu(WidgetTester tester, {required bool won, Map<String, Object> saved = const {}}) async {
    await _pump(
      tester,
      const MenuScreen(),
      fake: _Fake(),
      saved: {
        'onboarding_progress': '{"hasSeenIntro":true,"tutorialCompleted":true}',
        if (won) 'daily_streak': jsonEncode(const DailyStreak(currentStreak: 1, bestStreak: 1).toJson()),
        ...saved,
      },
      size: const Size(1138, 711),
      extra: [
        wheelProvider.overrideWith(_FakeWheel.new),
      ],
    );
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('after the first win the menu asks, once', (tester) async {
    await menu(tester, won: true);
    expect(find.text('¿TE AVISAMOS?'), findsOneWidget);
    await tester.tap(find.text('Ahora no'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('¿TE AVISAMOS?'), findsNothing);
    await _end(tester);
  });

  testWidgets('before any win the menu stays quiet', (tester) async {
    await menu(tester, won: false);
    expect(find.text('¿TE AVISAMOS?'), findsNothing);
    await _end(tester);
  });

  testWidgets('who already chose is never asked again', (tester) async {
    await menu(tester, won: true, saved: {'notice_decision': 'declined'});
    expect(find.text('¿TE AVISAMOS?'), findsNothing);
    await _end(tester);
  });
}
