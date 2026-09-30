import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampaignStage.comingSoon', () {
    test('worlds 1 to 4 are playable', () {
      for (final stage in CampaignStage.values.where((s) => s.datasetStage <= 4)) {
        expect(stage.comingSoon, isFalse, reason: stage.name);
      }
    });

    test('worlds 5 to 10 are coming soon but keep their definition', () {
      final upcoming = CampaignStage.values.where((s) => s.datasetStage >= 5).toList();
      expect(upcoming, hasLength(6));
      for (final stage in upcoming) {
        expect(stage.comingSoon, isTrue, reason: stage.name);
      }
      expect(CampaignStage.totalLevels, 875);
    });

    test('lastPlayableLevel is the last level of world 4', () {
      expect(CampaignStage.lastPlayableLevel, 325);
    });
  });

  group('CampaignProgress with coming soon worlds', () {
    test('level 325 is unlocked and 326 is not, even when currentLevel is 326', () {
      const progress = CampaignProgress(currentLevel: 326);
      expect(progress.isUnlocked(325), isTrue);
      expect(progress.isUnlocked(326), isFalse);
      expect(progress.isUnlocked(875), isFalse);
    });

    test('reachedAvailableContent is true only after finishing world 4', () {
      expect(const CampaignProgress(currentLevel: 325).reachedAvailableContent, isFalse);
      expect(const CampaignProgress(currentLevel: 326).reachedAvailableContent, isTrue);
    });
  });
}
