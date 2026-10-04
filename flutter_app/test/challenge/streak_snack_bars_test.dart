import 'package:flutter/material.dart';
import 'package:flutter_app/app/scaffold_messenger_key.dart';
import 'package:flutter_app/features/challenge/application/streak_event.dart';
import 'package:flutter_app/features/challenge/domain/streak_milestone_grant.dart';
import 'package:flutter_app/features/challenge/presentation/streak_snack_bars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('streakEventMessage', () {
    test('one shield spent', () {
      expect(streakEventMessage(const StreakShieldConsumed(2)), '¡Protector de racha usado! Te quedan 2.');
    });

    test('several shields spent', () {
      expect(
        streakEventMessage(const StreakShieldConsumed(0, consumed: 2)),
        '¡Usaste 2 protectores de racha! Te quedan 0.',
      );
    });

    test('streak lost', () {
      expect(
        streakEventMessage(const StreakLost()),
        '¡Perdiste tu racha diaria! No tenías suficientes protectores.',
      );
    });

    test('a milestone has its own celebration, not a snack bar', () {
      expect(streakEventMessage(const StreakMilestoneReached(StreakMilestoneGrant(days: 3, tokens: 15))), isNull);
    });
  });

  group('StreakSnackBarListener', () {
    // The listener lives ABOVE the MaterialApp, where ScaffoldMessenger.of(context)
    // cannot be used: the messenger is reached through its key.
    Future<ProviderContainer> pumpApp(WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: StreakSnackBarListener(
          messengerKey: appScaffoldMessengerKey,
          child: MaterialApp(
            scaffoldMessengerKey: appScaffoldMessengerKey,
            home: const Scaffold(body: Text('pantalla')),
          ),
        ),
      ));
      return container;
    }

    testWidgets('shows the snack bar of a shield event and removes the event', (tester) async {
      final c = await pumpApp(tester);
      c.read(streakEventProvider.notifier).emit(const StreakShieldConsumed(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('¡Protector de racha usado! Te quedan 1.'), findsOneWidget);
      expect(c.read(streakEventProvider), isEmpty);
    });

    testWidgets('shows the lost-streak snack bar', (tester) async {
      final c = await pumpApp(tester);
      c.read(streakEventProvider.notifier).emit(const StreakLost());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('¡Perdiste tu racha diaria! No tenías suficientes protectores.'), findsOneWidget);
    });

    testWidgets('leaves milestones in the queue for the celebration', (tester) async {
      final c = await pumpApp(tester);
      c.read(streakEventProvider.notifier).emit(const StreakMilestoneReached(StreakMilestoneGrant(days: 3, tokens: 15)));
      await tester.pump();
      expect(find.byType(SnackBar), findsNothing);
      expect(c.read(streakEventProvider), hasLength(1));
    });
  });
}
