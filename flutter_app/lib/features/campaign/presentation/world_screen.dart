import 'dart:math' as math;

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
import 'chest_modal.dart';
import 'tutorial_screen.dart';
import 'widgets/bouncy.dart';
import 'widgets/campaign_level_tile.dart';
import 'widgets/chest_art.dart';
import 'widgets/chest_aura.dart';
import 'widgets/kawaii_chest.dart';
import 'widgets/level_path.dart';
import 'widgets/next_chest_banner.dart';
import 'widgets/wiggle.dart';
import 'world_background.dart';
import 'world_completion_screen.dart';
import '../../../l10n/l10n.dart';

const _rowHeight = 104.0;

/// The path of one world: its levels with the chests between them. Finishing
/// the world opens its crown chest with a celebration.
class WorldScreen extends ConsumerStatefulWidget {
  final CampaignStage stage;

  const WorldScreen({super.key, required this.stage});

  @override
  ConsumerState<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends ConsumerState<WorldScreen> {
  ScrollController? _scroll;
  bool _opening = false;

  CampaignStage get stage => widget.stage;

  /// Levels (int) and chests (WorldChest) in path order.
  late final List<Object> _path = [
    for (var level = stage.levelStart; level <= stage.levelEnd; level++) ...[
      level,
      ...chestsForStage(stage).where((c) => c.level == level),
    ],
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await ref.read(campaignProvider.notifier).ready;
    await ref.read(adventureProvider.notifier).ready;
    if (!mounted) return;
    // Open the path at the level the player is on.
    final current = _path.indexOf(ref.read(campaignProvider).currentLevel);
    setState(() => _scroll = ScrollController(initialScrollOffset: math.max(0, current - 2) * _rowHeight));

    final crown = chestsForStage(stage).last;
    if (chestReady(crown, ref.read(campaignProvider))) await _openChest(crown);
  }

  Future<void> _openChest(WorldChest chest) async {
    if (_opening) return;
    _opening = true;
    try {
      final adventure = ref.read(adventureProvider.notifier);
      final result = await adventure.claimChest(chest.id);
      if (result == null || !mounted) return;
      final crown = chest.type == ChestType.completion;
      if (crown) await adventure.markWorldCleared(stage.datasetStage);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => crown
            ? WorldCompletionScreen(
                biome: BiomeConfig.forStageNum(stage.datasetStage),
                stageNum: stage.datasetStage,
                result: result,
              )
            : ChestOpenModal(chest: chest, result: result),
      ));
    } finally {
      _opening = false;
    }
  }

  void _play(int level) {
    final extra = {'level': level, 'variant': stage.variant.name};
    final needsTutorial = stage == CampaignStage.miniSudoku &&
        level <= 3 &&
        ref.read(campaignProvider).resultFor(level) == null;
    if (!needsTutorial) {
      context.push('/campaign-game', extra: extra);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TutorialScreen(
          level: level,
          variant: stage.variant,
          onComplete: () {
            Navigator.pop(context);
            context.push('/campaign-game', extra: extra);
          },
        ),
      ),
    );
  }

  void _showLevel(int level) {
    final result = ref.read(campaignProvider).resultFor(level);
    void play(BuildContext sheet) {
      Navigator.pop(sheet);
      _play(level);
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheet) => CandySheet(
        child: Material(
          color: Colors.transparent,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CampaignLevelTile(
                  level: level,
                  stage: stage,
                  unlocked: true,
                  result: result,
                  onTap: () => play(sheet),
                ),
                const SizedBox(height: 14),
                CandyButton(label: context.l10n.campaignJugar, icon: Icons.play_arrow, expand: true, onPressed: () => play(sheet)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(campaignProvider);
    final chests = ref.watch(adventureProvider).chests;
    final biome = BiomeConfig.forStageNum(stage.datasetStage);
    var done = 0;
    for (var l = stage.levelStart; l <= stage.levelEnd; l++) {
      if (progress.isCompleted(l)) done++;
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          WorldScenery(stageNum: stage.datasetStage, scroll: _scroll),
          SafeArea(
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
                      child: Center(
                        child: FittedBox(
                          child: CandyBanner('${biome.icon} ${biome.name}', color: Color(biome.accentColor)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Text(context.l10n.campaignNiveles(done, stage.levelCount),
                style: TextStyle(fontFamily: CandyFonts.body, fontWeight: FontWeight.w800, color: Colors.white, shadows: candyTextShadow),
              ),
              _banner(progress, chests),
              Expanded(
                child: _scroll == null
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemExtent: _rowHeight,
                        itemCount: _path.length,
                        itemBuilder: (context, i) => _row(_path[i], i, progress, chests),
                      ),
              ),
            ],
          ),
        ),
        ],
      ),
    );
  }

  /// A waiting chest comes first; otherwise how close the next one is.
  Widget _banner(CampaignProgress progress, Map<String, WorldChest> chests) {
    final all = chestsForStage(stage);
    for (final chest in all) {
      if (chestReady(chest, progress) && !(chests[chest.id]?.claimed ?? false)) {
        return NextChestBanner(key: const Key('next-chest-banner'), type: chest.type, ready: true);
      }
    }
    final next = nextChest(stage, progress);
    if (next == null) return const SizedBox.shrink();
    // The stretch starts after the previous chest.
    final from = all
        .where((c) => c.level < next.level)
        .fold(stage.levelStart - 1, (level, c) => math.max(level, c.level));
    final left = levelsToChest(stage, next, progress);
    return NextChestBanner(
      key: const Key('next-chest-banner'),
      type: next.type,
      ready: false,
      left: left,
      progress: (1 - left / (next.level - from)).clamp(0.0, 1.0),
    );
  }

  Widget _row(Object node, int index, CampaignProgress progress, Map<String, WorldChest> chests) {
    final child = switch (node) {
      WorldChest chest => _ChestNode(
          chest: chest,
          opened: chests[chest.id]?.claimed ?? false,
          ready: chestReady(chest, progress),
          left: chest.id == nextChest(stage, progress)?.id ? levelsToChest(stage, chest, progress) : null,
          onTap: () => _openChest(chest),
        ),
      _ => _LevelNode(
          level: node as int,
          stage: stage,
          progress: progress,
          onTap: () => _showLevel(node),
        ),
    };
    bool walked(int i) {
      final other = _path[i];
      return progress.isCompleted(other is WorldChest ? other.level : other as int);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: LayoutBuilder(
          builder: (context, box) {
            // The road winds from side to side.
            double centre(int i) =>
                box.maxWidth / 2 + math.sin(i * math.pi / 4) * 0.6 * (box.maxWidth - LevelBadge.width) / 2;
            final first = index == 0;
            final last = index == _path.length - 1;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: TrailSegment(
                    from: first ? null : centre(index - 1),
                    at: centre(index),
                    to: last ? null : centre(index + 1),
                    walkedIn: !first && walked(index - 1),
                    walkedOut: walked(index),
                  ),
                ),
                Positioned(
                  left: centre(index) - LevelBadge.width / 2,
                  top: 0,
                  bottom: 0,
                  width: LevelBadge.width,
                  child: Center(child: child),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  final int level;
  final CampaignStage stage;
  final CampaignProgress progress;
  final VoidCallback onTap;

  const _LevelNode({required this.level, required this.stage, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isUnlocked(level);
    final state = !unlocked
        ? BadgeState.locked
        : (progress.isCompleted(level) ? BadgeState.done : BadgeState.current);

    return GestureDetector(
      key: Key('level-$level'),
      behavior: HitTestBehavior.opaque,
      onTap: unlocked ? onTap : null,
      child: LevelBadge(
        level: level,
        stageNum: stage.datasetStage,
        state: state,
        stars: progress.resultFor(level)?.stars ?? 0,
        boss: stage.isBossLevel(level),
      ),
    );
  }
}

class _ChestNode extends StatelessWidget {
  final WorldChest chest;
  final bool opened;
  final bool ready;

  /// Levels left, only on the next chest to reach.
  final int? left;
  final VoidCallback onTap;

  const _ChestNode({
    required this.chest,
    required this.opened,
    required this.ready,
    required this.left,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final crown = chest.type == ChestType.completion;
    final canOpen = ready && !opened;
    final size = crown ? 80.0 : 74.0;
    final label = opened
        ? context.l10n.campaignAbierto
        : canOpen
            ? context.l10n.campaignAbrir
            : left != null
                ? (left == 1 ? context.l10n.campaignFalta1 : context.l10n.campaignFaltan(left!))
                : (crown ? context.l10n.campaignGranCofre : context.l10n.campaignCofre);

    Widget art = ChestArt(
      type: chest.type,
      size: size,
      open: opened ? 1 : 0,
      mood: opened ? ChestMood.happy : ChestMood.awake,
    );
    // The chest within reach calls for attention; a ready one even more.
    if (canOpen || left != null) art = Wiggle(strong: canOpen, child: art);
    if (canOpen || left != null) art = ChestAura(type: chest.type, size: size, child: art);

    final node = GestureDetector(
      key: Key('chest-${chest.id}'),
      onTap: canOpen ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          art,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: canOpen || left != null ? CandyColors.pink : const Color(0xCC2A1250),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            // One line, whatever the font: the row has no height to spare.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  maxLines: 1,
                  style: TextStyle(fontFamily: CandyFonts.display, fontSize: 11, height: 1.2, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
    return canOpen ? Bouncy(child: node) : node;
  }
}
