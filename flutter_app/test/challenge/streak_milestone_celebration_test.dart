import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_events.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/challenge/application/streak_event.dart';
import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/challenge/domain/streak_milestone_grant.dart';
import 'package:flutter_app/features/challenge/presentation/streak_event_host.dart';
import 'package:flutter_app/features/challenge/presentation/streak_milestone_celebration.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/progression/domain/level_up_grant.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAudio extends AudioService {
  static final played = <AudioEvent>[];
  _RecordingAudio(super.ref);

  @override
  Future<void> play(AudioEvent event) async => played.add(event);
}

const _day3 = StreakMilestoneGrant(days: 3, tokens: 15);
const _day7 = StreakMilestoneGrant(days: 7, tokens: 30, shieldsAdded: 1, gemBonus: 0.05);
const _day100 = StreakMilestoneGrant(
  days: 100,
  tokens: 300,
  gems: 200,
  cosmetic: GrantedCosmetic(
    kind: MilestoneCosmeticKind.frame,
    id: 'frame_phoenix',
    name: 'Llama de Fénix',
    rarity: Rarity.legendary,
  ),
);

Future<void> pumpCelebration(WidgetTester tester, StreakMilestoneGrant grant, {VoidCallback? onClose}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [audioServiceProvider.overrideWith(_RecordingAudio.new)],
    child: MaterialApp(
      home: Scaffold(body: StreakMilestoneCelebration(grant: grant, onClose: onClose ?? () {})),
    ),
  ));
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  group('StreakMilestoneCelebration', () {
    testWidgets('announces the milestone and lists what was paid', (tester) async {
      await pumpCelebration(tester, _day7);
      expect(find.text('¡RACHA DE 7 DÍAS!'), findsOneWidget);
      expect(find.text('HITO DE LA RACHA DIARIA'), findsOneWidget);
      expect(find.text('+30 fichas'), findsOneWidget);
      expect(find.text('+1 protector de racha'), findsOneWidget);
      expect(find.text('+5 % de gemas en cada partida'), findsOneWidget);
    });

    testWidgets('lists a cosmetic with its rarity', (tester) async {
      await pumpCelebration(tester, _day100);
      expect(find.text('¡RACHA DE 100 DÍAS!'), findsOneWidget);
      expect(find.text('+300 fichas'), findsOneWidget);
      expect(find.text('+200 gemas'), findsOneWidget);
      expect(find.text('Marco: Llama de Fénix (LEGENDARIO)'), findsOneWidget);
    });

    testWidgets('tells the player when a full inventory was paid in tokens', (tester) async {
      await pumpCelebration(
        tester,
        const StreakMilestoneGrant(days: 7, tokens: 30, shieldCompensationTokens: 60, gemBonus: 0.05),
      );
      expect(find.text('+90 fichas'), findsOneWidget);
      expect(find.text('Protector de racha: inventario lleno, +60 fichas a cambio'), findsOneWidget);
    });

    testWidgets('wears the candy style', (tester) async {
      await pumpCelebration(tester, _day7);
      expect(find.byType(CandyPanel), findsOneWidget);
      expect(find.widgetWithText(CandyButton, '¡GENIAL!'), findsOneWidget);
    });

    testWidgets('the button closes it', (tester) async {
      var closed = 0;
      await pumpCelebration(tester, _day3, onClose: () => closed++);
      await tester.tap(find.text('¡GENIAL!'));
      expect(closed, 1);
    });

    testWidgets('fits a small phone even with every reward (scrolls instead of overflowing)', (tester) async {
      await pumpCelebration(tester, _day100);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('¡GENIAL!'), findsOneWidget);
    });

    testWidgets('plays the streak sound', (tester) async {
      _RecordingAudio.played.clear();
      await pumpCelebration(tester, _day3);
      expect(_RecordingAudio.played, [AudioEvent.streakReward]);
    });
  });

  group('StreakEventHost', () {
    Future<ProviderContainer> pumpHost(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: [audioServiceProvider.overrideWith(_RecordingAudio.new)]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => Stack(children: [?child, const StreakEventHost()]),
          home: const Scaffold(body: Center(child: Text('pantalla'))),
        ),
      ));
      return container;
    }

    testWidgets('shows nothing while there are no milestones', (tester) async {
      final c = await pumpHost(tester);
      await tester.pump();
      expect(find.text('¡GENIAL!'), findsNothing);
      c.read(streakEventProvider.notifier).emit(const StreakLost());
      await tester.pump();
      expect(find.text('¡GENIAL!'), findsNothing, reason: 'the snack bar events are not the host job');
      expect(c.read(streakEventProvider), hasLength(1), reason: 'and it leaves them for whoever shows them');
    });

    testWidgets('shows a milestone over the screen and removes it when closed', (tester) async {
      final c = await pumpHost(tester);
      c.read(streakEventProvider.notifier).emit(const StreakMilestoneReached(_day7));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('¡RACHA DE 7 DÍAS!'), findsOneWidget);
      expect(find.text('pantalla'), findsOneWidget);

      await tester.tap(find.text('¡GENIAL!'));
      await tester.pump();
      expect(find.text('¡RACHA DE 7 DÍAS!'), findsNothing);
      expect(c.read(streakEventProvider), isEmpty);
    });

    testWidgets('several milestones are shown one after the other', (tester) async {
      final c = await pumpHost(tester);
      c.read(streakEventProvider.notifier)
        ..emit(const StreakMilestoneReached(_day3))
        ..emit(const StreakMilestoneReached(_day7));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('¡RACHA DE 3 DÍAS!'), findsOneWidget);
      expect(find.text('¡RACHA DE 7 DÍAS!'), findsNothing);

      await tester.tap(find.text('¡GENIAL!'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('¡RACHA DE 7 DÍAS!'), findsOneWidget);
    });

    testWidgets('a milestone that was queued before the host existed still shows', (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: [audioServiceProvider.overrideWith(_RecordingAudio.new)]);
      addTearDown(container.dispose);
      container.read(streakEventProvider.notifier).emit(const StreakMilestoneReached(_day3));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => Stack(children: [?child, const StreakEventHost()]),
          home: const Scaffold(body: SizedBox()),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('¡RACHA DE 3 DÍAS!'), findsOneWidget);
    });
  });

  group('from a real win to the screen', () {
    testWidgets('the third consecutive win pays 15 tokens and celebrates it', (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      var day = 1;
      final container = ProviderContainer(overrides: [
        audioServiceProvider.overrideWith(_RecordingAudio.new),
        streakClockProvider.overrideWithValue(() => DateTime(2026, 6, day, 12)),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => Stack(children: [?child, const StreakEventHost()]),
          home: const Scaffold(body: SizedBox()),
        ),
      ));

      // The same call the daily challenge and the campaign make after a win.
      await tester.runAsync(() async {
        for (day = 1; day <= 3; day++) {
          await container.read(streakProvider.notifier).onDailyWin();
        }
      });
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('¡RACHA DE 3 DÍAS!'), findsOneWidget);
      expect(find.text('+15 fichas'), findsOneWidget);
      expect(container.read(walletProvider).tokens, 15);
    });
  });
}
