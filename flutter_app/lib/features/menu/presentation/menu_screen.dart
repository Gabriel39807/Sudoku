import 'package:shared_preferences/shared_preferences.dart';
import '../../economy/application/quest_granter.dart';
import '../../progression/presentation/missions_screen.dart';
import 'package:flutter/material.dart';
import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/scaled_block.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../economy/application/wallet_provider.dart';
import '../../challenge/application/streak_provider.dart';
import '../../onboarding/application/onboarding_provider.dart';
import '../../campaign/application/campaign_provider.dart';
import '../../campaign/application/campaign_autosave_provider.dart';
import '../../campaign/domain/campaign_level.dart';
import '../../../ui/currency/currency_widget.dart';
import '../../../ui/currency/currency_type.dart';
import '../../../features/wheel/presentation/roulette_modal.dart';
import '../../challenge/presentation/streak_button.dart';
import '../../challenge/presentation/streak_hub_modal.dart';
import '../../challenge/presentation/trophy_modal.dart';
import '../../challenge/domain/trophy_collection.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';
import 'widgets/sunburst.dart';
import 'widgets/wheel_menu_button.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final onboarding = await ref.read(onboardingProvider.notifier).waitForLoad();
    if (!mounted) return;
    if (onboarding.isFirstLaunch) {
      context.pushReplacement('/intro');
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    final campaign = ref.watch(campaignProvider);
    final tutorialDone = onboarding.tutorialCompleted;
    final isNewUser = campaign.completedCount == 0 && !tutorialDone;

    final title = ScaledBlock(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _TitleSection(),
          const SizedBox(height: 16),
          _HeroContinueButton(isNewUser: isNewUser),
          if (tutorialDone) ...[
            const SizedBox(height: 14),
            _BigButton('JUGAR', CandyColors.pink, Icons.play_arrow_rounded,
                () => context.push('/difficulty')),
            const SizedBox(height: 10),
            _BigButton('DESAFÍO DIARIO', CandyColors.blue, Icons.today_rounded,
                () => context.push('/daily')),
            const SizedBox(height: 6),
            const _DailyTrophyCard(),
          ],
        ],
      ),
    );

    // Tablets get bigger buttons.
    final big = MediaQuery.sizeOf(context).shortestSide >= 600;
    final side = big ? 66.0 : 46.0;
    final star = side * 1.4;
    final progress = _progressShortcuts(context);
    final style = _styleShortcuts(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 6),
            const _EconomyHeader(),
            if (tutorialDone) ...[
              // An arc of shortcuts under the header: the ends hang higher.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < progress.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        left: big ? 20 : 9,
                        right: big ? 20 : 9,
                        top: (i == 0 || i == progress.length - 1) ? 0 : (big ? 16 : 8),
                      ),
                      child: _RailButton(shortcut: progress[i], size: side * 0.88),
                    ),
                ],
              ),
              ),
            ],
            Expanded(
              child: !tutorialDone
                  ? title
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: big ? 18 : 6, vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SideRail(side: side, children: [
                            _ShopButton(shortcut: style[0], size: star),
                            _RailButton(shortcut: style[1], size: side),
                          ]),
                          Expanded(child: title),
                          _SideRail(side: side, children: [
                            _RailButton(shortcut: style[2], size: side),
                            Sunburst(
                              size: star,
                              color: const Color(0x99FFD23F),
                              child: WheelMenuButton(
                                size: star,
                                onTap: () => showRouletteModal(context),
                              ),
                            ),
                          ]),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The shop, bigger than the rest, with rays and a shopping-bag badge.
class _ShopButton extends StatelessWidget {
  final _Shortcut shortcut;
  final double size;

  const _ShopButton({required this.shortcut, required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Sunburst(
          size: size,
          color: const Color(0x99FF7AC6),
          child: Tooltip(
            message: shortcut.tooltip,
            child: GestureDetector(
              onTap: shortcut.onTap,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.3),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF8FD0), CandyColors.pink, Color(0xFFC2186B)],
                  ),
                  border: Border.all(color: CandyColors.gold, width: 3.5),
                  boxShadow: const [BoxShadow(color: Color(0x80200A52), offset: Offset(0, 5))],
                ),
                child: Icon(Icons.storefront_rounded, size: size * 0.62, color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: BoxDecoration(
            color: CandyColors.gold,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              shortcut.label.toUpperCase(),
              style: const TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: candyTextShadow,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef _Shortcut = ({
  IconData icon,
  String tooltip,
  String label,
  Color color,
  VoidCallback onTap,
});

/// Top arc: what you play for.
List<_Shortcut> _progressShortcuts(BuildContext context) => [
      (
        icon: Icons.assignment,
        tooltip: 'Misiones',
        label: 'Misiones',
        color: CandyColors.orange,
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const MissionsScreen())),
      ),
      (
        icon: Icons.emoji_events,
        tooltip: 'Logros',
        label: 'Logros',
        color: const Color(0xFFE0A100),
        onTap: () => context.push('/achievements'),
      ),
      (
        icon: Icons.map,
        tooltip: 'Mundos',
        label: 'Mundos',
        color: CandyColors.pink,
        onTap: () => context.push('/campaign'),
      ),
      (
        icon: Icons.auto_stories,
        tooltip: 'Academia',
        label: 'Academia',
        color: CandyColors.green,
        onTap: () => context.push('/academy'),
      ),
      (
        icon: Icons.bar_chart,
        tooltip: 'Estadísticas',
        label: 'Datos',
        color: const Color(0xFF14B8A6),
        onTap: () => context.push('/stats'),
      ),
    ];

/// Sides: shop and style on the left, profile (and roulette) on the right.
List<_Shortcut> _styleShortcuts(BuildContext context) => [
      (
        icon: Icons.store,
        tooltip: 'Tienda',
        label: 'Tienda',
        color: CandyColors.pink,
        onTap: () => context.push('/shop'),
      ),
      (
        icon: Icons.palette,
        tooltip: 'Personalizar',
        label: 'Estilo',
        color: CandyColors.purple,
        onTap: () => context.push('/customization'),
      ),
      (
        icon: Icons.person,
        tooltip: 'Perfil',
        label: 'Perfil',
        color: CandyColors.blue,
        onTap: () => context.push('/profile'),
      ),
    ];

/// A column of buttons at one edge; shrinks as a whole on short screens.
class _SideRail extends StatelessWidget {
  final double side;
  final List<Widget> children;

  const _SideRail({required this.side, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: side * 1.45,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: side * 1.45,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final child in children)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  final _Shortcut shortcut;
  final double size;

  const _RailButton({required this.shortcut, required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CircleBtn(
          icon: shortcut.icon,
          tooltip: shortcut.tooltip,
          color: shortcut.color,
          size: size,
          onTap: shortcut.onTap,
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            shortcut.label,
            style: const TextStyle(
              fontFamily: CandyFonts.display,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: candyTextShadow,
            ),
          ),
        ),
      ],
    );
  }
}

/// Hero continue button with 3 states:
/// 1. Campaign autosave exists → Resume exact level
/// 2. Campaign progress exists → Continue next level
/// 3. New user → COMENZAR AVENTURA
class _HeroContinueButton extends ConsumerWidget {
  final bool isNewUser;
  const _HeroContinueButton({required this.isNewUser});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignProvider);
    final autosaveAsync = ref.watch(campaignAutosaveExistsProvider);

    if (isNewUser) {
      return _HeroButton(
        label: 'COMENZAR AVENTURA',
        subtitle: 'Campaña · Nivel 1',
        color: const Color(0xFF6C3FB5),
        glowColor: const Color(0xFF9C4DFF),
        icon: Icons.flag,
        onTap: () {
          final stage = CampaignStage.fromLevel(1);
          context.push('/campaign-game', extra: {'level': 1, 'variant': stage.variant.name});
        },
      );
    }

    // Check autosave first
    final hasAutosave = autosaveAsync.asData?.value ?? false;
    if (hasAutosave) {
      return _HeroButton(
        label: 'REANUDAR',
        subtitle: 'Nivel en progreso',
        color: Colors.amber.shade700,
        glowColor: Colors.amber,
        icon: Icons.play_circle_filled,
        onTap: () {
          // Will be restored by provider before navigation
          context.push('/campaign-game', extra: {'restore': true});
        },
      );
    }

    // Active run (level started but no save)
    if (campaign.hasActiveRun) {
      final stage = CampaignStage.fromLevel(campaign.activeRunLevel);
      return _HeroButton(
        label: 'CONTINUAR',
        subtitle: 'Nivel ${campaign.activeRunLevel}',
        color: Colors.amber.shade700,
        glowColor: Colors.amber,
        icon: Icons.play_circle_filled,
        onTap: () {
          context.push('/campaign-game',
              extra: {'level': campaign.activeRunLevel, 'variant': stage.variant.name});
        },
      );
    }

    // All available worlds finished: the next ones are coming soon
    if (campaign.reachedAvailableContent) {
      return _HeroButton(
        label: '🏆  CAMPAÑA AL DÍA',
        subtitle: 'Nuevos mundos · Próximamente',
        color: Colors.amber.shade700,
        glowColor: Colors.amber,
        icon: Icons.map,
        onTap: () => context.push('/campaign'),
      );
    }

    // Regular progress — next level
    final nextLevel = campaign.currentLevel;
    final stage = CampaignStage.fromLevel(nextLevel);
    final count = campaign.completedCount;
    final total = campaign.totalCount;
    return _HeroButton(
      label: 'CONTINUAR',
      subtitle: 'Nivel $nextLevel  ·  $count / $total completados',
      color: Colors.amber.shade700,
      glowColor: Colors.amber,
      icon: Icons.play_circle_filled,
      onTap: () {
        context.push('/campaign-game',
            extra: {'level': nextLevel, 'variant': stage.variant.name});
      },
    );
  }
}

class _HeroButton extends StatefulWidget {
  final String label;
  final String subtitle;
  final Color color;
  final Color glowColor;
  final IconData icon;
  final VoidCallback onTap;

  const _HeroButton({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.glowColor,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shineCtrl;

  @override
  void initState() {
    super.initState();
    _shineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(min: 0.3, max: 1.0);
  }

  @override
  void dispose() {
    _shineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 72,
      child: AnimatedBuilder(
        animation: _shineCtrl,
        builder: (context, child) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [CandyColors.lighten(widget.color), widget.color],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(color: CandyColors.darken(widget.color), offset: const Offset(0, 5)),
              BoxShadow(
                color: widget.glowColor.withValues(alpha: 0.5 * _shineCtrl.value),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Shine sweep
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.white.withValues(alpha: 0.15 * _shineCtrl.value),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                            begin: Alignment(-1.5 + 3 * _shineCtrl.value, 0),
                            end: Alignment(1.5 - 3 * _shineCtrl.value, 0),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(widget.icon, size: 28, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(widget.label,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                    color: Colors.white,
                                    shadows: candyTextShadow,
                                  ))),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(widget.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    shadows: candyTextShadow,
                                  ))),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(
      duration: 4000.ms,
      color: Colors.white12,
      delay: 1000.ms,
    );
  }
}

class _EconomyHeader extends ConsumerWidget {
  const _EconomyHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final streak = ref.watch(streakProvider);
    // The stored streak is stale after missed days: show the one the player has.
    final streakDays = ref.watch(effectiveDailyStreakProvider);
    final streakToday = streak.completedOn(ref.watch(streakClockProvider)());
    final avatarInv = ref.watch(avatarInventoryProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            // The wallet gives up room first on narrow phones.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    CurrencyWidget(type: CurrencyType.gems, amount: wallet.gems, size: 17, animated: false, onTap: () => context.push('/shop')),
                    const SizedBox(width: 8),
                    CurrencyWidget(type: CurrencyType.tokens, amount: wallet.tokens, size: 17, animated: false, onTap: () => context.push('/shop')),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _ProfileMedallion(
              avatarId: avatarInv.selectedAvatarId,
              frameId: avatarInv.selectedFrameId,
              onTap: () => context.push('/profile'),
            ),
            const SizedBox(width: 10),
            StreakButton(
              streak: streakDays,
              completedToday: streakToday,
              onTap: () => showStreakHub(context),
            ),
            const SizedBox(width: 10),
            _CircleBtn(
              icon: Icons.settings,
              tooltip: 'Ajustes',
              color: CandyColors.blue,
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The player's avatar as a medallion, with a badge that says it opens the
/// profile (a flame frame alone looked like a second streak button).
class _ProfileMedallion extends StatelessWidget {
  final String? avatarId;
  final String? frameId;
  final VoidCallback onTap;

  const _ProfileMedallion({
    required this.avatarId,
    required this.frameId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Mi perfil',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 62,
          height: 62,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7BE0FF), CandyColors.blue, CandyColors.purple],
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [BoxShadow(color: Color(0x80200A52), offset: Offset(0, 4))],
                ),
                child: IgnorePointer(
                  child: PlayerProfileAvatar(
                    avatarId: avatarId,
                    frameId: frameId,
                    size: 49,
                    showBreathing: true,
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CandyColors.green,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.person, size: 15, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  final double size;

  const _CircleBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = CandyColors.purple,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size),
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [CandyColors.lighten(color), color, CandyColors.darken(color, 0.25)],
            ),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(color: Color(0x66200A52), offset: Offset(0, 3))],
          ),
          child: Icon(icon, size: size * 0.48, color: Colors.white),
        ),
      ),
    );
  }
}

// ── Title Section ───────────────────────────────────────────────────────────

class _TitleSection extends ConsumerWidget {
  const _TitleSection();

  /// An easter egg: the title answers when it is tapped again and again.
  Future<void> _knock(WidgetRef ref) async {
    final prefs = await SharedPreferences.getInstance();
    final taps = (prefs.getInt(QuestGranter.titleTapsKey) ?? 0) + 1;
    await prefs.setInt(QuestGranter.titleTapsKey, taps);
    if (taps >= 7) await ref.read(questGranterProvider).sync();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _knock(ref),
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('SUDOKU',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: Colors.white,
                  shadows: candyTextShadow,
                ))
            .animate().fade(duration: 500.ms).scale(curve: Curves.easeOutBack),
        const SizedBox(height: 4),
        Text('Classic Journey',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  shadows: candyTextShadow,
                ))
            .animate().fade(delay: 200.ms).slideY(begin: 0.5),
      ],
    ),
    );
  }
}

// ── Daily Trophy Card ───────────────────────────────────────────────────────

class _DailyTrophyCard extends ConsumerWidget {
  const _DailyTrophyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<TrophyCollection>(
      future: TrophyCollection.load(),
      builder: (ctx, snapshot) {
        final collection = snapshot.data;
        if (collection == null) return const SizedBox.shrink();
        final now = DateTime.now();
        final total = collection.daysInMonth(now.year, now.month);
        final done = collection.countForMonth(now.year, now.month);
        final ratio = total > 0 ? done / total : 0.0;

        return InkWell(
          onTap: () => showTrophyModal(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 260,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: CandyColors.wellBottom,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CandyColors.gold, width: 2),
            ),
            child: Row(
              children: [
                const Icon(Icons.emoji_events, size: 18, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('TROFEOS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            color: Colors.amber.shade200,
                          )),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('$done / $total',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Big Buttons ──────────────────────────────────────────────────────────────

class _BigButton extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  final VoidCallback onPressed;
  const _BigButton(this.text, this.color, this.icon, this.onPressed);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: CandyButton(
        label: text,
        color: color,
        icon: icon,
        expand: true,
        height: 58,
        onPressed: onPressed,
      ),
    );
  }
}
