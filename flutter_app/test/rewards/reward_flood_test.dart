import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/features/rewards/presentation/reward_summary_dialog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a pile of unlocks shows the best dozen and counts the rest', (tester) async {
    final rewards = [
      for (var i = 0; i < 90; i++)
        UnlockReward(
            id: '$i',
            type: RewardType.achievement,
            rarity: i == 89 ? Rarity.mythic : Rarity.common,
            title: i == 89 ? 'La joya' : 'Pieza $i',
            cosmeticId: ''),
    ];
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: RewardSummaryDialog(rewards: rewards))));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('¡90 DESBLOQUEOS!'), findsOneWidget);
    expect(find.text('La joya'), findsOneWidget);
    expect(find.text('+78 más en tu armario'), findsOneWidget);
    expect(find.text('Pieza 50'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
