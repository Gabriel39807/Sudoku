import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward.dart';
import 'package:flutter_app/features/campaign/presentation/campaign_level_complete_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> show(
  WidgetTester tester,
  CampaignLevelCompleteCard card, {
  double width = 400,
  double height = 900,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: Scaffold(body: card))));
  await tester.pump(const Duration(seconds: 3));
}

CampaignLevelCompleteCard card(CampaignResult? result, {int mistakes = 0, int time = 20}) =>
    CampaignLevelCompleteCard(
      level: 1,
      elapsedSeconds: time,
      mistakes: mistakes,
      result: result,
    );

void main() {
  testWidgets('shows what this play paid on a first clear', (tester) async {
    await show(
      tester,
      card(const CampaignResult(
        levelsGained: 0,
        unlockedBgIds: [],
        stars: 3,
        isBoss: false,
        paid: CampaignReward(xp: 12, tokens: 7, gems: 4),
        isFirstClear: true,
        bestStars: 3,
      )),
    );
    expect(find.text('+12'), findsWidgets);
    expect(find.text('+7'), findsOneWidget);
    expect(find.text('+4'), findsOneWidget);
    expect(find.textContaining('Mejor'), findsNothing);
    expect(find.textContaining('Sin recompensa nueva'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a replay that did not improve shows no reward and the best result', (tester) async {
    await show(
      tester,
      card(
        const CampaignResult(
          levelsGained: 0,
          unlockedBgIds: [],
          stars: 1,
          isBoss: false,
          paid: CampaignReward.none,
          isFirstClear: false,
          previousBestStars: 3,
          bestStars: 3,
        ),
        mistakes: 2,
        time: 900,
      ),
    );
    // This play was 1 star, not the saved 3.
    expect(find.textContaining('Mejor: ★★★'), findsOneWidget);
    expect(find.textContaining('Sin recompensa nueva'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an improvement shows only what it paid', (tester) async {
    await show(
      tester,
      card(const CampaignResult(
        levelsGained: 0,
        unlockedBgIds: [],
        stars: 3,
        isBoss: false,
        paid: CampaignReward(xp: 3),
        isFirstClear: false,
        previousBestStars: 1,
        bestStars: 3,
      )),
    );
    expect(find.text('+3'), findsWidgets);
    expect(find.textContaining('Sin recompensa nueva'), findsNothing);
    expect(find.textContaining('Mejor'), findsNothing);
  });

  testWidgets('a defeat shows no rewards', (tester) async {
    await show(
      tester,
      CampaignLevelCompleteCard(
        level: 1,
        elapsedSeconds: 0,
        mistakes: 0,
        victory: false,
        defeatMode: true,
        forcedStars: 0,
      ),
    );
    expect(find.widgetWithText(CandyButton, 'REINTENTAR'), findsOneWidget);
    expect(find.widgetWithText(CandyButton, 'MAPA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
