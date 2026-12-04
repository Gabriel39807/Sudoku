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

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 8),
              const _EconomyHeader(),
              if (tutorialDone) ...[
                const SizedBox(height: 4),
                const _CircularNav(),
              ],
              Expanded(
                child: ScaledBlock(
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
                        const SizedBox(height: 10),
                        CandyButton(
                          label: 'LUCKY WHEEL',
                          icon: Icons.casino_rounded,
                          color: CandyColors.purple,
                          height: 44,
                          fontSize: 14,
                          onPressed: () => showRouletteModal(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
                        const SizedBox(width: 14),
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
        height: 56,
        child: Row(
          children: [
            CurrencyWidget(type: CurrencyType.gems, amount: wallet.gems, size: 17, animated: false, onTap: () => context.push('/shop')),
            const SizedBox(width: 8),
            CurrencyWidget(type: CurrencyType.tokens, amount: wallet.tokens, size: 17, animated: false, onTap: () => context.push('/shop')),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [CandyColors.gold, CandyColors.pink],
                ),
              ),
              child: PlayerProfileAvatar(
                avatarId: avatarInv.selectedAvatarId,
                frameId: avatarInv.selectedFrameId,
                size: 36,
                onTap: () => context.push('/profile'),
                showBreathing: true,
              ),
            ),
            const SizedBox(width: 8),
            StreakButton(
              streak: streakDays,
              completedToday: streakToday,
              onTap: () => showStreakHub(context),
            ),
            const SizedBox(width: 8),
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

// ── Circular Navigation ─────────────────────────────────────────────────────

class _CircularNav extends StatelessWidget {
  const _CircularNav();

  @override
  Widget build(BuildContext context) {
    final shortcuts = <(IconData, String, String, Color, VoidCallback)>[
      (Icons.assignment, 'Misiones', 'Misiones', CandyColors.orange, () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MissionsScreen()))),
      (Icons.emoji_events, 'Logros', 'Logros', const Color(0xFFE0A100), () => context.push('/achievements')),
      (Icons.person, 'Perfil', 'Perfil', CandyColors.blue, () => context.push('/profile')),
      (Icons.store, 'Tienda', 'Tienda', CandyColors.pink, () => context.push('/shop')),
      (Icons.palette, 'Personalizar', 'Estilo', CandyColors.purple, () => context.push('/customization')),
      (Icons.auto_stories, 'Academia', 'Academia', CandyColors.green, () => context.push('/academy')),
      (Icons.bar_chart, 'Estadísticas', 'Datos', const Color(0xFF14B8A6), () => context.push('/stats')),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Row(
          children: [
            for (final (icon, tooltip, label, color, onTap) in shortcuts)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _CircleBtn(icon: icon, tooltip: tooltip, color: color, onTap: onTap),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          shadows: candyTextShadow,
                        ),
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
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _CircleBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = CandyColors.purple,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          width: 46, height: 46,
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
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

// ── Title Section ───────────────────────────────────────────────────────────

class _TitleSection extends StatelessWidget {
  const _TitleSection();

  @override
  Widget build(BuildContext context) {
    return Column(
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
