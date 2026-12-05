import '../../economy/domain/look_unlocks.dart';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/rarity.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/avatar_def.dart';
import '../../cosmetics/domain/avatar_frame_def.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/consumable_type.dart';
import '../../economy/domain/economy_config.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/level_up_grant.dart';
import '../../wheel/data/wheel_storage.dart';
import '../domain/streak_milestone_grant.dart';

/// Hands out what a daily-streak milestone is worth (spec 5.1): tokens, gems, a
/// shield, a roulette spin and, on days 60 and 100, a cosmetic.
///
/// It only pays. Deciding that a milestone is due, and saving that it was
/// claimed BEFORE calling [grant], is the job of `StreakNotifier`, so a crash
/// can never pay a milestone twice.
class StreakMilestoneGranter {
  /// The Legendary frame of day 100. The game has no dedicated "streak frame"
  /// asset: this is the existing Legendary frame that fits a streak best.
  static const legendaryFrameId = 'frame_phoenix';

  final Ref _ref;
  final math.Random _random;

  StreakMilestoneGranter(this._ref, {math.Random? random}) : _random = random ?? math.Random();

  Future<StreakMilestoneGrant> grant(DailyStreakMilestone milestone) async {
    final wallet = _ref.read(walletProvider.notifier);
    if (milestone.tokens > 0) await wallet.addTokens(milestone.tokens);
    if (milestone.gems > 0) await wallet.addGems(milestone.gems);

    var shieldsAdded = 0;
    var compensation = 0;
    if (milestone.shields > 0) {
      shieldsAdded = await wallet.addConsumable(ConsumableType.streakShield, milestone.shields);
      // A shield that does not fit is paid at its shop price: nothing is lost.
      compensation = (milestone.shields - shieldsAdded) * EconomyConfig.streakShieldTokenCost;
      if (compensation > 0) await wallet.addTokens(compensation);
    }

    if (milestone.wheelSpins > 0) {
      await WheelStorage.addExtraSpins(milestone.wheelSpins);
    }

    GrantedCosmetic? cosmetic;
    var refund = 0;
    switch (milestone.cosmetic) {
      case StreakCosmeticReward.none:
        break;
      case StreakCosmeticReward.rareChest:
        final outcome = await _openChest();
        cosmetic = outcome.cosmetic;
        refund = outcome.refundGems;
      case StreakCosmeticReward.legendaryFrame:
        final outcome = await _grantLegendaryFrame();
        cosmetic = outcome.cosmetic;
        refund = outcome.refundGems;
    }
    if (refund > 0) await wallet.addGems(refund);

    return StreakMilestoneGrant(
      days: milestone.days,
      tokens: milestone.tokens,
      gems: milestone.gems,
      shieldsAdded: shieldsAdded,
      shieldCompensationTokens: compensation,
      wheelSpins: milestone.wheelSpins,
      cosmetic: cosmetic,
      refundGems: refund,
      gemBonus: milestone.gemBonus,
      xpBonus: milestone.xpBonus,
    );
  }

  // ── Day 100: Legendary frame ───────────────────────────────────────────

  Future<_CosmeticOutcome> _grantLegendaryFrame() async {
    final avatars = _ref.read(avatarInventoryProvider.notifier);
    await avatars.ready;
    final owned = _ref.read(avatarInventoryProvider).ownedFrameIds;
    final legendary = AvatarFrameCatalog.all.where((f) => f.rarity == Rarity.legendary).toList();
    final preferred = legendary.where((f) => f.id == legendaryFrameId).firstOrNull;
    final next = (preferred != null && !owned.contains(preferred.id))
        ? preferred
        : legendary.where((f) => !owned.contains(f.id)).firstOrNull;
    if (next == null) {
      // Owns them all: the usual 35 % of the price of the frame of the streak.
      return _CosmeticOutcome.refund(_refundFor((preferred ?? legendary.first).gemCost));
    }
    await avatars.unlockFrame(next.id);
    return _CosmeticOutcome.granted(GrantedCosmetic(
      kind: MilestoneCosmeticKind.frame,
      id: next.id,
      name: next.name,
      rarity: next.rarity,
    ));
  }

  // ── Day 60: chest with a Rare-or-better cosmetic ───────────────────────

  static const _chestRarities = [Rarity.rare, Rarity.epic, Rarity.legendary];

  Future<_CosmeticOutcome> _openChest() async {
    final avatars = _ref.read(avatarInventoryProvider.notifier);
    final backgrounds = _ref.read(cosmeticInventoryProvider.notifier);
    await avatars.ready;
    await backgrounds.ready;
    final ownedAvatars = _ref.read(avatarInventoryProvider).ownedAvatarIds;
    final ownedFrames = _ref.read(avatarInventoryProvider).ownedFrameIds;
    final ownedBackgrounds = _ref.read(cosmeticInventoryProvider).unlockedBackgrounds;

    List<GrantedCosmetic> unowned(Rarity rarity) => [
          for (final a in AvatarCatalog.all)
            if (a.rarity == rarity && !ownedAvatars.contains(a.id) && LookUnlocks.of(LookKind.avatar, a.id).quest == null)
              GrantedCosmetic(kind: MilestoneCosmeticKind.avatar, id: a.id, name: a.name, rarity: a.rarity),
          for (final f in AvatarFrameCatalog.all)
            if (f.rarity == rarity &&
                f.id != AvatarFrameCatalog.defaultId &&
                !ownedFrames.contains(f.id) &&
                LookUnlocks.of(LookKind.avatarFrame, f.id).quest == null)
              GrantedCosmetic(kind: MilestoneCosmeticKind.frame, id: f.id, name: f.name, rarity: f.rarity),
          for (final b in BackgroundCatalog.all)
            if (b.rarity == rarity &&
                !b.isAlwaysUnlocked &&
                !ownedBackgrounds.contains(b.id) &&
                LookUnlocks.of(LookKind.background, b.id).quest == null)
              GrantedCosmetic(
                kind: MilestoneCosmeticKind.background,
                id: b.id,
                name: b.name,
                rarity: b.rarity,
                assetPath: b.assetPath,
              ),
        ];

    final rolled = _rollRarity();
    // The rolled rarity first; when the player owns all of it, the next ones.
    final order = [
      rolled,
      ..._chestRarities.where((r) => r != rolled),
    ];
    for (final rarity in order) {
      final candidates = unowned(rarity);
      if (candidates.isEmpty) continue;
      final pick = candidates[_random.nextInt(candidates.length)];
      switch (pick.kind) {
        case MilestoneCosmeticKind.avatar:
          await avatars.unlockAvatar(pick.id);
        case MilestoneCosmeticKind.frame:
          await avatars.unlockFrame(pick.id);
        case MilestoneCosmeticKind.background:
          await backgrounds.unlockBackground(pick.id);
      }
      return _CosmeticOutcome.granted(pick);
    }
    // Owns every Rare-or-better cosmetic: 35 % of the price of one of the rolled rarity.
    return _CosmeticOutcome.refund(_refundFor(_cheapestPrice(rolled)));
  }

  Rarity _rollRarity() {
    final weights = EconomyConfig.dailyStreakChestRarityWeights;
    final total = weights.values.fold<int>(0, (a, b) => a + b);
    var roll = _random.nextInt(total);
    for (final rarity in _chestRarities) {
      roll -= weights[rarity.name] ?? 0;
      if (roll < 0) return rarity;
    }
    return _chestRarities.first;
  }

  /// Cheapest avatar or frame of [rarity]: backgrounds have no price.
  int _cheapestPrice(Rarity rarity) {
    final prices = [
      for (final a in AvatarCatalog.all)
        if (a.rarity == rarity) a.gemCost,
      for (final f in AvatarFrameCatalog.all)
        if (f.rarity == rarity && f.gemCost > 0) f.gemCost,
    ];
    if (prices.isEmpty) return rarity == Rarity.rare ? 0 : _cheapestPrice(Rarity.rare);
    return prices.reduce(math.min);
  }

  int _refundFor(int price) => (price * EconomyConfig.duplicateCosmeticRefund).round();
}

class _CosmeticOutcome {
  final GrantedCosmetic? cosmetic;
  final int refundGems;

  const _CosmeticOutcome._(this.cosmetic, this.refundGems);
  factory _CosmeticOutcome.granted(GrantedCosmetic c) => _CosmeticOutcome._(c, 0);
  factory _CosmeticOutcome.refund(int gems) => _CosmeticOutcome._(null, gems);
}

final streakMilestoneGranterProvider = Provider<StreakMilestoneGranter>(
  (ref) => StreakMilestoneGranter(ref),
);
