import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_app/features/rewards/presentation/reward_overlay_widget.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('rewards wait while a result is on screen, then show when asked', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final navigatorKey = GlobalKey<NavigatorState>();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    late WidgetRef widgetRef;
    late BuildContext screen;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        builder: (context, child) => Stack(children: [?child, RewardOverlayWidget(navigatorKey: navigatorKey)]),
        home: Consumer(builder: (context, ref, _) {
          widgetRef = ref;
          screen = context;
          return const Scaffold();
        }),
      ),
    ));
    container.read(rewardGateProvider.notifier).hold();
    container.read(rewardQueueProvider.notifier).enqueue(UnlockReward(
        id: 'x', type: RewardType.achievement, rarity: Rarity.common, title: 'Logro', cosmeticId: 'x'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(RewardSummaryDialog), findsNothing);

    var done = false;
    showHeldRewards(screen, widgetRef).then((_) => done = true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(RewardSummaryDialog), findsOneWidget);
    expect(done, isFalse, reason: 'the caller waits for the player to close it');
    await tester.tap(find.text('CONTINUAR'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(done, isTrue);
    expect(container.read(rewardGateProvider), isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
