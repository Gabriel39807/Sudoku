import '../../economy/application/look_ownership_provider.dart';
import '../domain/collections.dart';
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
import '../../economy/domain/look_unlocks.dart';
import 'widgets/look_lock.dart';
import 'widgets/board_backdrop.dart';
import 'widgets/player_profile_avatar.dart';
import 'widgets/specials_button.dart';
import '../../../l10n/l10n.dart';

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

  /// Section and sub-section that [CustomizationScreen.initialTab] opens:
  /// avatars, avatar frames, board backgrounds or palettes.
  (int, int) get _entry => [(0, 0), (0, 1), (1, 1), (2, 1)][widget.initialTab.clamp(0, 3)];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: _entry.$1,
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

    // What is on show follows what is being dressed up.
    final preview = AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) => _tabController.index == 1
          ? _BoardPreview(key: ValueKey('board-preview'))
          : _AvatarPreviewWidget(
              key: ValueKey('avatar-preview'),
              avatarId: avatarInv.selectedAvatarId,
              frameId: avatarInv.selectedFrameId,
            ),
    );
    int opening(int section) => _entry.$1 == section ? _entry.$2 : 0;
    final catalogue = Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: _CandyTabs(controller: _tabController),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _Section(initial: opening(0), slots: [SpecialSlot.avatar, SpecialSlot.avatarFrame], parts: [
                ( context.l10n.cosmeticsAvatares, _AvatarsTab()),
                ( context.l10n.cosmeticsMarcos, _AvatarFramesTab()),
              ]),
              _Section(initial: opening(1), slots: [SpecialSlot.boardFrame, SpecialSlot.background], parts: [
                ( context.l10n.cosmeticsMarcos, _BoardFrames()),
                ( context.l10n.cosmeticsFondos, _FondosTab()),
              ]),
              _Section(initial: opening(2), slots: [SpecialSlot.sky, SpecialSlot.palette], parts: [
                ( context.l10n.cosmeticsPantalla, _PantallaTab()),
                ( context.l10n.cosmeticsPaletas, _TemasTab()),
              ]),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(context.l10n.cosmeticsPersonalizar, color: CandyColors.purple, fontSize: 18)),
        centerTitle: true,
      ),
      body: CandySheet(
        colors: [Color(0xFF12849B), Color(0xFF4F46B5), Color(0xFFB53C7C)],
        child: SafeArea(
          child: LayoutBuilder(
            // Side by side only when wide; upright the pieces need the whole width.
            builder: (context, box) => box.maxWidth >= 640 && box.maxWidth > box.maxHeight
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 260,
                        child: Padding(padding: EdgeInsets.all(10), child: preview),
                      ),
                      Expanded(child: catalogue),
                    ],
                  )
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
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

/// The three sections as big pills, each with its own color.
class _CandyTabs extends StatelessWidget {
  final TabController controller;
  _CandyTabs({required this.controller});

  static List<(String, IconData, Color)> get _tabs => [
    ( currentL10n.menuPerfil, Icons.face, CandyColors.pink),
    ( currentL10n.cosmeticsTablero, Icons.grid_on, CandyColors.orange),
    ( currentL10n.menuEstilo, Icons.palette, CandyColors.blue),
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
                padding: EdgeInsets.symmetric(horizontal: 3),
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
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 6),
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
                style: TextStyle(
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

// ── Section ─────────────────────────────────────────────────────────────────

/// One of the big sections, split in two halves.
class _Section extends StatefulWidget {
  final List<(String, Widget)> parts;
  final int initial;
  final List<SpecialSlot> slots;

  _Section({required this.parts, required this.slots, required this.initial});

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late int _index = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Container(
            margin: EdgeInsets.fromLTRB(16, 6, 16, 2),
            padding: EdgeInsets.all(3),
            decoration: BoxDecoration(color: Color(0x55000000), borderRadius: BorderRadius.circular(99)),
            child: Row(
              children: [
                for (var i = 0; i < widget.parts.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _index = i),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: _index == i ? Colors.white : null,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          widget.parts[i].$1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _index == i ? Color(0xFF3A1078) : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SpecialsButton(widget.slots[_index]),
          Expanded(child: KeyedSubtree(key: ValueKey(_index), child: widget.parts[_index].$2)),
        ],
      );
}

// ── Board Preview ───────────────────────────────────────────────────────────

/// A small board wearing the chosen frame and background.
class _BoardPreview extends ConsumerWidget {
  _BoardPreview({super.key});

  static const _digits = {0: '5', 4: '7', 11: '9', 20: '8', 24: '6', 31: '2', 40: '3', 49: '1', 60: '4', 70: '5', 80: '9'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = ref.watch(cosmeticsProvider).selectedFrame;
    final style = GemFrameStyle.of(frame.id) ?? GemFrameStyle.all.first;
    final background = BackgroundCatalog.byId(ref.watch(cosmeticInventoryProvider).equippedBackground ?? '');

    return CandyPanel(
      accent: style.rarity.color,
      padding: EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, box) {
          final stacked = box.maxWidth < 300;
          final side = stacked ? box.maxWidth - 20 : 118.0;
          final board = SizedBox.square(
            dimension: side,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                GemFrame(key: ValueKey(style.id), style: style),
                Padding(
                  padding: EdgeInsets.all(side * GemFrameStyle.inset),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (background != null) BoardBackdrop(key: ValueKey(background.id), background: background),
                      GridView.count(
                        crossAxisCount: 9,
                        padding: EdgeInsets.zero,
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          for (var i = 0; i < 81; i++)
                            DecoratedBox(
                              decoration: BoxDecoration(border: Border.all(color: Colors.white24, width: 0.5)),
                              child: _digits.containsKey(i)
                                  ? FittedBox(
                                      child: Text(_digits[i]!,
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          final names = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Text(style.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: CandyFonts.display, fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              SizedBox(height: 4),
              _Pill(text: style.rarity.label, color: style.rarity.color),
            ],
          );
          return stacked
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: box.maxWidth,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Padding(padding: EdgeInsets.all(8), child: board),
                      SizedBox(height: 8),
                      names,
                    ]),
                  ),
                )
              : Row(children: [
                  Padding(padding: EdgeInsets.all(4), child: board),
                  SizedBox(width: 18),
                  Expanded(child: names),
                ]);
        },
      ),
    );
  }
}

// ── Avatar Preview ──────────────────────────────────────────────────────────

class _AvatarPreviewWidget extends StatelessWidget {
  final String? avatarId;
  final String? frameId;

  _AvatarPreviewWidget({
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
      padding: EdgeInsets.all(12),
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
          // Room around it for the decorations of the frame.
          final framed = Padding(padding: EdgeInsets.all(stacked ? 24 : 12), child: picture);
          final names = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              if (avatar != null)
                Text(
                  avatar.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
                  padding: EdgeInsets.only(top: 6),
                  child: _Pill(text: frame.name, color: frame.rarity.color),
                ),
            ],
          );
          return stacked
              // A short side column (phone on its side) shrinks the preview.
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: box.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [framed, SizedBox(height: 10), names],
                    ),
                  ),
                )
              : Row(
                  children: [
                    framed,
                    SizedBox(width: 18),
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
  _Pill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: CandyColors.darken(color, 0.25),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CandyColors.lighten(color, 0.3), width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

// ── Avatars Tab ─────────────────────────────────────────────────────────────

class _AvatarsTab extends ConsumerStatefulWidget {
  _AvatarsTab();

  @override
  ConsumerState<_AvatarsTab> createState() => _AvatarsTabState();
}

class _AvatarsTabState extends ConsumerState<_AvatarsTab> {
  static List<(String, AvatarKind?)> get _filters => <(String, AvatarKind?)>[
    ( currentL10n.cosmeticsTodos, null),
    ( currentL10n.cosmeticsPersonajes, AvatarKind.character),
    ( currentL10n.cosmeticsPaisajes, AvatarKind.landscape),
    ( currentL10n.cosmeticsComida, AvatarKind.food),
    ( currentL10n.cosmeticsObjetos, AvatarKind.thing),
  ];

  /// Kind on show, or null for the whole collection.
  AvatarKind? _kind;

  @override
  Widget build(BuildContext context) {
    final inv = ref.watch(avatarInventoryProvider);
    final notifier = ref.read(avatarInventoryProvider.notifier);
    final catalog = AvatarCatalog.all
        .where((a) => (_kind == null || a.kind == _kind) && inWardrobe(a.id, owned: inv.ownsAvatar(a.id)))
        .toList();

    final common =
        catalog.where((a) => a.rarity == Rarity.common).toList();
    final rare = catalog.where((a) => a.rarity == Rarity.rare).toList();
    final epic = catalog.where((a) => a.rarity == Rarity.epic).toList();
    final legendary =
        catalog.where((a) => a.rarity == Rarity.legendary).toList();
    final mythic =
        catalog.where((a) => a.rarity == Rarity.mythic).toList();

    return CustomScrollView(
      physics: ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, kind) in _filters)
                  _FilterChip(label: label, active: _kind == kind, onTap: () => setState(() => _kind = kind)),
              ],
            ),
          ),
        ),
        _AvatarSection(
          title: context.l10n.cosmeticsComunes,
          avatars: common,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: context.l10n.cosmeticsRaros,
          avatars: rare,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: context.l10n.cosmeticsEpicos,
          avatars: epic,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: context.l10n.cosmeticsLegendarios,
          avatars: legendary,
          inv: inv,
          notifier: notifier,
        ),
        _AvatarSection(
          title: context.l10n.cosmeticsMiticos,
          avatars: mythic,
          inv: inv,
          notifier: notifier,
        ),
        SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// A pill that narrows a collection.
class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  _FilterChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: active ? CandyColors.pink : Color(0x66000000),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: active ? Colors.white : Colors.white30, width: active ? 2 : 1),
          ),
          child: Text(label, style: TextStyle(fontFamily: CandyFonts.display, fontSize: 13, color: Colors.white)),
        ),
      );
}

class _AvatarSection extends StatelessWidget {
  final String title;
  final List<AvatarDef> avatars;
  final AvatarInventory inv;
  final AvatarInventoryNotifier notifier;

  _AvatarSection({
    required this.title,
    required this.avatars,
    required this.inv,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    if (avatars.isEmpty) {
      return SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _SectionHeader(title: title)),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 132,
              mainAxisExtent: 132,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final avatar = avatars[index];
                final owned = inv.ownsAvatar(avatar.id);
                return LookLock(
                  kind: LookKind.avatar,
                  id: avatar.id,
                  owned: owned,
                  onBought: () async {
                    await notifier.unlockAvatar(avatar.id);
                    await notifier.selectAvatar(avatar.id);
                  },
                  child: _CollectibleTile(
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
                ));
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

  _CollectibleTile({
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
        padding: EdgeInsets.all(6),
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
                  if (!owned) Icon(Icons.lock, size: 28, color: Colors.white),
                  if (selected)
                    Align(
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
              style: TextStyle(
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

class _AvatarFramesTab extends ConsumerStatefulWidget {
  _AvatarFramesTab();

  @override
  ConsumerState<_AvatarFramesTab> createState() => _AvatarFramesTabState();
}

class _AvatarFramesTabState extends ConsumerState<_AvatarFramesTab> {
  static final _filters = <(String, bool Function(AvatarFrameDef))>[
    ( currentL10n.cosmeticsTodos, (_) => true),
    ( currentL10n.cosmeticsAnimados, (f) => f.isAnimated),
    ( currentL10n.cosmeticsColores, (f) => f.style.group == FrameGroup.colors),
    ( currentL10n.cosmeticsNaturaleza, (f) => f.style.group == FrameGroup.nature),
    ( currentL10n.cosmeticsElementos, (f) => f.style.group == FrameGroup.elements),
    ( currentL10n.cosmeticsFantasia, (f) => f.style.group == FrameGroup.fantasy),
    ( currentL10n.cosmeticsDiversion, (f) => f.style.group == FrameGroup.fun),
  ];

  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final inv = ref.watch(avatarInventoryProvider);
    final notifier = ref.read(avatarInventoryProvider.notifier);
    final frames = AvatarFrameCatalog.all
        .where((f) => f.id != 'none' && _filters[_filter].$2(f) && inWardrobe(f.id, owned: inv.ownsFrame(f.id)))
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
      physics: ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _filters.length; i++)
                  _FilterChip(label: _filters[i].$1, active: _filter == i, onTap: () => setState(() => _filter = i)),
              ],
            ),
          ),
        ),
        _FrameSection(
          title: context.l10n.cosmeticsComunes,
          frames: common,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: context.l10n.cosmeticsRaros,
          frames: rare,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: context.l10n.cosmeticsEpicos,
          frames: epic,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: context.l10n.cosmeticsLegendarios,
          frames: legendary,
          inv: inv,
          notifier: notifier,
        ),
        _FrameSection(
          title: context.l10n.cosmeticsMiticos,
          frames: mythic,
          inv: inv,
          notifier: notifier,
        ),
        SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// The collection of board frames, filtered by theme.
class _BoardFrames extends ConsumerStatefulWidget {
  _BoardFrames();

  @override
  ConsumerState<_BoardFrames> createState() => _BoardFramesState();
}

class _BoardFramesState extends ConsumerState<_BoardFrames> {
  static final _filters = <(String, bool Function(GemFrameStyle))>[
    ( currentL10n.cosmeticsTodos, (_) => true),
    ( currentL10n.cosmeticsCristal, (f) => f.group == BoardFrameGroup.crystal),
    ( currentL10n.cosmeticsAnimados, (f) => f.moving),
    ( currentL10n.cosmeticsColores, (f) => f.group == BoardFrameGroup.colors),
    ( currentL10n.cosmeticsNaturaleza, (f) => f.group == BoardFrameGroup.nature),
    ( currentL10n.cosmeticsElementos, (f) => f.group == BoardFrameGroup.elements),
    ( currentL10n.cosmeticsFantasia, (f) => f.group == BoardFrameGroup.fantasy),
    ( currentL10n.cosmeticsDiversion, (f) => f.group == BoardFrameGroup.fun),
  ];

  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final cosmetics = ref.watch(cosmeticsProvider);
    final frames = cosmetics.availableFrames.where((skin) {
      final style = GemFrameStyle.of(skin.id);
      return style != null &&
          !skin.id.startsWith('sp_') &&
          _filters[_filter].$2(style) &&
          inWardrobe(skin.id, owned: ref.watch(lookOwnershipProvider).owns(LookKind.boardFrame, skin.id));
    }).toList();

    return CustomScrollView(
      physics: ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _filters.length; i++)
                  _FilterChip(label: _filters[i].$1, active: _filter == i, onTap: () => setState(() => _filter = i)),
              ],
            ),
          ),
        ),
        for (final (title, rarity) in [
          ( context.l10n.cosmeticsComunes, Rarity.common),
          ( context.l10n.cosmeticsRaros, Rarity.rare),
          ( context.l10n.cosmeticsEpicos, Rarity.epic),
          ( context.l10n.cosmeticsLegendarios, Rarity.legendary),
          ( context.l10n.cosmeticsMiticos, Rarity.mythic),
        ])
          ..._group(title, [for (final f in frames) if (f.rarity == rarity.name) f], cosmetics.selectedFrame.id),
        SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  List<Widget> _group(String title, List<FrameSkin> frames, String selected) => [
        if (frames.isNotEmpty) ...[
          SliverToBoxAdapter(child: _SectionHeader(title: title)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 0.9,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final frame = frames[index];
                  void wear() => ref.read(cosmeticsProvider.notifier).selectFrame(frame.id);
                  return LookLock(
                    kind: LookKind.boardFrame,
                    id: frame.id,
                    onBought: wear,
                    child: _FrameCard(frame: frame, isSelected: frame.id == selected, onTap: wear),
                  );
                },
                childCount: frames.length,
              ),
            ),
          ),
        ],
      ];
}

class _FrameSection extends StatelessWidget {
  final String title;
  final List<AvatarFrameDef> frames;
  final AvatarInventory inv;
  final AvatarInventoryNotifier notifier;

  _FrameSection({
    required this.title,
    required this.frames,
    required this.inv,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    if (frames.isEmpty) {
      return SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _SectionHeader(title: title)),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 132,
              mainAxisExtent: 132,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final frame = frames[index];
                final owned = inv.ownsFrame(frame.id);
                return LookLock(
                  kind: LookKind.avatarFrame,
                  id: frame.id,
                  owned: owned,
                  onBought: () async {
                    await notifier.unlockFrame(frame.id);
                    await notifier.selectFrame(frame.id);
                  },
                  child: _CollectibleTile(
                  name: frame.name,
                  color: frame.rarity.color,
                  owned: owned,
                  selected: inv.selectedFrameId == frame.id,
                  onTap: owned ? () => notifier.selectFrame(frame.id) : null,
                  // Room around it for flames, wings and the like.
                  picture: Padding(
                    padding: EdgeInsets.all(10),
                    child: PlayerProfileAvatar(
                      avatarId: null,
                      frameId: frame.id,
                      size: 56,
                      showGlow: false,
                      showBreathing: false,
                    ),
                  ),
                ));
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

class _FondosTab extends ConsumerStatefulWidget {
  _FondosTab();

  @override
  ConsumerState<_FondosTab> createState() => _FondosTabState();
}

class _FondosTabState extends ConsumerState<_FondosTab> {
  static List<String> get _filters => [ currentL10n.cosmeticsTodos,  currentL10n.cosmeticsAnimados,  currentL10n.cosmeticsMios];

  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(cosmeticInventoryProvider);
    final notifier = ref.read(cosmeticInventoryProvider.notifier);
    final playerLevel = ref.watch(playerLevelProvider).level;
    final shown = BackgroundCatalog.all
        .where((b) => inWardrobe(b.id, owned: inventory.isUnlocked(b.id)))
        .where((b) => switch (_filter) { 1 => b.motion != null, 2 => inventory.isUnlocked(b.id), _ => true })
        .toList();
    final off = inventory.equippedBackground == null;

    void tap(BackgroundCosmetic bg) {
      if (!inventory.isUnlocked(bg.id)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.cosmeticsSeDesbloqueaEnNivel(bg.unlockLevel!), textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          duration: 2.seconds,
        ));
        return;
      }
      // Tapping the one in use takes it off.
      inventory.equippedBackground == bg.id ? notifier.unequipBackground() : notifier.equipBackground(bg.id);
    }

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _filters.length; i++)
                  _FilterChip(label: _filters[i], active: _filter == i, onTap: () => setState(() => _filter = i)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: GestureDetector(
              onTap: notifier.unequipBackground,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Color(0x66000000),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: off ? CandyColors.gold : Colors.white30, width: off ? 3 : 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(off ? Icons.check_circle : Icons.hide_image_outlined,
                        size: 20, color: off ? CandyColors.gold : Colors.white),
                    SizedBox(width: 8),
                    Text(context.l10n.cosmeticsSinFondo,
                        style: TextStyle(fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
        for (final (title, rarity) in [
          ( context.l10n.cosmeticsComunes, Rarity.common),
          ( context.l10n.cosmeticsRaros, Rarity.rare),
          ( context.l10n.cosmeticsEpicos, Rarity.epic),
          ( context.l10n.cosmeticsLegendarios, Rarity.legendary),
          ( context.l10n.cosmeticsMiticos, Rarity.mythic),
        ])
          if (shown.any((b) => b.rarity == rarity)) ...[
            SliverToBoxAdapter(child: _SectionHeader(title: title)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.extent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  for (final bg in shown.where((b) => b.rarity == rarity))
                    LookLock(
                      kind: LookKind.background,
                      id: bg.id,
                      // Specials are not listed, free ones are always there.
                      owned: inventory.isUnlocked(bg.id) || LookUnlocks.of(LookKind.background, bg.id).free,
                      onBought: () async {
                        await notifier.unlockBackground(bg.id);
                        await notifier.equipBackground(bg.id);
                      },
                      child: _BackgroundCard(
                        background: bg,
                        unlocked: inventory.isUnlocked(bg.id),
                        equipped: inventory.equippedBackground == bg.id,
                        playerLevel: playerLevel,
                        onTap: () => tap(bg),
                      ),
                    ),
                ],
              ),
            ),
          ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// The skies behind the menus.
class _PantallaTab extends ConsumerWidget {
  const _PantallaTab();

  static final _skies = [
    for (final sky in GameBackgroundTheme.values)
      if (!sky.id.startsWith('sp_')) sky,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customization = ref.watch(customizationProvider);
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _SectionHeader(title: context.l10n.cosmeticsFondosDePantalla),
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
                final bg = _skies[index];
                final selected = customization.background == bg;
                return LookLock(
                  kind: LookKind.sky,
                  id: bg.id,
                  onBought: () => ref.read(customizationProvider.notifier).setBackground(bg),
                  child: _GlobalBgCard(
                    background: bg, selected: selected),
                );
              },
              childCount: _skies.length,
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
    final tapEnabled = onTap != null;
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
                  if (background.motion != null)
                    const Positioned(
                        left: 8, top: 8, child: Icon(Icons.auto_awesome, size: 18, color: Colors.white)),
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
                              LookUnlocks.of(LookKind.background, background.id).label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          if (_showProgress && LookUnlocks.of(LookKind.background, background.id).level != null) ...[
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
                        child: Text(context.l10n.cosmeticsActivo,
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
                        Text(context.l10n.cosmeticsTocaParaMasInfo,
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
          child: _SectionHeader(title: context.l10n.cosmeticsPaletasDeColor),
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
                return LookLock(
                  kind: LookKind.palette,
                  id: '$index',
                  onBought: () => ref.read(customizationProvider.notifier).setPalette(palette),
                  child: _PaletteCard(palette: palette, selected: selected),
                );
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
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GemFrame(
                    key: ValueKey(frame.id),
                    style: GemFrameStyle.of(frame.id)!,
                  ),
                ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 6),
              color: Colors.black26,
              child: Column(
                children: [
                  Text(frame.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(Rarity.fromName(frame.rarity).label,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: CandyColors.lighten(Rarity.fromName(frame.rarity).color, 0.25))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
                child: Text(context.l10n.cosmeticsActiva,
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
