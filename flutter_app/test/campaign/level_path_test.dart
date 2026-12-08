import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/level_path.dart';
import 'package:flutter_app/features/campaign/presentation/world_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('levels are badges joined by a trail, and the current one is announced', (tester) async {
    SharedPreferences.setMockInitialValues({
      'campaign_progress': jsonEncode(const CampaignProgress(currentLevel: 53, results: {
        51: CampaignLevelResult(completed: true, stars: 3),
        52: CampaignLevelResult(completed: true, stars: 1),
      }).toJson()),
    });
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: WorldScreen(stage: CampaignStage.intermediate)),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    LevelBadge badge(int level) => tester.widget<LevelBadge>(
        find.descendant(of: find.byKey(Key('level-$level')), matching: find.byType(LevelBadge)));
    expect(badge(51).state, BadgeState.done);
    expect(badge(51).stars, 3);
    expect(badge(53).state, BadgeState.current);
    expect(badge(54).state, BadgeState.locked);
    expect(badge(53).stageNum, 2);
    expect(find.text('¡JUEGA!'), findsOneWidget);
    expect(find.byType(TrailSegment), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
