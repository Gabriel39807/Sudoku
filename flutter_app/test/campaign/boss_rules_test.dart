import 'package:flutter_app/features/campaign/domain/boss_rules.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level_rules.dart';
import 'package:flutter_app/features/campaign/domain/campaign_star_rules.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BossRules.forLevel', () {
    test('normal levels have no boss rules', () {
      expect(BossRules.forLevel(1), isNull);
      expect(BossRules.forLevel(249), isNull);
      expect(BossRules.forLevel(276), isNull);
    });

    test('the bosses of world 4 use their type', () {
      expect(BossRules.forLevel(250)!.type, BossType.perfect);
      expect(BossRules.forLevel(275)!.type, BossType.timeAttack);
      expect(BossRules.forLevel(300)!.type, BossType.noHelp);
      expect(BossRules.forLevel(325)!.type, BossType.mixed);
    });
  });

  group('perfect boss', () {
    final rules = BossRules.forLevel(250)!;

    test('one mistake is defeat', () {
      expect(rules.maxMistakes, 1);
    });

    test('has no time limit and keeps the help rules of the level', () {
      expect(rules.timeLimitSeconds, isNull);
      expect(rules.fog, isFalse);
      expect(rules.allowNotes, isTrue);
    });
  });

  group('time attack boss', () {
    final rules = BossRules.forLevel(275)!;

    test('the limit is a fraction of the par time of the level', () {
      final par = CampaignStarRules.parSeconds(275);
      expect(rules.timeLimitSeconds, (par * EconomyConfig.bossTimeAttackParFraction).round());
      expect(rules.timeLimitSeconds, lessThan(par));
    });

    test('has no mistake limit of its own and keeps the notes', () {
      expect(rules.maxMistakes, isNull);
      expect(rules.allowNotes, isTrue);
    });
  });

  group('no help boss', () {
    final rules = BossRules.forLevel(300)!;

    test('forbids hints, notes and advanced notes', () {
      expect(rules.allowHints, isFalse);
      expect(rules.allowNotes, isFalse);
      expect(rules.allowAdvancedNotes, isFalse);
    });

    test('has no time limit', () {
      expect(rules.timeLimitSeconds, isNull);
    });
  });

  group('mixed boss (level 325)', () {
    final rules = BossRules.forLevel(325)!;

    test('combines no help, a generous countdown and a short mistake limit', () {
      expect(rules.allowHints, isFalse);
      expect(rules.allowNotes, isFalse);
      expect(rules.allowAdvancedNotes, isFalse);
      final par = CampaignStarRules.parSeconds(325);
      expect(rules.timeLimitSeconds, (par * EconomyConfig.bossMixedParFraction).round());
      expect(rules.timeLimitSeconds, greaterThan((par * EconomyConfig.bossTimeAttackParFraction).round()));
      expect(rules.maxMistakes, EconomyConfig.bossMixedMaxMistakes);
    });

    test('has no fog in world 4, fog comes with the later worlds', () {
      expect(rules.fog, isFalse);
      expect(BossRules.forType(BossType.mixed, level: 875).fog, isTrue);
    });
  });

  group('fog boss', () {
    test('only hides the board', () {
      final rules = BossRules.forType(BossType.fog, level: 850);
      expect(rules.fog, isTrue);
      expect(rules.timeLimitSeconds, isNull);
      expect(rules.allowNotes, isTrue);
    });
  });

  group('summaryLines', () {
    test('every boss explains its mechanic in Spanish', () {
      for (final type in BossType.values) {
        final lines = BossRules.forType(type, level: 325).summaryLines;
        expect(lines, isNotEmpty, reason: type.name);
      }
    });

    test('the mixed boss lists each of its rules', () {
      final text = BossRules.forLevel(325)!.summaryLines.join('\n').toLowerCase();
      expect(text, contains('pistas'));
      expect(text, contains('notas'));
      expect(text, contains('tiempo'));
      expect(text, contains('error'));
    });
  });

  group('CampaignLevelRules.forLevel (rules of every campaign level)', () {
    test('levels up to 10 allow unlimited mistakes, hints and no pause limit', () {
      final r = CampaignLevelRules.forLevel(10);
      expect(r.maxMistakes, isNull);
      expect(r.allowHints, isTrue);
      expect(r.allowPause, isTrue);
    });

    test('levels 11 to 25 allow 5 mistakes and hints', () {
      final r = CampaignLevelRules.forLevel(11);
      expect(r.maxMistakes, 5);
      expect(r.allowHints, isTrue);
      expect(CampaignLevelRules.forLevel(25).maxMistakes, 5);
      expect(CampaignLevelRules.forLevel(25).allowPause, isTrue);
    });

    test('levels above 25 allow 3 mistakes and no pause', () {
      final r = CampaignLevelRules.forLevel(26);
      expect(r.maxMistakes, 3);
      expect(r.allowPause, isFalse);
    });

    test('a perfect boss tightens the mistake limit to one', () {
      final r = CampaignLevelRules.forLevel(250);
      expect(r.isBoss, isTrue);
      expect(r.maxMistakes, 1);
      expect(r.isMistakeFatal(0), isFalse);
      expect(r.isMistakeFatal(1), isTrue);
    });

    test('a no help boss removes notes on top of the level rules', () {
      final r = CampaignLevelRules.forLevel(300);
      expect(r.allowNotes, isFalse);
      expect(r.allowAdvancedNotes, isFalse);
      expect(r.allowHints, isFalse);
      expect(r.maxMistakes, 3);
    });

    test('only the bosses that forbid hints lock them', () {
      expect(CampaignLevelRules.forLevel(30).allowHints, isTrue);
      expect(CampaignLevelRules.forLevel(250).allowHints, isTrue);
      expect(CampaignLevelRules.forLevel(300).allowHints, isFalse);
      expect(CampaignLevelRules.forLevel(325).allowHints, isFalse);
    });

    test('a time attack boss exposes its countdown', () {
      expect(CampaignLevelRules.forLevel(275).timeLimitSeconds, isNotNull);
      expect(CampaignLevelRules.forLevel(274).timeLimitSeconds, isNull);
    });

    test('a normal level never limits notes and has no fog', () {
      final r = CampaignLevelRules.forLevel(30);
      expect(r.allowNotes, isTrue);
      expect(r.allowAdvancedNotes, isTrue);
      expect(r.fog, isFalse);
      expect(r.isBoss, isFalse);
    });

    test('with no limit no mistake is fatal', () {
      expect(CampaignLevelRules.forLevel(3).isMistakeFatal(500), isFalse);
    });
  });
}
