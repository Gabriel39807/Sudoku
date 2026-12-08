import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_palette.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../challenge/application/streak_provider.dart';
import '../../../customization/application/customization_provider.dart';
import '../../../customization/domain/game_background_theme.dart';
import '../../../game/presentation/widgets/gem_frame.dart';
import '../../../progression/application/progression_provider.dart';
import '../../../stats/application/stats_provider.dart';
import '../../application/avatar_inventory_provider.dart';
import '../../application/cosmetic_inventory_provider.dart';
import '../../application/cosmetics_provider.dart';
import '../../domain/avatar_def.dart';
import '../../domain/background_catalog.dart';
import '../../domain/special_rewards.dart';
import 'board_backdrop.dart';
import 'player_profile_avatar.dart';
import '../../../../l10n/l10n.dart';

/// The section whose special pieces are on show.
enum SpecialSlot { avatar, avatarFrame, boardFrame, background, sky, palette }

final specialProgressProvider = Provider<SpecialProgress>((ref) {
  final stats = ref.watch(statsProvider).asData?.value;
  return SpecialProgress(
    bestStreak: ref.watch(streakProvider).bestStreak,
    wins: stats?.gamesWon ?? 0,
    perfectWins: stats?.perfectVictories ?? 0,
    winsByDifficulty: stats?.winsByDifficulty ?? const {},
    level: ref.watch(playerLevelProvider).level,
  );
});

/// Opens the pieces of a section that are earned by feats.
/// Grand trophies only exist as avatar frames and board frames.
List<SpecialGoal> _goalsFor(SpecialSlot slot) => [
      ...SpecialRewards.goals,
      if (slot == SpecialSlot.avatarFrame || slot == SpecialSlot.boardFrame) ...SpecialRewards.trophies,
    ];

class SpecialsButton extends ConsumerWidget {
  final SpecialSlot slot;

  const SpecialsButton(this.slot, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(specialProgressProvider);
    final goals = _goalsFor(slot);
    final earned = goals.where((g) => progress.earned(g.id)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GestureDetector(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0xFF1D1650),
          builder: (_) => FractionallySizedBox(heightFactor: 0.85, child: _SpecialsSheet(slot)),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFB4530A), Color(0xFF8A2BE2)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CandyColors.gold, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium, size: 20, color: CandyColors.gold),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.l10n.cosmeticsEspeciales(earned, goals.length),
                      style: TextStyle(fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecialsSheet extends ConsumerWidget {
  final SpecialSlot slot;

  const _SpecialsSheet(this.slot);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(specialProgressProvider);
    final avatars = ref.watch(avatarInventoryProvider);
    final backgrounds = ref.watch(cosmeticInventoryProvider);
    final frame = ref.watch(cosmeticsProvider).selectedFrame.id;
    final custom = ref.watch(customizationProvider);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220, childAspectRatio: 0.8, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: _goalsFor(slot).length,
      itemBuilder: (context, index) {
        final goal = _goalsFor(slot)[index];
        final g = goal.id;
        var name = goal.title;
        var owned = false;
        var selected = false;
        late Widget picture;
        late Future<void> Function() wear;

        switch (slot) {
          case SpecialSlot.avatar:
            final id = 'sp_a_$g';
            name = AvatarCatalog.byId(id)!.name;
            owned = avatars.ownsAvatar(id);
            selected = avatars.selectedAvatarId == id;
            picture = FittedBox(
                child: PlayerProfileAvatar(
                    avatarId: id, frameId: null, size: 90, showGlow: false, showBreathing: false));
            wear = () async {
              final notifier = ref.read(avatarInventoryProvider.notifier);
              await notifier.unlockAvatar(id);
              await notifier.selectAvatar(id);
            };
          case SpecialSlot.avatarFrame:
            final id = 'sp_f_$g';
            owned = avatars.ownsFrame(id);
            selected = avatars.selectedFrameId == id;
            picture = FittedBox(
                child: Padding(
              padding: const EdgeInsets.all(18),
              child: PlayerProfileAvatar(
                  avatarId: null, frameId: id, size: 80, showGlow: false, showBreathing: false),
            ));
            wear = () async {
              final notifier = ref.read(avatarInventoryProvider.notifier);
              await notifier.unlockFrame(id);
              await notifier.selectFrame(id);
            };
          case SpecialSlot.boardFrame:
            final id = 'sp_b_$g';
            selected = frame == id;
            picture = Center(child: AspectRatio(aspectRatio: 1, child: GemFrame(style: GemFrameStyle.of(id)!)));
            wear = () => ref.read(cosmeticsProvider.notifier).selectFrame(id);
          case SpecialSlot.background:
            final id = 'sp_g_$g';
            owned = backgrounds.isUnlocked(id);
            selected = backgrounds.equippedBackground == id;
            picture = Center(
                child: AspectRatio(aspectRatio: 1, child: BoardBackdrop(background: BackgroundCatalog.byId(id)!)));
            wear = () async {
              final notifier = ref.read(cosmeticInventoryProvider.notifier);
              await notifier.unlockBackground(id);
              await notifier.equipBackground(id);
            };
          case SpecialSlot.sky:
            final sky = GameBackgroundTheme.values.firstWhere((s) => s.id == 'sp_s_$g');
            selected = custom.background == sky;
            picture = DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky.gradientColors),
              ),
              child: const SizedBox.expand(),
            );
            wear = () async => ref.read(customizationProvider.notifier).setBackground(sky);
          case SpecialSlot.palette:
            final palette = AppPalette.specials[g]!;
            selected = custom.palette == palette;
            picture = Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final color in [palette.primary, palette.secondary, palette.accent])
                  Container(width: 30, height: 30, margin: const EdgeInsets.all(3), color: color),
              ],
            );
            wear = () async => ref.read(customizationProvider.notifier).setPalette(palette);
        }

        final unlocked = owned || progress.earned(g);
        final value = progress.valueOf(goal.metric).clamp(0, goal.target);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: unlocked ? wear : null,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: CandyColors.darken(goal.rarity.color, 0.55),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: selected ? CandyColors.gold : CandyColors.lighten(goal.rarity.color, 0.2),
                  width: selected ? 4 : 1.5),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(opacity: unlocked ? 1 : 0.4, child: picture),
                      if (!unlocked) const Center(child: Icon(Icons.lock, size: 30, color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: CandyFonts.display, fontSize: 14, color: Colors.white)),
                Text(goal.requirement,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.white70)),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: value / goal.target, minHeight: 5, color: CandyColors.gold),
                Text(unlocked ? context.l10n.cosmeticsConseguido : '$value / ${goal.target}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }
}
