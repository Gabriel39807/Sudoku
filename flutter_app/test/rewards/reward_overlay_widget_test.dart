import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_app/features/rewards/presentation/reward_overlay_widget.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _reward = UnlockReward(
  id: 'test_reward',
  type: RewardType.background,
  rarity: Rarity.rare,
  title: 'Fondo de prueba',
  cosmeticId: 'test_bg',
);

void main() {
  testWidgets('shows a queued reward when mounted above the Navigator', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final navigatorKey = GlobalKey<NavigatorState>();

    // Same shape as SudokuApp: the overlay is a sibling of the Navigator.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigatorKey,
          builder: (context, child) => Stack(
            children: [?child, RewardOverlayWidget(navigatorKey: navigatorKey)],
          ),
          home: const Scaffold(),
        ),
      ),
    );

    container.read(rewardQueueProvider.notifier).enqueue(_reward);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Lets the entrance animation of the dialog finish.
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.byType(RewardSummaryDialog), findsOneWidget);
  });
}
