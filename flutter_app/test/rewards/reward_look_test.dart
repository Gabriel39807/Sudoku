import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const frame = UnlockReward(
      id: 'f', type: RewardType.boardFrame, rarity: Rarity.legendary, title: 'Cometa', cosmeticId: 'board_comet');

  testWidgets('a board frame prize draws the frame, over turning rays', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RewardSummaryDialog(rewards: [frame]))));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(GemFrame), findsOneWidget);
    expect(find.byType(RewardRays), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
