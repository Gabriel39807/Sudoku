import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/campaign/domain/campaign_reward.dart';
import 'package:flutter_test/flutter_test.dart';

CampaignProgress _complete(CampaignProgress p, int level, {int time = 30, int mistakes = 0}) =>
    p.completeLevel(level, time, mistakes,
        stars: 3, paid: const CampaignReward(xp: 10, tokens: 1, gems: 1));

void main() {
  group('CampaignProgress.completeLevel frontier', () {
    test('completing the current level unlocks the next one', () {
      final p = _complete(const CampaignProgress(currentLevel: 4), 4);
      expect(p.currentLevel, 5);
      expect(p.isUnlocked(5), isTrue);
    });

    test('replaying an old level does not advance the progress', () {
      final p = _complete(const CampaignProgress(currentLevel: 12), 3);
      expect(p.currentLevel, 12);
      expect(p.isUnlocked(13), isFalse);
      expect(p.isCompleted(3), isTrue);
    });

    test('replaying the level just below the frontier does not advance either', () {
      final p = _complete(const CampaignProgress(currentLevel: 12), 11);
      expect(p.currentLevel, 12);
    });

    test('a level above the frontier cannot move it', () {
      final p = _complete(const CampaignProgress(currentLevel: 5), 9);
      expect(p.currentLevel, 5);
    });

    test('finishing the last playable level moves past the available content', () {
      final p = _complete(const CampaignProgress(currentLevel: 325), 325);
      expect(p.currentLevel, 326);
      expect(p.reachedAvailableContent, isTrue);
    });

    test('completing a level always clears the active run', () {
      final p = _complete(const CampaignProgress(currentLevel: 12, activeRunLevel: 3), 3);
      expect(p.activeRunLevel, 0);
    });
  });
}
