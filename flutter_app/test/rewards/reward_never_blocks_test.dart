import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/application/quest_granter.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_app/features/rewards/presentation/reward_overlay_widget.dart';
import 'package:flutter_app/features/smart_hints/application/hint_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Stuck implements QuestGranter {
  @override
  Future<void> sync() => Completer<void>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('leaving a result never waits forever for the rewards', (tester) async {
    final container = ProviderContainer(overrides: [questGranterProvider.overrideWithValue(_Stuck())]);
    addTearDown(container.dispose);
    late WidgetRef widgetRef;
    late BuildContext screen;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: Consumer(builder: (context, ref, _) {
        widgetRef = ref;
        screen = context;
        return const Scaffold();
      })),
    ));
    container.read(rewardGateProvider.notifier).hold();
    var done = false;
    showHeldRewards(screen, widgetRef).then((_) => done = true);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(done, isTrue);
    expect(container.read(rewardGateProvider), isFalse);
  });

  test('a hint can be offered without the engine reading itself', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final engine = container.read(hintEngineProvider.notifier);
    engine.onNumberCompleted();
    await pumpEventQueue();
  });
}
