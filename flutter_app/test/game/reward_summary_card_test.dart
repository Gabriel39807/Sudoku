import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/economy/domain/game_reward_calculator.dart';
import 'package:flutter_app/features/game/presentation/widgets/reward_summary_card.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_app/features/progression/domain/level_rewards.dart';
import 'package:flutter_app/features/progression/domain/level_up_grant.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

GameReward reward({int errors = 0}) => GameRewardCalculator.compute(
      GameRewardInput(
        difficulty: 'hard',
        errors: errors,
        hints: 0,
        autoCompleted: false,
        elapsedSeconds: 100000,
        maxCombo: 0,
      ),
      Random(1),
    );

Future<void> show(
  WidgetTester tester,
  RewardSummaryCard card, {
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(8), child: card))),
  ));
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  testWidgets('shows the XP, gems and tokens the game paid', (tester) async {
    final r = reward();
    await show(tester, RewardSummaryCard(reward: r, accentColor: Colors.amber));
    expect(find.text('+${r.xp}'), findsOneWidget);
    expect(find.text('+${r.gems}'), findsOneWidget);
    expect(find.text('+${r.tokens}'), findsOneWidget);
    expect(find.text('XP'), findsOneWidget);
    expect(find.text('GEMAS'), findsOneWidget);
    expect(find.text('FICHAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a perfect game says where the bonus comes from', (tester) async {
    await show(tester, RewardSummaryCard(reward: reward(), accentColor: Colors.amber));
    expect(find.textContaining('Partida perfecta'), findsOneWidget);
  });

  testWidgets('a game with errors shows no perfect bonus note', (tester) async {
    await show(tester, RewardSummaryCard(reward: reward(errors: 1), accentColor: Colors.amber));
    expect(find.textContaining('Partida perfecta'), findsNothing);
  });

  testWidgets('lists the level gained with its real rewards and the missions completed', (tester) async {
    final mission = DailyMission(
      id: 'no_hints',
      title: 'Sin Ayuda',
      description: 'Completa una partida sin usar pistas',
      target: 1,
      difficulty: MissionDifficulty.medium,
      xpReward: 40,
      gemsReward: 5,
      tokensReward: 8,
    );
    await show(
      tester,
      RewardSummaryCard(
        reward: reward(),
        accentColor: Colors.amber,
        levelUps: const [
          LevelUpGrant(
            level: 5,
            gems: 10,
            tokens: 10,
            cosmetics: [
              GrantedCosmetic(
                kind: MilestoneCosmeticKind.avatar,
                id: 'geo_square',
                name: 'Cuadrado',
                rarity: Rarity.common,
              ),
            ],
          ),
        ],
        missions: [mission],
      ),
    );
    expect(find.text('¡NIVEL 5!'), findsOneWidget);
    expect(find.text('+10 gemas'), findsOneWidget);
    expect(find.text('+10 fichas'), findsOneWidget);
    expect(find.textContaining('Cuadrado'), findsOneWidget);
    expect(find.text('Misión: Sin Ayuda'), findsOneWidget);
    expect(find.text('+40 XP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('names the perfect-win streak and the gem multiplier it gave', (tester) async {
    await show(
      tester,
      RewardSummaryCard(
        reward: reward(),
        accentColor: Colors.amber,
        perfectStreak: const PerfectStreakResult(
          streakBefore: 10,
          streakAfter: 11,
          gemMultiplierApplied: 1.10,
        ),
      ),
    );
    expect(find.textContaining('Racha perfecta: 11'), findsOneWidget);
    expect(find.textContaining('x1.10'), findsOneWidget);
  });

  testWidgets('says when the perfect-win streak was broken', (tester) async {
    await show(
      tester,
      RewardSummaryCard(
        reward: reward(errors: 1),
        accentColor: Colors.amber,
        perfectStreak: const PerfectStreakResult(
          streakBefore: 4,
          streakAfter: 0,
          gemMultiplierApplied: 1.05,
        ),
      ),
    );
    expect(find.textContaining('Racha perfecta rota'), findsOneWidget);
  });

  testWidgets('shows nothing about the streak when there is none', (tester) async {
    await show(
      tester,
      RewardSummaryCard(
        reward: reward(errors: 1),
        accentColor: Colors.amber,
        perfectStreak: const PerfectStreakResult(
          streakBefore: 0,
          streakAfter: 0,
          gemMultiplierApplied: 1.0,
        ),
      ),
    );
    expect(find.textContaining('Racha perfecta'), findsNothing);
  });

  testWidgets('fits a 320 px wide screen without overflow', (tester) async {
    await show(
      tester,
      RewardSummaryCard(reward: reward(), accentColor: Colors.amber),
      width: 320,
    );
    expect(tester.takeException(), isNull);
  });
}
