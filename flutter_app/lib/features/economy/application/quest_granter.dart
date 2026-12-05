import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../campaign/data/campaign_storage.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/special_rewards.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../../learning/data/lesson_storage.dart';
import '../../progression/application/progression_provider.dart';
import '../../rewards/application/reward_queue_provider.dart';
import '../../stats/data/stats_storage.dart';
import '../domain/look_unlocks.dart';
import '../domain/quests.dart';
import 'look_ownership_provider.dart';

/// Hands over the pieces earned by quests, and the avatars, avatar frames and
/// backgrounds earned by level. Safe to call as often as wanted.
class QuestGranter {
  QuestGranter(this._ref);

  final Ref _ref;
  Future<void> _queue = Future.value();

  static const nightWinKey = 'secret_night_win';
  static const titleTapsKey = 'secret_title_taps';

  /// A secret: winning in the middle of the night.
  static Future<void> noteWin(DateTime at) async {
    if (at.hour >= 5) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(nightWinKey, true);
  }

  Future<void> sync() => _queue = _queue.then((_) => _sync()).catchError((_) {});

  Future<QuestProgress> progress() async {
    final prefs = await SharedPreferences.getInstance();
    final stats = await StatsStorage.loadStats();
    final campaign = await CampaignStorage.load();
    final results = campaign.results.values;
    final wins = stats.winsByDifficulty;
    return QuestProgress({
      QuestType.easyWins: wins['easy'] ?? 0,
      QuestType.intermediateWins: wins['intermediate'] ?? 0,
      QuestType.hardWins: wins['hard'] ?? 0,
      QuestType.expertWins: wins['expert'] ?? 0,
      QuestType.evilWins: wins['evil'] ?? 0,
      QuestType.mythicWins: wins['mythic'] ?? 0,
      QuestType.bosses: results.where((r) => r.isBoss && r.stars > 0).length,
      QuestType.threeStars: results.where((r) => r.stars >= 3).length,
      QuestType.lessons: await LessonStorage.loadCompletedCount(),
      QuestType.nightWin: (prefs.getBool(nightWinKey) ?? false) ? 1 : 0,
      QuestType.titleTaps: prefs.getInt(titleTapsKey) ?? 0,
    });
  }

  Future<void> _sync() async {
    final done = await progress();
    // At app start the saved level may still be loading.
    await _ref.read(playerLevelProvider.notifier).ready;
    final level = _ref.read(playerLevelProvider).level;
    final avatars = _ref.read(avatarInventoryProvider.notifier);
    final backgrounds = _ref.read(cosmeticInventoryProvider.notifier);
    final kept = _ref.read(keptLooksProvider.notifier);
    await avatars.ready;
    await backgrounds.ready;
    await kept.ready;
    await _trophies(level);

    for (final kind in LookKind.values) {
      for (final id in LookUnlocks.ids(kind)) {
        final rule = LookUnlocks.of(kind, id);
        final byQuest = rule.quest != null && done.done(rule.quest!);
        // Backgrounds are also given on level up; this covers the ones added
        // after the player had already passed their level.
        final byLevel = (kind == LookKind.avatar || kind == LookKind.avatarFrame || kind == LookKind.background) &&
            rule.level != null &&
            level >= rule.level!;
        if (!byQuest && !byLevel) continue;
        final inventory = _ref.read(avatarInventoryProvider);
        final owned = switch (kind) {
          LookKind.avatar => inventory.ownsAvatar(id),
          LookKind.avatarFrame => inventory.ownsFrame(id),
          LookKind.background => _ref.read(cosmeticInventoryProvider).isUnlocked(id),
          _ => _ref.read(keptLooksProvider).contains(LookUnlocks.key(kind, id)),
        };
        if (owned) continue;
        switch (kind) {
          case LookKind.avatar:
            await avatars.unlockAvatar(id);
          case LookKind.avatarFrame:
            await avatars.unlockFrame(id);
          case LookKind.background:
            await backgrounds.unlockBackground(id);
          default:
            await kept.keep(LookUnlocks.key(kind, id));
        }
        _announce(kind, id, secret: rule.quest?.hidden ?? false);
      }
    }
  }

  /// Tells the player the moment a grand trophy is theirs.
  Future<void> _trophies(int level) async {
    final stats = await StatsStorage.loadStats();
    final progress =
        SpecialProgress(level: level, wins: stats.gamesWon, winsByDifficulty: stats.winsByDifficulty);
    final kept = _ref.read(keptLooksProvider.notifier);
    for (final trophy in SpecialRewards.trophies) {
      final key = 'trophy_${trophy.id}';
      if (!progress.earned(trophy.id) || _ref.read(keptLooksProvider).contains(key)) continue;
      await kept.keep(key);
      _ref.read(rewardQueueProvider.notifier).enqueue(UnlockReward(
            id: key,
            type: RewardType.boardFrame,
            rarity: trophy.rarity,
            title: trophy.title,
            description: '${trophy.requirement}: marco de avatar y de tablero exclusivos',
            cosmeticId: 'sp_b_${trophy.id}',
          ));
    }
  }

  void _announce(LookKind kind, String id, {required bool secret}) {
    _ref.read(rewardQueueProvider.notifier).enqueue(UnlockReward(
          id: 'quest_${kind.name}_$id',
          type: switch (kind) {
            LookKind.avatar => RewardType.avatar,
            LookKind.avatarFrame => RewardType.frame,
            LookKind.background => RewardType.background,
            LookKind.boardFrame => RewardType.boardFrame,
            _ => RewardType.achievement,
          },
          rarity: LookUnlocks.rarityOf(kind, id),
          title: LookUnlocks.nameOf(kind, id),
          description: secret ? '¡Descubriste un secreto!' : LookUnlocks.kindLabel(kind),
          cosmeticId: id,
        ));
  }
}

final questGranterProvider = Provider<QuestGranter>(QuestGranter.new);

/// Run once per launch.
final questStartupProvider = FutureProvider<void>((ref) => ref.read(questGranterProvider).sync());
