import '../../../core/audio/audio_events.dart';
import '../../../core/audio/sfx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_palette.dart';
import '../../../shared/widgets/candy.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/application/cosmetics_provider.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../../customization/application/customization_provider.dart';
import '../../customization/domain/game_background_theme.dart';
import '../../menu/presentation/widgets/sunburst.dart';
import '../application/look_ownership_provider.dart';
import '../application/wallet_provider.dart';
import '../../../ui/currency/currency_type.dart';
import 'not_enough_dialog.dart';
import '../domain/look_unlocks.dart';
import '../../../l10n/l10n.dart';

/// The picture of any wearable piece.
class LookPreview extends StatelessWidget {
  final LookKind kind;
  final String id;
  const LookPreview(this.kind, this.id, {super.key});

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case LookKind.sky:
        final sky = GameBackgroundTheme.values.firstWhere((s) => s.id == id);
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 3),
            gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky.gradientColors),
          ),
        );
      case LookKind.palette:
        final palette = AppPalette.all[int.parse(id)];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final color in [palette.primary, palette.secondary, palette.accent])
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
              ),
          ],
        );
      default:
        return RewardPreview(lookReward(kind, id));
    }
  }
}

/// The unlock card of a piece.
UnlockReward lookReward(LookKind kind, String id) => UnlockReward(
      id: 'buy_${kind.name}_$id',
      type: switch (kind) {
        LookKind.avatar => RewardType.avatar,
        LookKind.avatarFrame => RewardType.frame,
        LookKind.boardFrame => RewardType.boardFrame,
        LookKind.background => RewardType.background,
        _ => RewardType.achievement,
      },
      rarity: LookUnlocks.rarityOf(kind, id),
      title: LookUnlocks.nameOf(kind, id),
      cosmeticId: id,
    );

bool ownsLook(WidgetRef ref, LookKind kind, String id) => switch (kind) {
      LookKind.avatar => ref.watch(avatarInventoryProvider).ownsAvatar(id),
      LookKind.avatarFrame => ref.watch(avatarInventoryProvider).ownsFrame(id),
      LookKind.background => ref.watch(cosmeticInventoryProvider).isUnlocked(id),
      _ => ref.watch(lookOwnershipProvider).owns(kind, id),
    };

/// Asks, charges, hands the piece over and celebrates it. Returns whether it
/// was bought.
Future<bool> confirmAndBuyLook(BuildContext context, WidgetRef ref,
    {required LookKind kind, required String id, required int price, int? fullPrice}) async {
  // The tile that asked may be rebuilt once owned; the navigator stays.
  final root = Navigator.of(context, rootNavigator: true).context;
  final wallet = ref.read(walletProvider.notifier);
  final avatars = ref.read(avatarInventoryProvider.notifier);
  final backgrounds = ref.read(cosmeticInventoryProvider.notifier);
  final frames = ref.read(cosmeticsProvider.notifier);
  final custom = ref.read(customizationProvider.notifier);
  final yes = await showDialog<bool>(
    context: context,
    builder: (_) => LookBuyDialog(
        kind: kind, id: id, price: price, fullPrice: fullPrice, gems: ref.read(walletProvider).gems),
  );
  if (yes != true) return false;
  if (!await wallet.buyPremiumCosmetic(LookUnlocks.key(kind, id), price)) {
    Sfx.play(AudioEvent.purchaseFail);
    if (root.mounted) {
      await showNotEnough(root, currency: CurrencyType.gems, missing: price - ref.read(walletProvider).gems);
    }
    return false;
  }
  Sfx.play(AudioEvent.purchaseSuccess);
  if (kind == LookKind.avatar) await avatars.unlockAvatar(id);
  if (kind == LookKind.avatarFrame) await avatars.unlockFrame(id);
  if (kind == LookKind.background) await backgrounds.unlockBackground(id);
  if (!root.mounted) return true;
  final result = await RewardQueue.show(root, lookReward(kind, id));
  if (result == 'equip') await _wear(kind, id, avatars, backgrounds, frames, custom);
  return true;
}

class LookBuyDialog extends StatelessWidget {
  final LookKind kind;
  final String id;
  final int price;
  final int? fullPrice;
  final int gems;

  const LookBuyDialog(
      {super.key, required this.kind, required this.id, required this.price, this.fullPrice, required this.gems});

  @override
  Widget build(BuildContext context) {
    final rarity = LookUnlocks.rarityOf(kind, id);
    final missing = price - gems;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: CandyPanel(
          accent: rarity.color,
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(child: CandyBanner(LookUnlocks.nameOf(kind, id), fontSize: 20)),
                const SizedBox(height: 8),
                Text('${LookUnlocks.kindLabel(kind)} · ${rarity.label}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                SizedBox(
                  height: 190,
                  child: Center(
                    child: Sunburst(
                      size: 150,
                      color: rarity.color.withValues(alpha: 0.6),
                      child: SizedBox(
                        width: 130,
                        height: 130,
                        child: FittedBox(fit: BoxFit.scaleDown, child: LookPreview(kind, id)),
                      ),
                    ).animate().scale(duration: 500.ms, curve: Curves.elasticOut, begin: const Offset(0.4, 0.4)),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.diamond, color: CandyColors.pink, size: 26),
                    const SizedBox(width: 6),
                    if (fullPrice != null) ...[
                      Text('$fullPrice',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 18, decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 8),
                    ],
                    Text('$price',
                        style: TextStyle(
                            fontFamily: CandyFonts.display, fontSize: 30, color: Colors.white)),
                  ],
                ),
                Text(
                  missing > 0 ? context.l10n.economyTeFaltanGemas(missing) : context.l10n.economyTeQuedaranGemas(gems - price),
                  style: TextStyle(color: missing > 0 ? CandyColors.gold : Colors.white70),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: CandyButton(
                    label: context.l10n.economyComprar,
                    color: CandyColors.green,
                    height: 54,
                    expand: true,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(context.l10n.economyAhoraNo, style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Puts an owned piece on.
Future<void> wearLook(WidgetRef ref, LookKind kind, String id) => _wear(
    kind,
    id,
    ref.read(avatarInventoryProvider.notifier),
    ref.read(cosmeticInventoryProvider.notifier),
    ref.read(cosmeticsProvider.notifier),
    ref.read(customizationProvider.notifier));

Future<void> _wear(LookKind kind, String id, AvatarInventoryNotifier avatars, CosmeticInventoryNotifier backgrounds,
    CosmeticsNotifier frames, CustomizationNotifier custom) async {
  switch (kind) {
    case LookKind.avatar:
      await avatars.selectAvatar(id);
    case LookKind.avatarFrame:
      await avatars.selectFrame(id);
    case LookKind.background:
      await backgrounds.equipBackground(id);
    case LookKind.boardFrame:
      await frames.selectFrame(id);
    case LookKind.sky:
      custom.setBackground(GameBackgroundTheme.values.firstWhere((s) => s.id == id));
    case LookKind.palette:
      custom.setPalette(AppPalette.all[int.parse(id)]);
  }
}
