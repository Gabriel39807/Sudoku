import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_app/features/challenge/presentation/streak_hub_modal.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime(2026, 6, 10, 12);

/// Opens the streak hub with a saved streak of [streak] days whose last win was
/// [lastWinDaysAgo] days ago (null = never).
Future<void> openHub(
  WidgetTester tester, {
  required int streak,
  int? lastWinDaysAgo = 0,
  int best = 0,
  int shields = 0,
}) async {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(Wallet(streakShields: shields).toJson()),
    'daily_streak': jsonEncode(DailyStreak(
      currentStreak: streak,
      bestStreak: best > streak ? best : streak,
      lastDailyDate: lastWinDaysAgo == null ? null : DateTime(2026, 6, 10 - lastWinDaysAgo, 9),
      claimedMilestones: const {3, 7, 14, 30, 60, 100},
    ).toJson()),
  });
  final container = ProviderContainer(overrides: [streakClockProvider.overrideWithValue(() => _today)]);
  addTearDown(container.dispose);
  await container.read(walletProvider.notifier).ready;
  await container.read(streakProvider.notifier).ready;

  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showStreakHub(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1200));
}

int shieldSlots(WidgetTester tester) => tester
    .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('shield-slot-')))
    .length;

void main() {
  testWidgets('is called "Racha diaria" and shows the real streak', (tester) async {
    await openHub(tester, streak: 8);
    expect(find.text('RACHA DIARIA'), findsOneWidget);
    expect(find.text('DÍA 8'), findsOneWidget);
  });

  group('today', () {
    testWidgets('says so when today was already won', (tester) async {
      await openHub(tester, streak: 8, lastWinDaysAgo: 0);
      expect(find.text('Hoy ya sumaste tu día'), findsOneWidget);
    });

    testWidgets('asks for a win when yesterday was the last', (tester) async {
      await openHub(tester, streak: 8, lastWinDaysAgo: 1);
      expect(find.text('Hoy ya sumaste tu día'), findsNothing);
      expect(find.text('Gana hoy un desafío diario o un nivel de campaña para seguir con tu racha'), findsOneWidget);
    });

    testWidgets('invites a new player to start', (tester) async {
      await openHub(tester, streak: 0, lastWinDaysAgo: null);
      expect(find.text('Gana hoy un desafío diario o un nivel de campaña para empezar tu racha'), findsOneWidget);
    });
  });

  group('a streak with missed days', () {
    testWidgets('that nothing covers is shown as lost, not as the stale number', (tester) async {
      await openHub(tester, streak: 12, lastWinDaysAgo: 6, best: 12);
      expect(find.text('DÍA 0'), findsOneWidget);
      expect(find.text('DÍA 12'), findsNothing);
      expect(find.text('Perdiste tu racha. ¡Gana hoy para empezar otra!'), findsOneWidget);
      expect(find.text('Mejor racha: 12'), findsOneWidget);
    });

    testWidgets('that the shields cover keeps its number and says how', (tester) async {
      await openHub(tester, streak: 12, lastWinDaysAgo: 3, shields: 2);
      expect(find.text('DÍA 12'), findsOneWidget);
      expect(find.text('Faltaste 2 días: tus protectores los cubrirán al ganar hoy'), findsOneWidget);
    });
  });

  group('shields', () {
    testWidgets('show the real count against the real cap', (tester) async {
      await openHub(tester, streak: 8, shields: 2);
      expect(find.text('2/${EconomyConfig.maxStreakShields}'), findsOneWidget);
      expect(shieldSlots(tester), EconomyConfig.maxStreakShields);
    });

    testWidgets('show zero when the player has none', (tester) async {
      await openHub(tester, streak: 8, shields: 0);
      expect(find.text('0/${EconomyConfig.maxStreakShields}'), findsOneWidget);
    });
  });

  group('active bonuses', () {
    testWidgets('are listed when the streak has earned them', (tester) async {
      await openHub(tester, streak: 14);
      expect(find.text('BONUS ACTIVOS'), findsOneWidget);
      expect(find.text('Gemas +5 %'), findsOneWidget);
      expect(find.text('XP +10 %'), findsOneWidget);
    });

    testWidgets('the 30-day gem bonus replaces the 7-day one', (tester) async {
      await openHub(tester, streak: 30);
      expect(find.text('Gemas +10 %'), findsOneWidget);
      expect(find.text('Gemas +5 %'), findsNothing);
    });

    testWidgets('tell the player what to aim for when there are none', (tester) async {
      await openHub(tester, streak: 3);
      expect(find.text('BONUS ACTIVOS'), findsNothing);
      expect(find.text('Sin bonus activos: llega a 7 días para ganar +5 % de gemas por partida'), findsOneWidget);
    });

    testWidgets('are gone when the streak was lost', (tester) async {
      await openHub(tester, streak: 30, lastWinDaysAgo: 5);
      expect(find.text('BONUS ACTIVOS'), findsNothing);
      expect(find.text('Gemas +10 %'), findsNothing);
    });
  });

  testWidgets('shows the next milestone and every reward of the spec', (tester) async {
    await openHub(tester, streak: 5);
    expect(find.text('PRÓXIMO HITO'), findsOneWidget);
    expect(find.text('RECOMPENSAS DE LA RACHA DIARIA'), findsOneWidget);
    expect(find.text('Marco Legendario'), findsOneWidget);
  });
}
