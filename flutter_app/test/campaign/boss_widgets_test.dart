import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/campaign/domain/boss_rules.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/boss_intro.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/campaign_header.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/campaign_level_tile.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/campaign_stats_bar.dart';
import 'package:flutter_app/features/game/domain/session_stats.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester tester, Widget child, {double width = 400, double height = 900}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  group('CampaignStatsBar', () {
    testWidgets('shows the mistakes against the limit of the level', (tester) async {
      await show(tester, const CampaignStatsBar(stats: SessionStats(errors: 1), maxMistakes: 3));
      expect(find.text('✕ 1/3'), findsOneWidget);
    });

    testWidgets('shows only the mistakes when the level has no limit', (tester) async {
      await show(tester, const CampaignStatsBar(stats: SessionStats(errors: 2), maxMistakes: null));
      expect(find.text('✕ 2'), findsOneWidget);
    });

    testWidgets('a perfect boss shows 0/1', (tester) async {
      await show(tester, const CampaignStatsBar(stats: SessionStats(), maxMistakes: 1));
      expect(find.text('✕ 0/1'), findsOneWidget);
    });
  });

  group('CampaignHeader', () {
    CampaignHeader header({int? countdown, bool showTimer = true, String? boss}) => CampaignHeader(
          level: 275,
          variant: SudokuVariant.normal9,
          showTimer: showTimer,
          elapsed: 61,
          countdown: countdown,
          bossLabel: boss,
          onExit: () {},
        );

    testWidgets('counts up when the level has no countdown', (tester) async {
      await show(tester, header());
      expect(find.text('01:01'), findsOneWidget);
    });

    testWidgets('counts down on a time attack boss', (tester) async {
      await show(tester, header(countdown: 245, boss: 'CONTRARRELOJ'));
      expect(find.text('04:05'), findsOneWidget);
      expect(find.text('01:01'), findsNothing);
      expect(find.textContaining('CONTRARRELOJ'), findsOneWidget);
    });

    testWidgets('turns red in the last seconds', (tester) async {
      await show(tester, header(countdown: 20));
      final calm = tester.widget<Text>(find.text('00:20'));
      expect(calm.style!.color, Colors.redAccent);

      await show(tester, header(countdown: 120));
      final far = tester.widget<Text>(find.text('02:00'));
      expect(far.style!.color, isNot(Colors.redAccent));
    });
  });

  group('BossIntro', () {
    Widget intro(int level, {VoidCallback? onStart}) => BossIntro(
          level: level,
          rules: BossRules.forLevel(level)!,
          type: CampaignStage.fromLevel(level).bossTypeForLevel(level)!,
          multiplier: CampaignStage.fromLevel(level).bossMultiplierForLevel(level),
          onStart: onStart ?? () {},
        );

    testWidgets('names the boss, quotes it and explains each rule', (tester) async {
      await show(tester, intro(250));
      final identity = BossIdentity.forBossType(BossType.perfect);
      expect(find.text(identity.title), findsOneWidget);
      expect(find.textContaining(identity.introQuote), findsOneWidget);
      expect(find.text('1 error = derrota'), findsOneWidget);
    });

    testWidgets('shows the reward multiplier', (tester) async {
      await show(tester, intro(275));
      expect(find.textContaining('x2'), findsWidgets);
      expect(find.textContaining('Tiempo límite'), findsOneWidget);
    });

    testWidgets('the mixed boss lists every rule it uses', (tester) async {
      await show(tester, intro(325), height: 1100);
      for (final line in BossRules.forLevel(325)!.summaryLines) {
        expect(find.text(line), findsOneWidget, reason: line);
      }
    });

    testWidgets('COMENZAR starts the level', (tester) async {
      var started = false;
      await show(tester, intro(300, onStart: () => started = true));
      await tester.tap(find.text('COMENZAR'));
      expect(started, isTrue);
    });

    testWidgets('fits a small screen', (tester) async {
      await show(tester, intro(325), width: 320, height: 568);
      expect(tester.takeException(), isNull);
    });
  });

  group('CampaignLevelTile', () {
    CampaignLevelTile tile(int level, {CampaignLevelResult? result}) => CampaignLevelTile(
          level: level,
          stage: CampaignStage.fromLevel(level),
          unlocked: true,
          result: result,
          onTap: () {},
        );

    testWidgets('a boss level carries a boss badge with its type and multiplier', (tester) async {
      await show(tester, tile(275));
      expect(find.text('JEFE · CONTRARRELOJ x2'), findsOneWidget);
    });

    testWidgets('a normal level has no badge', (tester) async {
      await show(tester, tile(274));
      expect(find.textContaining('JEFE'), findsNothing);
    });

    testWidgets('an unplayed level shows the most it can pay', (tester) async {
      await show(tester, tile(30));
      expect(find.textContaining('hasta +'), findsOneWidget);
    });
  });
}
