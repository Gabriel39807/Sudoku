import '../../economy/domain/look_unlocks.dart';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/avatar_def.dart';
import '../../cosmetics/domain/avatar_frame_def.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/consumable_type.dart';
import '../../progression/domain/level_rewards.dart';
import '../../progression/domain/level_up_grant.dart';
import '../../wheel/data/wheel_storage.dart';
import '../domain/campaign_level.dart';
import '../domain/chest.dart';
import '../domain/chest_cosmetic_picker.dart';

/// Pays what a chest holds: tokens, gems, hints, advanced notes, roulette
/// spins and a cosmetic (spec 5.4). It does not decide whether the chest was
/// already opened (the adventure notifier does, before calling it).
class ChestGranter {
  final Ref _ref;

  ChestGranter(this._ref);

  /// Opens [chest] with the current pity counter [pity]. Returns what was
  /// given and the counter to save.
  Future<({ChestResult result, int pity})> grant(WorldChest chest, {required int pity}) async {
    final stage = CampaignStage.fromLevel(chest.level).datasetStage;
    final plan = chest.generateReward(stage);
    final outcome = ChestPity.resolve(plan, pity);

    final wallet = _ref.read(walletProvider.notifier);
    await wallet.ready;
    if (plan.tokens > 0) await wallet.addTokens(plan.tokens);
    if (plan.gems > 0) await wallet.addGems(plan.gems);
    final hints = await wallet.addConsumable(ConsumableType.hint, plan.hints);
    final notes = await wallet.addConsumable(ConsumableType.advancedNote, plan.advancedNotes);
    if (plan.spins > 0) await WheelStorage.addExtraSpins(plan.spins);

    GrantedCosmetic? cosmetic;
    GrantedCosmetic? duplicateOf;
    var refund = 0;
    final wanted = outcome.rarity;
    if (wanted != null) {
      final pick = ChestCosmeticPicker.pick(
        wanted: wanted,
        catalog: _catalog(),
        owned: await _ownedKeys(),
        rng: math.Random(chest.level * 7 + stage * 13 + 977),
      );
      if (pick != null) {
        final granted = GrantedCosmetic(
          kind: pick.option.kind,
          id: pick.option.id,
          name: pick.option.name,
          rarity: pick.option.rarity,
          assetPath: pick.option.assetPath,
        );
        if (pick.duplicate) {
          duplicateOf = granted;
          refund = pick.refundGems;
          if (refund > 0) await wallet.addGems(refund);
        } else {
          await _unlock(pick.option);
          cosmetic = granted;
        }
      }
    }

    return (
      result: ChestResult(
        chest: chest,
        reward: plan,
        hintsAdded: hints,
        advancedNotesAdded: notes,
        cosmetic: cosmetic,
        duplicateOf: duplicateOf,
        refundGems: refund,
        pityGuaranteed: outcome.guaranteed,
      ),
      pity: outcome.pity,
    );
  }

  /// What chests hold: the avatars, avatar frames and backgrounds that are
  /// only found in them.
  List<CosmeticOption> _catalog() => [
        for (final a in AvatarCatalog.all)
          if (LookUnlocks.of(LookKind.avatar, a.id).chest)
          CosmeticOption(
            kind: MilestoneCosmeticKind.avatar,
            id: a.id,
            name: a.name,
            rarity: a.rarity,
            price: a.gemCost,
            assetPath: a.displayAssetPath,
          ),
        for (final f in AvatarFrameCatalog.all)
          if (LookUnlocks.of(LookKind.avatarFrame, f.id).chest)
            CosmeticOption(
              kind: MilestoneCosmeticKind.frame,
              id: f.id,
              name: f.name,
              rarity: f.rarity,
              price: f.gemCost,
              assetPath: f.displayAssetPath,
            ),
        for (final b in BackgroundCatalog.all)
          if (LookUnlocks.of(LookKind.background, b.id).chest)
            CosmeticOption(
              kind: MilestoneCosmeticKind.background,
              id: b.id,
              name: b.name,
              rarity: b.rarity,
              assetPath: b.assetPath,
            ),
      ];

  Future<Set<String>> _ownedKeys() async {
    final avatars = _ref.read(avatarInventoryProvider.notifier);
    final backgrounds = _ref.read(cosmeticInventoryProvider.notifier);
    await avatars.ready;
    await backgrounds.ready;
    final a = _ref.read(avatarInventoryProvider);
    final b = _ref.read(cosmeticInventoryProvider);
    return {
      for (final id in a.ownedAvatarIds) 'avatar:$id',
      for (final id in a.ownedFrameIds) 'frame:$id',
      for (final id in b.unlockedBackgrounds) 'background:$id',
    };
  }

  Future<void> _unlock(CosmeticOption option) async {
    switch (option.kind) {
      case MilestoneCosmeticKind.avatar:
        await _ref.read(avatarInventoryProvider.notifier).unlockAvatar(option.id);
      case MilestoneCosmeticKind.frame:
        await _ref.read(avatarInventoryProvider.notifier).unlockFrame(option.id);
      case MilestoneCosmeticKind.background:
        await _ref.read(cosmeticInventoryProvider.notifier).unlockBackground(option.id);
    }
  }
}

final chestGranterProvider = Provider<ChestGranter>((ref) => ChestGranter(ref));
