import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/candy.dart';
import '../application/adventure_provider.dart';
import '../application/campaign_provider.dart';
import '../domain/adventure_content.dart';
import '../domain/campaign_level.dart';
import '../domain/campaign_progress.dart';
import '../domain/chest.dart';
import 'world_background.dart';
import '../../../l10n/l10n.dart';

/// The world map: one card per world with its progress and chests.
class CampaignScreen extends ConsumerWidget {
  const CampaignScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(campaignProvider);
    final chests = ref.watch(adventureProvider).chests;

    return Scaffold(
      body: CandyBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Expanded(
                      child: Center(child: FittedBox(child: CandyBanner(context.l10n.campaignMundos, fontSize: 24))),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Text(context.l10n.campaignNivelesCompletados(progress.completedCount, progress.totalCount),
                style: TextStyle(fontFamily: CandyFonts.body, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 1000 ? 3 : (box.maxWidth >= 640 ? 2 : 1);
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisExtent: 148,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: CampaignStage.values.length,
                      itemBuilder: (context, i) => _PopIn(
                        index: i,
                        child: _WorldCard(stage: CampaignStage.values[i], progress: progress, chests: chests),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  final CampaignStage stage;
  final CampaignProgress progress;
  final Map<String, WorldChest> chests;

  const _WorldCard({required this.stage, required this.progress, required this.chests});

  @override
  Widget build(BuildContext context) {
    final biome = BiomeConfig.forStageNum(stage.datasetStage);
    final open = progress.isUnlocked(stage.levelStart);
    var done = 0;
    var stars = 0;
    for (var l = stage.levelStart; l <= stage.levelEnd; l++) {
      final result = progress.resultFor(l);
      if (result != null && result.completed) {
        done++;
        stars += result.stars;
      }
    }
    final worldChests = chestsForStage(stage);
    bool isOpened(WorldChest c) => chests[c.id]?.claimed ?? false;
    final opened = worldChests.where(isOpened).length;
    final waiting = worldChests.any((c) => !isOpened(c) && chestReady(c, progress));
    final status = stage.comingSoon
        ? context.l10n.campaignProximamente2
        : !open
            ? context.l10n.campaignCompletaElMundoAnterior
            :  context.l10n.campaignNiveles2(done, stage.levelCount, stars);
    final accent = open ? Color(biome.accentColor) : CandyColors.disabled;

    return GestureDetector(
      key: Key('world-${stage.datasetStage}'),
      onTap: open ? () => context.push('/campaign/world', extra: stage.datasetStage) : null,
      child: CandyPanel(
        accent: accent,
        tinted: open,
        padding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Locked worlds tease their art, drained of colour.
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ColorFiltered(
                colorFilter: open
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.matrix(_drained),
                child: WorldScenery(stageNum: stage.datasetStage, animate: false),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: open
                      ? const [Color(0xB31B0F3D), Color(0x401B0F3D)]
                      : const [Color(0xC71B0F3D), Color(0x591B0F3D)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
          children: [
            Opacity(opacity: open ? 1 : 0.45, child: Text(biome.icon, style: const TextStyle(fontSize: 48))),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 220,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        biome.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: CandyFonts.display, fontSize: 19, color: Colors.white),
                      ),
                      Text(
                        '${stage.name} · ${stage.variant.boardSize}×${stage.variant.boardSize}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: done / stage.levelCount,
                          minHeight: 9,
                          backgroundColor: Colors.black38,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      if (!stage.comingSoon)
                        Text(
                          waiting ? context.l10n.campaignCofreListo : context.l10n.campaignCofres(opened, worldChests.length),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: waiting ? CandyColors.gold : Colors.white70,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Icon(open ? Icons.chevron_right : Icons.lock, color: Colors.white),
          ],
        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps a third of the colour.
const _drained = <double>[
  0.46, 0.48, 0.06, 0, 0,
  0.14, 0.80, 0.06, 0, 0,
  0.14, 0.48, 0.38, 0, 0,
  0, 0, 0, 1, 0,
];

/// Cards arrive one after another, growing into place.
class _PopIn extends StatelessWidget {
  final int index;
  final Widget child;

  const _PopIn({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final delay = (index % 6) * 0.1;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Interval(delay, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, t, child) => Transform.scale(scale: 0.6 + 0.4 * t, child: child),
    );
  }
}
