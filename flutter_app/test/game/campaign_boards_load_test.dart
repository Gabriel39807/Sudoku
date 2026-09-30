import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/game/data/board_repository_v2.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every campaign level that is playable (worlds with boards) must load
/// through the same path the game uses.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every playable campaign level loads a coherent board', () async {
    final failures = <String>[];

    for (var level = 1; level <= CampaignStage.lastPlayableLevel; level++) {
      final stage = BoardRepositoryV2.campaignStageForLevel(level);
      final index = BoardRepositoryV2.levelIndexInStage(level);
      try {
        final board = await BoardRepositoryV2.loadCampaignBoard(stage, index);
        final sameSize = board.puzzleFlat.length == board.solutionFlat.length;
        final solved = !board.solutionFlat.contains(0);
        if (board.puzzleFlat.isEmpty || !sameSize || !solved) {
          failures.add('level $level (stage $stage #$index): incoherent board');
        }
      } catch (e) {
        failures.add('level $level (stage $stage #$index): $e');
      }
    }

    expect(failures, isEmpty, reason: failures.take(10).join('\n'));
  });

  test('repository stage mapping agrees with CampaignStage for every level', () {
    for (var level = 1; level <= CampaignStage.totalLevels; level++) {
      expect(
        BoardRepositoryV2.campaignStageForLevel(level),
        CampaignStage.fromLevel(level).datasetStage,
        reason: 'level $level',
      );
    }
  });

  test('levels of coming soon worlds are not playable', () {
    expect(CampaignStage.fromLevel(CampaignStage.lastPlayableLevel + 1).comingSoon, isTrue);
  });
}
