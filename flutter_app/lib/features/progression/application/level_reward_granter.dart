import '../../economy/domain/look_unlocks.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/rarity.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/avatar_def.dart';
import '../../cosmetics/domain/avatar_frame_def.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../cosmetics/domain/background_cosmetic.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../wheel/data/wheel_storage.dart';
import '../data/progression_storage.dart';
import '../domain/level_rewards.dart';
import '../domain/level_up_grant.dart';

/// Grants what reaching a level is worth: the gems and tokens of the level and,
/// on a milestone, cosmetics, consumables and roulette spins (spec 5.1 and 5.5).
///
/// Every milestone is granted once: the claimed levels are saved before the
/// reward is handed out. All calls are queued so two of them never grant the
/// same milestone twice.
class LevelRewardGranter {
  final Ref _ref;
  Future<void> _queue = Future.value();

  LevelRewardGranter(this._ref);

  /// Grants every level from [fromLevel] to [toLevel] (both included), in order.
  Future<List<LevelUpGrant>> grantLevels(int fromLevel, int toLevel) {
    return _serialized(() async {
      final grants = <LevelUpGrant>[];
      for (var level = fromLevel; level <= toLevel; level++) {
        grants.add(await _grantLevel(level));
      }
      return grants;
    });
  }

  /// Grants the milestones up to [currentLevel] that were never granted. Used
  /// at startup so players who were already past a milestone before milestones
  /// were real do not lose them. Idempotent.
  Future<List<LevelUpGrant>> claimPendingMilestones(int currentLevel) {
    return _serialized(() async {
      final claimed = await ProgressionStorage.loadClaimedMilestones();
      final pending = LevelRewardRegistry.all
          .where((r) => r.level <= currentLevel && !claimed.contains(r.level));
      final grants = <LevelUpGrant>[];
      for (final reward in pending) {
        grants.add(await _grantMilestone(reward, gems: 0, tokens: 0));
      }
      // Backgrounds earned by level that were never unlocked (the inventory may
      // have loaded before the saved level was known): unlock them silently.
      await _unlockBackgroundsUpTo(currentLevel);
      return grants;
    });
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  // ── One level ──────────────────────────────────────────────────────────

  Future<LevelUpGrant> _grantLevel(int level) async {
    final gems = EconomyConfig.levelUpGemsFor(level);
    final tokens = EconomyConfig.levelUpTokensFor(level);
    final claimed = await ProgressionStorage.loadClaimedMilestones();
    final milestone = LevelRewardRegistry.unlockedAt(level)
        .where((r) => !claimed.contains(r.level))
        .firstOrNull;

    final LevelUpGrant grant;
    if (milestone != null) {
      grant = await _grantMilestone(milestone, gems: gems, tokens: tokens);
    } else {
      final wallet = _ref.read(walletProvider.notifier);
      await wallet.addGems(gems);
      await wallet.addTokens(tokens);
      grant = LevelUpGrant(level: level, gems: gems, tokens: tokens);
    }
    // After the milestone, so a background the milestone already gave is not
    // announced twice.
    return grant.withCosmetics(await _unlockBackgroundsUpTo(level));
  }

  /// Unlocks the backgrounds earned by level that the player does not own yet
  /// and are due at [level] or earlier. Returns what it unlocked.
  Future<List<GrantedCosmetic>> _unlockBackgroundsUpTo(int level) async {
    final inventory = _ref.read(cosmeticInventoryProvider.notifier);
    await inventory.ready;
    final owned = _ref.read(cosmeticInventoryProvider).unlockedBackgrounds;
    final due = BackgroundCatalog.all
        .where((b) => LookUnlocks.of(LookKind.background, b.id).level != null && b.unlockLevel! <= level && !owned.contains(b.id))
        .toList()
      ..sort((a, b) => a.unlockLevel!.compareTo(b.unlockLevel!));
    final unlocked = <GrantedCosmetic>[];
    for (final bg in due) {
      await inventory.unlockBackground(bg.id);
      unlocked.add(GrantedCosmetic(
        kind: MilestoneCosmeticKind.background,
        id: bg.id,
        name: bg.name,
        rarity: bg.rarity,
        assetPath: bg.assetPath,
      ));
    }
    return unlocked;
  }

  Future<LevelUpGrant> _grantMilestone(
    LevelReward reward, {
    required int gems,
    required int tokens,
  }) async {
    // Claim first: if something fails later the player may miss a reward, but
    // can never receive it twice.
    final claimed = await ProgressionStorage.loadClaimedMilestones();
    await ProgressionStorage.saveClaimedMilestones({...claimed, reward.level});

    final wallet = _ref.read(walletProvider.notifier);
    if (gems > 0) await wallet.addGems(gems);
    if (tokens > 0) await wallet.addTokens(tokens);

    final items = <GrantedItem>[];
    for (final item in reward.items) {
      final added = await wallet.addConsumable(item.type, item.amount);
      items.add(GrantedItem(type: item.type, requested: item.amount, added: added));
    }

    if (reward.rouletteSpins > 0) {
      await WheelStorage.addExtraSpins(reward.rouletteSpins);
    }

    final cosmetics = <GrantedCosmetic>[];
    final skipped = <MilestoneCosmetic>[];
    var refundGems = 0;
    for (final wanted in reward.cosmetics) {
      final outcome = await _grantCosmetic(wanted);
      switch (outcome) {
        case _Granted(:final cosmetic):
          cosmetics.add(cosmetic);
        case _Refunded(:final gems):
          refundGems += gems;
          await wallet.addGems(gems);
        case _Skipped():
          skipped.add(wanted);
      }
    }

    return LevelUpGrant(
      level: reward.level,
      gems: gems,
      tokens: tokens,
      items: items,
      rouletteSpins: reward.rouletteSpins,
      cosmetics: cosmetics,
      refundGems: refundGems,
      skippedCosmetics: skipped,
    );
  }

  // ── Cosmetics ──────────────────────────────────────────────────────────

  /// Unlocks the first cosmetic of the wanted kind and rarity the player does
  /// not own. When they own all of them, pays back part of the price. When no
  /// asset of that rarity exists yet (there is no mythic background), nothing is
  /// invented: for backgrounds the closest lower rarity is used instead.
  Future<_Outcome> _grantCosmetic(MilestoneCosmetic wanted) async {
    switch (wanted.kind) {
      case MilestoneCosmeticKind.avatar:
        final avatars = _ref.read(avatarInventoryProvider.notifier);
        await avatars.ready;
        final all = AvatarCatalog.all
            .where((a) => a.rarity == wanted.rarity && LookUnlocks.of(LookKind.avatar, a.id).quest == null)
            .toList();
        if (all.isEmpty) return const _Skipped();
        final owned = _ref.read(avatarInventoryProvider).ownedAvatarIds;
        final next = all.where((a) => !owned.contains(a.id)).firstOrNull;
        if (next == null) return _Refunded(_refundFor(all.first.gemCost));
        await avatars.unlockAvatar(next.id);
        return _Granted(GrantedCosmetic(
          kind: MilestoneCosmeticKind.avatar,
          id: next.id,
          name: next.name,
          rarity: next.rarity,
        ));

      case MilestoneCosmeticKind.frame:
        final avatars = _ref.read(avatarInventoryProvider.notifier);
        await avatars.ready;
        final all = AvatarFrameCatalog.all
            .where((f) =>
                f.rarity == wanted.rarity &&
                f.id != AvatarFrameCatalog.defaultId &&
                LookUnlocks.of(LookKind.avatarFrame, f.id).quest == null)
            .toList();
        if (all.isEmpty) return const _Skipped();
        final owned = _ref.read(avatarInventoryProvider).ownedFrameIds;
        final next = all.where((f) => !owned.contains(f.id)).firstOrNull;
        if (next == null) return _Refunded(_refundFor(all.first.gemCost));
        await avatars.unlockFrame(next.id);
        return _Granted(GrantedCosmetic(
          kind: MilestoneCosmeticKind.frame,
          id: next.id,
          name: next.name,
          rarity: next.rarity,
        ));

      case MilestoneCosmeticKind.background:
        final inventory = _ref.read(cosmeticInventoryProvider.notifier);
        await inventory.ready;
        final candidates = _backgroundsOfRarityOrCloser(wanted.rarity);
        if (candidates.isEmpty) return const _Skipped();
        final owned = _ref.read(cosmeticInventoryProvider).unlockedBackgrounds;
        // Those earned by level may all be the player's already by the time the
        // milestone pays: then one of the same rarity sold or kept in a chest.
        final next = candidates.where((b) => !owned.contains(b.id)).firstOrNull ??
            BackgroundCatalog.all
                .where((b) =>
                    b.rarity == wanted.rarity &&
                    !owned.contains(b.id) &&
                    LookUnlocks.of(LookKind.background, b.id).quest == null)
                .firstOrNull;
        // Backgrounds have no price, so an owned one pays nothing back.
        if (next == null) return const _Skipped();
        await inventory.unlockBackground(next.id);
        return _Granted(GrantedCosmetic(
          kind: MilestoneCosmeticKind.background,
          id: next.id,
          name: next.name,
          rarity: next.rarity,
          assetPath: next.assetPath,
        ));
    }
  }

  /// Backgrounds that are earned by level, of [rarity] or, when the catalog has
  /// none of it, of the closest lower rarity that has some. Earliest first.
  List<BackgroundCosmetic> _backgroundsOfRarityOrCloser(Rarity rarity) {
    for (var i = rarity.index; i >= 0; i--) {
      final found = BackgroundCatalog.all
          .where((b) => b.rarity == Rarity.values[i] && LookUnlocks.of(LookKind.background, b.id).level != null)
          .toList()
        ..sort((a, b) => a.unlockLevel!.compareTo(b.unlockLevel!));
      if (found.isNotEmpty) return found;
    }
    return const [];
  }

  int _refundFor(int price) => (price * EconomyConfig.duplicateCosmeticRefund).round();
}

sealed class _Outcome {
  const _Outcome();
}

class _Granted extends _Outcome {
  final GrantedCosmetic cosmetic;
  const _Granted(this.cosmetic);
}

class _Refunded extends _Outcome {
  final int gems;
  const _Refunded(this.gems);
}

class _Skipped extends _Outcome {
  const _Skipped();
}

final levelRewardGranterProvider = Provider<LevelRewardGranter>(
  (ref) => LevelRewardGranter(ref),
);
