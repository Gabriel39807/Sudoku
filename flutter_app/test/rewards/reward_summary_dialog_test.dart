import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_app/features/rewards/presentation/reward_overlay_widget.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

UnlockReward achievement(String id, String title) => UnlockReward(
      id: id,
      type: RewardType.achievement,
      rarity: Rarity.common,
      title: title,
      description: 'Cómo se ganó $title',
      cosmeticId: id,
    );

Future<ProviderContainer> pumpOverlay(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      navigatorKey: navigatorKey,
      builder: (context, child) => Stack(
        children: [?child, RewardOverlayWidget(navigatorKey: navigatorKey)],
      ),
      home: const Scaffold(),
    ),
  ));
  return container;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('rewards earned together show on a single screen', (tester) async {
    final container = await pumpOverlay(tester);
    final queue = container.read(rewardQueueProvider.notifier);
    queue.enqueue(achievement('a', 'Primera Victoria'));
    queue.enqueue(achievement('b', 'Primera Misión'));
    await settle(tester);

    expect(find.byType(RewardSummaryDialog), findsOneWidget);
    expect(find.text('Primera Victoria'), findsOneWidget);
    expect(find.text('Primera Misión'), findsOneWidget);
    expect(find.text('Cómo se ganó Primera Misión'), findsOneWidget);
    // Achievements are not equipable.
    expect(find.text('EQUIPAR'), findsNothing);
    expect(find.widgetWithText(CandyButton, 'CONTINUAR'), findsOneWidget);

    await tester.tap(find.text('CONTINUAR'));
    await settle(tester);
    expect(find.byType(RewardSummaryDialog), findsNothing);
  });

  testWidgets('equipping an earned background really equips it', (tester) async {
    final container = await pumpOverlay(tester);
    final background = BackgroundCatalog.all.last;
    // The game unlocks a reward before queueing it.
    await container.read(cosmeticInventoryProvider.notifier).unlockBackground(background.id);
    container
        .read(rewardQueueProvider.notifier)
        .enqueue(UnlockReward.fromBackground(background));
    await settle(tester);

    await tester.tap(find.text('EQUIPAR'));
    await settle(tester);

    expect(container.read(cosmeticInventoryProvider).equippedBackground, background.id);
    expect(find.text('EQUIPADO'), findsOneWidget);
  });
}
