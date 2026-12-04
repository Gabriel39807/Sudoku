import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../game/presentation/widgets/gem_frame.dart';
import '../application/cosmetics_provider.dart';
import '../application/cosmetic_inventory_provider.dart';
import '../application/avatar_inventory_provider.dart';
import '../domain/avatar_def.dart';
import '../domain/avatar_frame_def.dart';
import '../domain/avatar_inventory.dart';
import '../domain/background_cosmetic.dart';
import '../domain/background_catalog.dart';
import '../domain/frame_skin.dart';
import '../../progression/application/progression_provider.dart';
import '../../../core/theme/theme_palette.dart';
import '../../../shared/rarity.dart';
import '../../customization/application/customization_provider.dart';
import '../../customization/domain/game_background_theme.dart';
import 'widgets/player_profile_avatar.dart';

class CustomizationScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const CustomizationScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<CustomizationScreen> createState() =>
      _CustomizationScreenState();
}

class _CustomizationScreenState extends ConsumerState<CustomizationScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 3),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatarInv = ref.watch(avatarInventoryProvider);

    final preview = _AvatarPreviewWidget(
      key: const ValueKey('avatar-preview'),
      avatarId: avatarInv.selectedAvatarId,
      frameId: avatarInv.selectedFrameId,
    );
    final catalogue = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: _CandyTabs(controller: _tabController),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              _AvatarsTab(),
              _AvatarFramesTab(),
              _FondosTab(),
              _TemasTab(),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('PERSONALIZAR'),
        centerTitle: true,
      ),
      body: CandySheet(
        colors: const [Color(0xFF12849B), Color(0xFF4F46B5), Color(0xFFB53C7C)],
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth >= 640
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 260,
                        child: Padding(padding: const EdgeInsets.all(10), child: preview),
                      ),
                      Expanded(child: catalogue),
                    ],
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        child: preview,
                      ),
                      Expanded(child: catalogue),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The four sections as big pills, each with its own color.
class _CandyTabs extends StatelessWidget {
  final TabController controller;
  const _CandyTabs({required this.controller});

  static const _tabs = [
    ('Avatares', Icons.face, CandyColors.pink),
    ('Marcos', Icons.filter_frames, CandyColors.orange),
    ('Fondos', Icons.landscape, CandyColors.green),
    ('Temas', Icons.palette, CandyColors.blue),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _tab(i),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tab(int i) {
    final (label, icon, color) = _tabs[i];
    final active = controller.index == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => controller.animateTo(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: active
                ? [CandyColors.lighten(color), color]
                : [CandyColors.darken(color, 0.4), CandyColors.darken(color, 0.55)],
          ),
          border: Border.all(
            color: active ? Colors.white : Colors.white30,
            width: active ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: CandyFonts.display,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: candyTextShadow,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Avatar Preview ──────────────────────────────────────────────────────────

class _AvatarPreviewWidget extends StatelessWidget {
  final String? avatarId;
  final String? frameId;

  const _AvatarPreviewWidget({
    super.key,
    required this.avatarId,
    required this.frameId,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = avatarId != null ? AvatarCatalog.byId(avatarId!) : null;
    final frame = frameId != null ? AvatarFrameCatalog.byId(frameId!) : null;

    return CandyPanel(
      accent: avatar?.rarity.color ?? CandyColors.gold,
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, box) {
          // Narrow side column: stacked; full width: side by side.
          final stacked = box.maxWidth < 300;
          final picture = PlayerProfileAvatar(
            avatarId: avatarId,
            frameId: frameId,
            size: stacked ? 150 : 80,
            showBreathing: true,
          );
          final names = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              if (avatar != null)
                Text(
                  avatar.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              if (avatar != null)
                _Pill(text: avatar.rarity.label, color: avatar.rarity.color),
              if (frame != null && frame.id != 'none')
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _Pill(text: frame.name, color: frame.rarity.color),
                ),
            ],
          );
          return stacked
              ? SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [picture, const SizedBox(height: 10), names],
                  ),
                )
              : Row(
                  children: [
                    picture,
                    const SizedBox(width: 18),
                    Expanded(child: names),
                  ],
                );
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: CandyColors.darken(color, 0.25),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CandyColors.lighten(color, 0.3), width: 1.5),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

// ── Avatars Tab ─────────────────────────────────────────────────────────────

class _AvatarsTab extends ConsumerWidget {
  const _AvatarsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inv = ref.watch(avatarInventoryProvider);
    final notifier = ref.read(avatarInventoryProvider.notifier);
    final catalog = AvatarCatalog.all;

    final common =
        catalog.where((a) => a.rarity == Rarity.common).toList();
    final rare = catalog.where((a) => a.rarity == Rarity.rare).toList();
    final epic = catalog.where((a) => a.rarity == Rarity.epic).toList();
    final legendary =
        catalog.where((a) => a.rarity == Rarity.legendary).toList();
    final mythic =
        catalog.where((a) => a.rarity == Rarity.mythic).toList();

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        _AvatarSection(
          title: 'COMUNES',
          avatars: common,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: 'RAROS',
          avatars: rare,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: 'ÉPICOS',
          avatars: epic,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: 'LEGENDARIOS',
          avatars: legendary,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: 'MÍTICOS',
          avatars: mythic,
          inv: inv,
          notifier: notifier,
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _AvatarSection extends StatelessWidget {
  final String title;
  final List<AvatarDef> avatars;
  final AvatarInventory inv;
  final AvatarInventoryNotifier notifier;

  const _AvatarSection({
    required this.title,
    required this.avatars,
    required this.inv,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    if (avatars.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _SectionHeader(title: title)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 132,
              mainAxisExtent: 132,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final avatar = avatars[index];
                final owned = inv.ownsAvatar(avatar.id);
                return _CollectibleTile(
                  name: avatar.name,
                  color: avatar.rarity.color,
                  owned: owned,
                  selected: inv.selectedAvatarId == avatar.id,
                  onTap: owned ? () => notifier.selectAvatar(avatar.id) : null,
                  picture: PlayerProfileAvatar(
                    avatarId: avatar.id,
                    frameId: null,
                    size: 56,
                    showGlow: false,
                    showBreathing: false,
                  ),
                );
              },
              childCount: avatars.length,
            ),
          ),
        ),
      ],
    );
  }
}

/// One avatar or avatar frame of the collection.
class _CollectibleTile extends StatelessWidget {
  final String name;
  final Color color;
  final bool owned;
  final bool selected;
  final VoidCallback? onTap;
  final Widget picture;

  const _CollectibleTile({
    required this.name,
    required this.color,
    required this.owned,
    required this.selected,
    required this.onTap,
    required this.picture,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CandyColors.darken(color, owned ? 0.1 : 0.5),
              CandyColors.darken(color, owned ? 0.55 : 0.7),
            ],
          ),
          border: Border.all(
            color: selected ? CandyColors.gold : CandyColors.lighten(color, 0.2),
            width: selected ? 4 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(opacity: owned ? 1 : 0.5, child: FittedBox(child: picture)),
                  if (!owned) const Icon(Icons.lock, size: 28, color: Colors.white),
                  if (selected)
                    const Align(
                      alignment: Alignment.topRight,
                      child: Icon(Icons.check_circle, size: 22, color: CandyColors.gold),
                    ),
                ],
              ),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Avatar Frames Tab ──────────────────────────────────────────────────────

class _AvatarFramesTab extends ConsumerWidget {
  const _AvatarFramesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inv = ref.watch(avatarInventoryProvider);
    final notifier = ref.read(avatarInventoryProvider.notifier);
    final cosmetics = ref.watch(cosmeticsProvider);
    final frames = AvatarFrameCatalog.all
        .where((f) => f.id != 'none')
        .toList();

    final common =
        frames.where((f) => f.rarity == Rarity.common).toList();
    final rare =
        frames.where((f) => f.rarity == Rarity.rare).toList();
    final epic =
        frames.where((f) => f.rarity == Rarity.epic).toList();
    final legendary =
        frames.where((f) => f.rarity == Rarity.legendary).toList();
    final mythic =
        frames.where((f) => f.rarity == Rarity.mythic).toList();

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        _FrameSection(
          title: 'MARCOS DE AVATAR (COMUNES)',
          frames: common,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: 'MARCOS DE AVATAR (RAROS)',
          frames: rare,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: 'MARCOS DE AVATAR (ÉPICOS)',
          frames: epic,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: 'MARCOS DE AVATAR (LEGENDARIOS)',
          frames: legendary,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: 'MARCOS DE AVATAR (MÍTICOS)',
          frames: mythic,
          inv: inv,
          notifier: notifier,
        ),
        SliverToBoxAdapter(
          child: _SectionHeader(title: 'MARCOS DE TABLERO'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid(
            gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 1.1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final frame = cosmetics.availableFrames[index];
                final isSelected =
                    frame.id == cosmetics.selectedFrame.id;
                return _FrameCard(
                  frame: frame,
                  isSelected: isSelected,
                  onTap: () => ref
                      .read(cosmeticsProvider.notifier)
                      .selectFrame(frame.id),
                );
              },
              childCount: cosmetics.availableFrames.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _FrameSection extends StatelessWidget {
  final String title;
  final List<AvatarFrameDef> frames;
  final AvatarInventory inv;
  final AvatarInventoryNotifier notifier;

  const _FrameSection({
    required this.title,
    required this.frames,
    required this.inv,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    if (frames.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _SectionHeader(title: title)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 132,
              mainAxisExtent: 132,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final frame = frames[index];
                final owned = inv.ownsFrame(frame.id);
                return _CollectibleTile(
                  name: frame.name,
                  color: frame.rarity.color,
                  owned: owned,
                  selected: inv.selectedFrameId == frame.id,
                  onTap: owned ? () => notifier.selectFrame(frame.id) : null,
                  picture: PlayerProfileAvatar(
                    avatarId: null,
                    frameId: frame.id,
                    size: 56,
                    showGlow: false,
                    showBreathing: false,
                  ),
                );
              },
              childCount: frames.length,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Fondos Tab ──────────────────────────────────────────────────────────────

class _FondosTab extends ConsumerWidget {
  const _FondosTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(cosmeticInventoryProvider);
    final playerLevel = ref.watch(playerLevelProvider);
    final customization = ref.watch(customizationProvider);
    final catalog = BackgroundCatalog.all;

    final unlocked = catalog
        .where((bg) => inventory.isUnlocked(bg.id))
        .toList()
      ..sort((a, b) {
        if (inventory.equippedBackground == a.id) return -1;
        if (inventory.equippedBackground == b.id) return 1;
        return 0;
      });

    final locked = catalog
        .where((bg) => !inventory.isUnlocked(bg.id))
        .toList()
      ..sort((a, b) =>
          (a.unlockLevel ?? 999).compareTo(b.unlockLevel ?? 999));

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        if (unlocked.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(title: 'FONDOS DESBLOQUEADOS'),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final bg = unlocked[index];
                  final equipped =
                      inventory.equippedBackground == bg.id;
                  return _BackgroundCard(
                    background: bg,
                    unlocked: true,
                    equipped: equipped,
                    playerLevel: playerLevel.level,
                    onTap: equipped
                        ? null
                        : () => ref
                            .read(cosmeticInventoryProvider.notifier)
                            .equipBackground(bg.id),
                  );
                },
                childCount: unlocked.length,
              ),
            ),
          ),
        ],
        if (locked.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(title: 'FONDOS POR DESBLOQUEAR'),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(
                left: 16, right: 16, bottom: 24),
            sliver: SliverGrid(
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final bg = locked[index];
                  return _BackgroundCard(
                    background: bg,
                    unlocked: false,
                    equipped: false,
                    playerLevel: playerLevel.level,
                    onTap: () {
                      final msg = bg.unlockLevel != null
                          ? 'Se desbloquea en nivel ${bg.unlockLevel}'
                          : 'Próximamente disponible';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg,
                              textAlign: TextAlign.center),
                          behavior: SnackBarBehavior.floating,
                          duration: 2.seconds,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12)),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 80),
                        ),
                      );
                    },
                  );
                },
                childCount: locked.length,
              ),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: _SectionHeader(title: 'FONDOS GLOBALES'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid(
            gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final bg = GameBackgroundTheme.values[index];
                final selected = customization.background == bg;
                return _GlobalBgCard(
                    background: bg, selected: selected);
              },
              childCount: GameBackgroundTheme.values.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  static const _colors = [
    CandyColors.pink,
    CandyColors.blue,
    CandyColors.purple,
    CandyColors.orange,
    CandyColors.green,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: CandyBanner(title,
              color: _colors[title.length % _colors.length], fontSize: 14),
        ),
      ),
    );
  }
}

class _BackgroundCard extends StatelessWidget {
  final BackgroundCosmetic background;
  final bool unlocked;
  final bool equipped;
  final int playerLevel;
  final VoidCallback? onTap;

  const _BackgroundCard({
    required this.background,
    required this.unlocked,
    required this.equipped,
    required this.playerLevel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = equipped
        ? CandyColors.gold
        : unlocked
            ? _rarityColor(background.rarity).withValues(alpha: 0.4)
            : const Color(0xFF5B4BB7);
    final borderWidth = equipped ? 3.0 : unlocked ? 1.5 : 1.0;
    final tapEnabled = !equipped && onTap != null;
    final isLocked = !unlocked;

    return GestureDetector(
      onTap: tapEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: 200.ms,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ??
              const Color(0xFF2E2463),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: borderColor, width: borderWidth),
          boxShadow: equipped
              ? [
                  BoxShadow(
                      color: CandyColors.gold
                          .withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: 1)
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(background.assetPath,
                      fit: BoxFit.cover),
                  if (isLocked)
                    Container(
                      color: Colors.black54,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock,
                              color: Colors.white70, size: 28),
                          const SizedBox(height: 6),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Nivel ${background.unlockLevel ?? 1}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          if (_showProgress) ...[
                            const SizedBox(height: 6),
                            _progressBar(),
                          ],
                        ],
                      ),
                    ),
                  if (equipped)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: CandyColors.gold,
                          borderRadius: BorderRadius.circular(99),
                          boxShadow: [
                            BoxShadow(
                              color: CandyColors.gold
                                  .withValues(alpha: 0.6),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Text(
                          'ACTIVO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 8),
              color: Colors.black26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    background.name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    children: [
                      Text(
                        background.rarity.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: _rarityColor(background.rarity),
                        ),
                      ),
                      if (isLocked) ...[
                        const SizedBox(width: 6),
                        Text(
                          'TOCA PARA MÁS INFO',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _showProgress {
    if (unlocked) return false;
    final level = background.unlockLevel;
    if (level == null) return false;
    if (playerLevel >= level) return false;
    return playerLevel >= level - 3;
  }

  Widget _progressBar() {
    final level = background.unlockLevel!;
    final progress = playerLevel / level;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$playerLevel / $level',
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Color _rarityColor(Rarity rarity) => rarity.color;
}

// ── Temas Tab ────────────────────────────────────────────────────────────

class _TemasTab extends ConsumerWidget {
  const _TemasTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customization = ref.watch(customizationProvider);

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _SectionHeader(title: 'PALETAS DE COLOR'),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 1.3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final palette = AppPalette.all[index];
                final selected = customization.palette == palette;
                return _PaletteCard(
                    palette: palette, selected: selected);
              },
              childCount: AppPalette.all.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _FrameCard extends StatelessWidget {
  final FrameSkin frame;
  final bool isSelected;
  final VoidCallback onTap;

  const _FrameCard({
    required this.frame,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ??
              const Color(0xFF2E2463),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? CandyColors.gold
                : const Color(0xFF5B4BB7),
            width: isSelected ? 3 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: GemFrameStyle.of(frame.id) != null
                      ? GemFrame(
                          key: ValueKey(frame.id),
                          style: GemFrameStyle.of(frame.id)!,
                        )
                      : Image.asset(frame.framePath,
                          fit: BoxFit.contain),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 6),
              color: Colors.black26,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(frame.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                  if (frame.rarity != 'common')
                    Text(
                      frame.rarity.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        color: _frameRarityColor(frame.rarity),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _frameRarityColor(String rarity) {
    switch (rarity) {
      case 'rare':
        return const Color(0xFFD7B45A);
      case 'uncommon':
        return CandyColors.gold;
      default:
        return Colors.white70;
    }
  }
}

class _PaletteCard extends ConsumerWidget {
  final AppPalette palette;
  final bool selected;

  const _PaletteCard({required this.palette, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () =>
          ref.read(customizationProvider.notifier).setPalette(palette),
      child: AnimatedContainer(
        duration: 200.ms,
        decoration: BoxDecoration(
          color: Color.alphaBlend(
              palette.primary.withValues(alpha: 0.45), const Color(0xCC200A52)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? palette.accent
                : palette.primary.withValues(alpha: 0.2),
            width: selected ? 3 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: palette.glow.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2)
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Swatch(color: palette.primary),
                const SizedBox(width: 6),
                _Swatch(color: palette.secondary),
                const SizedBox(width: 6),
                _Swatch(color: palette.accent),
              ],
            ),
            const SizedBox(height: 12),
            Text(palette.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.white,
                )),
            if (selected) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                      color: palette.accent.withValues(alpha: 0.3)),
                ),
                child: Text('ACTIVA',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: palette.accent)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  const _Swatch({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
    );
  }
}

class _GlobalBgCard extends ConsumerWidget {
  final GameBackgroundTheme background;
  final bool selected;

  const _GlobalBgCard(
      {required this.background, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => ref
          .read(customizationProvider.notifier)
          .setBackground(background),
      child: AnimatedContainer(
        duration: 200.ms,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.white : Colors.white60,
            width: selected ? 3 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: Colors.white.withValues(alpha: 0.15),
                      blurRadius: 12,
                      spreadRadius: 2)
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: background.gradientColors,
                  ),
                ),
                child: selected
                    ? const Center(
                        child: Icon(Icons.check,
                            color: Colors.white, size: 32))
                    : null,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 8),
              color: Colors.black26,
              child: Text(
                background.label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
