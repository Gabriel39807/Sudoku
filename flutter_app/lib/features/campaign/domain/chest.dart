import 'dart:math' as math;

import '../../../shared/rarity.dart';
import '../../economy/domain/economy_config.dart';
import '../../progression/domain/level_up_grant.dart';
import 'campaign_level.dart';
import 'campaign_progress.dart';

enum ChestType { mini, world, boss, completion }

/// What a chest holds, rolled from its seed (the same chest always rolls the
/// same). [cosmeticRarity] is the rarity of the cosmetic it holds, or null when
/// it holds none; which exact cosmetic it is gets decided when it is opened.
class ChestReward {
  final int tokens;
  final int gems;
  final int hints;
  final int advancedNotes;
  final int spins;

  /// True for chests that can hold a cosmetic (every kind but mini).
  final bool rollsCosmetic;
  final Rarity? cosmeticRarity;
  final bool isJackpot;

  const ChestReward({
    this.tokens = 0,
    this.gems = 0,
    this.hints = 0,
    this.advancedNotes = 0,
    this.spins = 0,
    this.rollsCosmetic = false,
    this.cosmeticRarity,
    this.isJackpot = false,
  });
}

class WorldChest {
  final String id;
  final int level;
  final ChestType type;
  final bool claimed;

  const WorldChest({
    required this.id,
    required this.level,
    required this.type,
    this.claimed = false,
  });

  WorldChest claim() => copyWith(claimed: true);
  WorldChest copyWith({bool? claimed}) => WorldChest(
    id: id, level: level, type: type, claimed: claimed ?? this.claimed,
  );

  /// Rolls what the chest holds. Deterministic per chest: [stage] is the
  /// dataset stage of its world.
  ChestReward generateReward(int stage) {
    final seed = level * 7 + stage * 13;
    final rng = _SimpleRng(seed);
    // Base amounts: the same seeded sequence the chests always used.
    final base = switch (type) {
      ChestType.mini => ChestReward(
        tokens: 1 + rng.nextInt(3),
        gems: 1 + rng.nextInt(2),
        hints: rng.nextInt(2),
      ),
      ChestType.world => ChestReward(
        tokens: 5 + rng.nextInt(6),
        gems: 3 + rng.nextInt(4),
        hints: 1 + rng.nextInt(2),
        advancedNotes: rng.nextInt(2),
        spins: rng.nextInt(2),
      ),
      ChestType.boss => ChestReward(
        tokens: 1 + rng.nextInt(2),
        gems: 10 + rng.nextInt(51),
        hints: 2 + rng.nextInt(2),
        advancedNotes: 1 + rng.nextInt(2),
        spins: 1 + rng.nextInt(2),
      ),
      ChestType.completion => ChestReward(
        tokens: 25 + rng.nextInt(26),
        gems: 25 + rng.nextInt(26),
        hints: 5,
        advancedNotes: 3,
        spins: 3,
        isJackpot: true,
      ),
    };
    final odds = EconomyConfig.chestCosmeticOdds[type.name];
    if (odds == null) return base;
    return ChestReward(
      tokens: base.tokens,
      gems: base.gems,
      hints: base.hints,
      advancedNotes: base.advancedNotes,
      spins: base.spins,
      isJackpot: base.isJackpot,
      rollsCosmetic: true,
      cosmeticRarity: _rollCosmeticRarity(odds, math.Random(seed)),
    );
  }

  /// The cosmetic chance and, when it hits, the rarity (spec 5.4).
  static Rarity? _rollCosmeticRarity(ChestCosmeticOdds odds, math.Random rng) {
    if (rng.nextInt(100) >= odds.chancePercent) return null;
    final total = odds.rarityWeights.values.fold(0, (a, b) => a + b);
    var roll = rng.nextInt(total);
    for (final entry in odds.rarityWeights.entries) {
      if (roll < entry.value) return Rarity.fromName(entry.key);
      roll -= entry.value;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {'id': id, 'level': level, 'type': type.name, 'claimed': claimed};

  factory WorldChest.fromJson(Map<String, dynamic> json) => WorldChest(
    id: json['id'] as String? ?? '',
    level: (json['level'] as num?)?.toInt() ?? 0,
    type: ChestType.values.firstWhere((e) => e.name == json['type'], orElse: () => ChestType.mini),
    claimed: json['claimed'] as bool? ?? false,
  );
}

class _SimpleRng {
  int _state;
  _SimpleRng(this._state);
  int nextInt(int max) {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state % max;
  }
}

/// The chests of a world: a mini chest and a world chest inside it, one chest
/// at each of the first two bosses and the completion chest at its last level.
List<WorldChest> chestsForStage(CampaignStage stage) {
  final s = stage.datasetStage;
  final start = stage.levelStart;
  final chests = <WorldChest>[];
  if (stage.levelCount >= 25) {
    chests.add(WorldChest(id: 's${s}_mini', level: start + 9, type: ChestType.mini));
    chests.add(WorldChest(id: 's${s}_world', level: start + 19, type: ChestType.world));
  }
  if (stage.bossConfig != null) {
    chests.add(WorldChest(id: 's${s}_boss_mini', level: stage.bossConfig!.miniBossLevel, type: ChestType.boss));
    chests.add(WorldChest(id: 's${s}_boss_main', level: stage.bossConfig!.bossLevel, type: ChestType.boss));
  }
  chests.add(WorldChest(id: 's${s}_complete', level: stage.levelEnd, type: ChestType.completion));
  // One every ten levels, so the next prize is never far; each fiftieth is big.
  final taken = {for (final chest in chests) chest.level};
  if (stage.levelCount >= 50) {
    for (var offset = 10; offset <= stage.levelCount; offset += 10) {
      final level = start + offset - 1;
      if (taken.contains(level)) continue;
      final type = offset % 50 == 0 ? ChestType.world : ChestType.mini;
      // The completion chest stays last: screens rely on it.
      chests.insert(chests.length - 1, WorldChest(id: 's${s}_extra_$offset', level: level, type: type));
    }
  }
  return chests;
}

/// The chests placed at [level] (usually none or one).
List<WorldChest> chestsAtLevel(int level) =>
    chestsForStage(CampaignStage.fromLevel(level)).where((c) => c.level == level).toList();

/// A chest can be opened once the level it sits on was completed.
bool chestReady(WorldChest chest, CampaignProgress progress) => progress.isCompleted(chest.level);

/// The first chest of [stage] whose level is still to be completed, or null.
WorldChest? nextChest(CampaignStage stage, CampaignProgress progress) {
  final ahead = chestsForStage(stage).where((c) => !chestReady(c, progress)).toList()
    ..sort((a, b) => a.level.compareTo(b.level));
  return ahead.isEmpty ? null : ahead.first;
}

/// Levels of [stage] still to be completed to reach [chest].
int levelsToChest(CampaignStage stage, WorldChest chest, CampaignProgress progress) {
  var left = 0;
  for (var l = stage.levelStart; l <= chest.level; l++) {
    if (!progress.isCompleted(l)) left++;
  }
  return left;
}

/// The world whose last level is [level], or null.
CampaignStage? worldFinishedBy(int level) {
  final stage = CampaignStage.fromLevel(level);
  return stage.levelEnd == level ? stage : null;
}

/// The chest with [id], or null.
WorldChest? chestById(String id) {
  for (final stage in CampaignStage.values) {
    for (final chest in chestsForStage(stage)) {
      if (chest.id == id) return chest;
    }
  }
  return null;
}

/// What a chest roll does to the "guaranteed Epic" counter and to the rarity.
class PityOutcome {
  /// Rarity of the cosmetic to give, null for none.
  final Rarity? rarity;

  /// The counter after this roll.
  final int pity;

  /// True when the Epic is there only because the counter reached its limit.
  final bool guaranteed;

  const PityOutcome({required this.rarity, required this.pity, required this.guaranteed});
}

/// Pity rule (spec 5.4): every opened chest that can hold a cosmetic counts as
/// a roll. A roll that does not end in an Epic or better cosmetic adds one to
/// the counter; an Epic or better resets it. When the counter is at
/// `EconomyConfig.chestPityRolls`, the next roll is a guaranteed Epic.
class ChestPity {
  ChestPity._();

  static PityOutcome resolve(ChestReward reward, int pity) {
    if (!reward.rollsCosmetic) {
      return PityOutcome(rarity: reward.cosmeticRarity, pity: pity, guaranteed: false);
    }
    final planned = reward.cosmeticRarity;
    final plannedIsEpicOrBetter = planned != null && planned.index >= Rarity.epic.index;
    if (plannedIsEpicOrBetter) {
      return PityOutcome(rarity: planned, pity: 0, guaranteed: false);
    }
    if (pity >= EconomyConfig.chestPityRolls) {
      return const PityOutcome(rarity: Rarity.epic, pity: 0, guaranteed: true);
    }
    return PityOutcome(rarity: planned, pity: pity + 1, guaranteed: false);
  }
}

/// What opening a chest really gave (after the inventory caps and the
/// duplicate rule).
class ChestResult {
  final WorldChest chest;
  final ChestReward reward;

  /// Units actually added to the inventory (can be below the reward when it was
  /// near its cap).
  final int hintsAdded;
  final int advancedNotesAdded;

  /// The cosmetic the player received (null when none, or when it was a
  /// duplicate that paid gems instead).
  final GrantedCosmetic? cosmetic;

  /// The cosmetic the chest rolled was already owned: [refundGems] were paid.
  final GrantedCosmetic? duplicateOf;
  final int refundGems;

  /// The Epic cosmetic came from the pity counter.
  final bool pityGuaranteed;

  const ChestResult({
    required this.chest,
    required this.reward,
    required this.hintsAdded,
    required this.advancedNotesAdded,
    this.cosmetic,
    this.duplicateOf,
    this.refundGems = 0,
    this.pityGuaranteed = false,
  });

  bool get hintsCutByCap => hintsAdded < reward.hints;
  bool get notesCutByCap => advancedNotesAdded < reward.advancedNotes;

  /// Gems the player got in total (the chest's own and the duplicate refund).
  int get totalGems => reward.gems + refundGems;
}
