import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester tester, UnlockReward reward) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: CosmeticUnlockModalContent(reward: reward)),
  ));
  // The overlay has endless animations, so settle by time, not by idleness.
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  testWidgets('the unlock modal names the reward once, centred in its card', (tester) async {
    await show(
      tester,
      const UnlockReward(
        id: 'first_win',
        type: RewardType.achievement,
        rarity: Rarity.common,
        title: 'Primera Victoria',
        cosmeticId: 'first_win',
      ),
    );
    expect(find.text('Primera Victoria'), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.emoji_events)).dx,
      moreOrLessEquals(400, epsilon: 1),
    );
  });

  testWidgets('the level-up overlay lists what the level really paid', (tester) async {
    await show(
      tester,
      const UnlockReward(
        id: 'level_up_5',
        type: RewardType.levelUp,
        rarity: Rarity.rare,
        title: '¡Nivel 5!',
        cosmeticId: 'level_up_5',
        metadata: {
          'level': 5,
          'lines': ['+10 gemas', '+10 fichas', '+5 Pistas'],
        },
      ),
    );
    expect(find.text('+10 gemas'), findsOneWidget);
    expect(find.text('+10 fichas'), findsOneWidget);
    expect(find.text('+5 Pistas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a level-up without lines still renders', (tester) async {
    await show(
      tester,
      const UnlockReward(
        id: 'level_up_2',
        type: RewardType.levelUp,
        rarity: Rarity.common,
        title: '¡Nivel 2!',
        cosmeticId: 'level_up_2',
        metadata: {'level': 2},
      ),
    );
    expect(find.text('¡Nivel 2!'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
