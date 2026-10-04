import 'dart:convert';

import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_test/flutter_test.dart';

DailyMission mission(String id, MissionDifficulty d, {String dateKey = '2026-10-04'}) => DailyMission(
      id: id,
      title: id,
      description: id,
      target: 1,
      difficulty: d,
      dateKey: dateKey,
    );

void main() {
  group('rewards are fixed per mission', () {
    test('the same mission always has the same rewards', () {
      final a = mission('no_hints', MissionDifficulty.medium);
      final b = mission('no_hints', MissionDifficulty.medium);
      expect((a.xpReward, a.gemsReward, a.tokensReward), (b.xpReward, b.gemsReward, b.tokensReward));
    });

    test('copyWith keeps the rewards (they used to be re-rolled)', () {
      final a = mission('zero_errors', MissionDifficulty.hard);
      final b = a.copyWith(progress: 1, completed: true);
      expect((b.xpReward, b.gemsReward, b.tokensReward), (a.xpReward, a.gemsReward, a.tokensReward));
    });

    test('rewards survive a save and a load', () {
      final a = mission('solve_50', MissionDifficulty.medium).copyWith(progress: 7);
      final restored = DailyMission.fromJson(jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>);
      expect((restored.xpReward, restored.gemsReward, restored.tokensReward), (a.xpReward, a.gemsReward, a.tokensReward));
      expect(restored.progress, 7);
    });

    test('a saved JSON keeps the rewards even if the ranges change later', () {
      final restored = DailyMission.fromJson({
        'id': 'no_hints',
        'progress': 0,
        'completed': false,
        'dateKey': '2026-10-04',
        'xpReward': 41,
        'gemsReward': 6,
        'tokensReward': 8,
        'rewardClaimed': false,
      });
      expect((restored.xpReward, restored.gemsReward, restored.tokensReward), (41, 6, 8));
    });

    test('rewards stay inside the configured ranges', () {
      const ranges = {
        MissionDifficulty.easy: (EconomyConfig.missionXpEasy, EconomyConfig.missionGemsEasy),
        MissionDifficulty.medium: (EconomyConfig.missionXpMedium, EconomyConfig.missionGemsMedium),
        MissionDifficulty.hard: (EconomyConfig.missionXpHard, EconomyConfig.missionGemsHard),
        MissionDifficulty.elite: (EconomyConfig.missionXpElite, EconomyConfig.missionGemsElite),
      };
      for (final e in ranges.entries) {
        for (var day = 1; day <= 28; day++) {
          final m = mission('m$day', e.key, dateKey: '2026-10-${day.toString().padLeft(2, '0')}');
          expect(m.xpReward, inInclusiveRange(e.value.$1.min, e.value.$1.max), reason: '${e.key}');
          expect(m.gemsReward, inInclusiveRange(e.value.$2.min, e.value.$2.max), reason: '${e.key}');
        }
      }
    });

    test('different days can have different rewards', () {
      final rewards = {
        for (var day = 1; day <= 28; day++)
          mission('no_hints', MissionDifficulty.medium, dateKey: '2026-10-${day.toString().padLeft(2, '0')}')
              .gemsReward,
      };
      expect(rewards.length, greaterThan(1));
    });
  });

  group('tokens (spec 5.7)', () {
    test('5 easy, 8 medium, 12 hard, 20 elite', () {
      expect(mission('a', MissionDifficulty.easy).tokensReward, 5);
      expect(mission('b', MissionDifficulty.medium).tokensReward, 8);
      expect(mission('c', MissionDifficulty.hard).tokensReward, 12);
      expect(mission('d', MissionDifficulty.elite).tokensReward, 20);
    });
  });

  group('compatibility with saved missions', () {
    test('a mission saved before rewards were stored still loads, with stable rewards', () {
      final legacy = {
        'id': 'complete_expert',
        'progress': 1,
        'completed': true,
        'dateKey': '2026-10-04',
      };
      final a = DailyMission.fromJson(legacy);
      final b = DailyMission.fromJson(legacy);
      expect(a.difficulty, MissionDifficulty.elite);
      expect(a.tokensReward, 20);
      expect(a.xpReward, inInclusiveRange(EconomyConfig.missionXpElite.min, EconomyConfig.missionXpElite.max));
      expect((a.xpReward, a.gemsReward), (b.xpReward, b.gemsReward));
      expect(a.rewardClaimed, isFalse);
      expect(a.completed, isTrue);
    });

    test('toJson keeps the legacy keys and adds the rewards', () {
      final json = mission('no_hints', MissionDifficulty.medium).toJson();
      expect(json.keys, containsAll(['id', 'progress', 'completed', 'dateKey']));
      expect(json.keys, containsAll(['xpReward', 'gemsReward', 'tokensReward', 'rewardClaimed']));
    });
  });

  test('generateDailyMissions gives three different missions for today', () {
    final missions = generateDailyMissions();
    expect(missions.length, 3);
    expect(missions.map((m) => m.id).toSet().length, 3);
    for (final m in missions) {
      expect(m.dateKey, DailyMission.todayKey());
      expect(m.tokensReward, greaterThan(0));
    }
  });
}
