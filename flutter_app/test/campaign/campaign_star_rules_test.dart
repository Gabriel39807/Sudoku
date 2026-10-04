import 'package:flutter_app/features/campaign/domain/campaign_star_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampaignStarRules.parSeconds', () {
    test('depends on the board size of the level', () {
      expect(CampaignStarRules.parSeconds(1), 60); // 4x4
      expect(CampaignStarRules.parSeconds(51), 180); // 6x6
      expect(CampaignStarRules.parSeconds(126), 300); // 8x8
      expect(CampaignStarRules.parSeconds(226), 600); // 9x9
    });
  });

  group('CampaignStarRules.compute (normal levels)', () {
    test('3 stars: no mistakes and within the par time', () {
      expect(CampaignStarRules.compute(level: 1, timeSeconds: 60, mistakes: 0), 3);
    });

    test('2 stars: exactly one of no mistakes / within time', () {
      expect(CampaignStarRules.compute(level: 1, timeSeconds: 61, mistakes: 0), 2);
      expect(CampaignStarRules.compute(level: 1, timeSeconds: 30, mistakes: 1), 2);
    });

    test('1 star: mistakes and over the par time', () {
      expect(CampaignStarRules.compute(level: 1, timeSeconds: 61, mistakes: 1), 1);
    });
  });

  group('CampaignStarRules.compute (boss levels)', () {
    test('3 stars without mistakes, whatever the time', () {
      expect(CampaignStarRules.compute(level: 275, timeSeconds: 9999, mistakes: 0), 3);
    });

    test('1 star with any mistake, even when fast', () {
      expect(CampaignStarRules.compute(level: 275, timeSeconds: 10, mistakes: 1), 1);
    });
  });
}
