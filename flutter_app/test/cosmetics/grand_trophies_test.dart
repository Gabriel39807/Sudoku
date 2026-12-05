import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/special_rewards.dart';
import 'package:flutter_app/features/economy/application/look_ownership_provider.dart';
import 'package:flutter_app/features/economy/application/quest_granter.dart';
import 'package:flutter_app/features/rewards/application/reward_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('huge feats pay a mythic avatar frame and board frame of their own', () {
    expect(SpecialRewards.trophies.map((t) => t.id), containsAll(['easy1000', 'level150']));
    for (final trophy in SpecialRewards.trophies) {
      expect(AvatarFrameCatalog.byId('sp_f_${trophy.id}'), isNotNull, reason: trophy.id);
      expect(GemFrameStyle.of('sp_b_${trophy.id}'), isNotNull, reason: trophy.id);
    }
    const progress = SpecialProgress(level: 150, winsByDifficulty: {'easy': 999});
    expect(progress.earned('level150'), isTrue);
    expect(progress.earned('easy1000'), isFalse);
  });

  test('a trophy is announced once, when it is reached', () async {
    SharedPreferences.setMockInitialValues({'progression_level': 50, 'progression_xp': 0, 'progression_total_xp': 0});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(questGranterProvider).sync();
    int announced() =>
        container.read(rewardQueueProvider).where((r) => r.reward.id == 'trophy_level50').length;
    expect(announced(), 1);
    expect(container.read(keptLooksProvider), contains('trophy_level50'));
    await container.read(questGranterProvider).sync();
    expect(announced(), 1);
  });

  test('long worlds keep a chest close ahead', () {
    for (final stage in CampaignStage.values.where((s) => s.levelCount >= 50)) {
      final levels = chestsForStage(stage).map((c) => c.level).toList()..sort();
      final extras = chestsForStage(stage).where((c) => c.id.contains('_extra_')).map((c) => c.level);
      final others = chestsForStage(stage).where((c) => !c.id.contains('_extra_')).map((c) => c.level);
      expect(extras.toSet().intersection(others.toSet()), isEmpty, reason: stage.name);
      var from = stage.levelStart - 1;
      for (final level in levels) {
        expect(level - from, lessThanOrEqualTo(10), reason: '${stage.name} $from..$level');
        from = level;
      }
    }
  });
}
