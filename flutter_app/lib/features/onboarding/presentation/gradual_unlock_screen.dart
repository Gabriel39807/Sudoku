import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../application/onboarding_provider.dart';
import '../domain/tutorial_prizes.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/domain/avatar_frame_def.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';
import '../../economy/application/wallet_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/candy_kitty.dart';
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';

class GradualUnlockScreen extends ConsumerStatefulWidget {
  const GradualUnlockScreen({super.key});

  @override
  ConsumerState<GradualUnlockScreen> createState() => _GradualUnlockScreenState();
}

class _GradualUnlockScreenState extends ConsumerState<GradualUnlockScreen> {
  int _step = 0;
  final _confetti = ConfettiController(duration: const Duration(seconds: 2));

  List<_UnlockItem> get _steps => [
    _UnlockItem(
      icon: Icons.star,
      color: CandyColors.orange,
      label: currentL10n.onboardingNuevosDesafiosDesbloqueados,
      desc:  currentL10n.onboardingHasCompletadoElTutorial,
    ),
    _UnlockItem(
      icon: Icons.calendar_today,
      color: CandyColors.green,
      label: currentL10n.onboardingDesafioDiario,
      desc:  currentL10n.onboardingUnRetoNuevoCada,
    ),
    _UnlockItem(
      icon: Icons.store,
      color: CandyColors.pink,
      label: currentL10n.menuTienda,
      desc:  currentL10n.onboardingConsigueCosmeticosYVentajas,
    ),
    _UnlockItem(
      icon: Icons.palette,
      color: CandyColors.blue,
      label: currentL10n.onboardingPersonalizacion,
      desc:  currentL10n.onboardingHazElJuegoTuyo,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startUnlocks();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _startUnlocks() async {
    await Future.delayed(800.ms);
    for (var i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() => _step = i + 1);
      if (i == 0) {
        // Unlock daily
        ref.read(onboardingProvider.notifier).unlockDaily();
      } else if (i == 1) {
        ref.read(onboardingProvider.notifier).unlockShop();
      } else if (i == 2) {
        ref.read(onboardingProvider.notifier).unlockCustomization();
      }
      await Future.delayed(1200.ms);
    }
    // Left early: nothing is paid and level 5 offers this again.
    if (!mounted) return;
    // Read up front so leaving now cannot cut the payment in half.
    final wallet = ref.read(walletProvider.notifier);
    final cosmetics = ref.read(cosmeticInventoryProvider.notifier);
    final avatars = ref.read(avatarInventoryProvider.notifier);
    final onboarding = ref.read(onboardingProvider.notifier);
    await wallet.addGems(TutorialPrizes.gems);
    await wallet.addTokens(TutorialPrizes.tokens);
    await cosmetics.unlockBackground(TutorialPrizes.backgroundId);
    await avatars.unlockFrame(TutorialPrizes.frameId);
    await onboarding.completeTutorial();
    await onboarding.claimRewards();
    if (!mounted) return;
    setState(() => _step = _steps.length + 1);
    _confetti.play();
  }

  @override
  Widget build(BuildContext context) {
    final done = _step > _steps.length;
    return Scaffold(
      body: CandyBackdrop(
        color: done ? CandyColors.pink : CandyColors.purple,
        child: Stack(
          children: [
            Positioned.fill(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, box) => _buildLayout(context, box, done),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirection: math.pi / 2,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.05,
                numberOfParticles: 14,
                gravity: 0.25,
                colors: const [CandyColors.gold, CandyColors.pink, CandyColors.blue, CandyColors.green],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Everything centred as one block; wide screens put Gomi beside the cards.
  Widget _buildLayout(BuildContext context, BoxConstraints box, bool done) {
    final wide = box.maxWidth > box.maxHeight;
    final column = math.min(wide ? box.maxWidth / 2 - 48 : box.maxWidth - 40, 400.0);
    final kitty = wide ? math.min(box.maxHeight * 0.26, 210.0) : math.min(box.maxHeight * 0.18, 180.0);

    final hero = SizedBox(
      width: column,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CandyKitty(mood: done ? KittyMood.cheer : KittyMood.happy, size: kitty),
          const SizedBox(height: 8),
          _buildTitle(context, done),
        ],
      ),
    );
    final body = SizedBox(
      width: column,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            _buildPrizes(context, column),
            const SizedBox(height: 18),
            CandyButton(
              label: context.l10n.onboardingIrAlInicio,
              height: 60,
              fontSize: 20,
              expand: true,
              onPressed: () => context.go('/'),
            ),
          ] else
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _FeatureCard(key: Key('feature-$i'), item: _steps[i + 1], open: _step >= i + 2),
            ],
        ],
      ),
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: wide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [hero, const SizedBox(width: 32), body],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [hero, const SizedBox(height: 14), body],
              ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context, bool done) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: CandyBanner(
            done ? context.l10n.onboardingTutorialCompletado : _steps.first.label,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          done ? context.l10n.onboardingHasGanado : _steps.first.desc,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            shadows: candyTextShadow,
          ),
        ),
      ],
    );
  }

  Widget _buildPrizes(BuildContext context, double width) {
    const gap = 12.0;
    final side = (width - gap) / 2;
    final background = BackgroundCatalog.byId(TutorialPrizes.backgroundId)!;
    final frame = AvatarFrameCatalog.byId(TutorialPrizes.frameId)!;
    final prizes = [
      (
        'gems',
        _medal(CurrencyAssets.iconFor(CurrencyType.gems), CandyColors.darken(CandyColors.pink, 0.1), 54),
        CandyColors.pink,
        context.l10n.onboardingT100Gemas,
      ),
      (
        'tokens',
        _medal(CurrencyAssets.iconFor(CurrencyType.tokens), CandyColors.darken(CandyColors.blue, 0.1), 54),
        CandyColors.blue,
        context.l10n.onboardingT25Fichas,
      ),
      (
        'background',
        // The picture the player gets, not an icon of "a background".
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            image: DecorationImage(image: AssetImage(background.assetPath), fit: BoxFit.cover),
          ),
        ),
        CandyColors.purple,
        '${context.l10n.economyFondo}: ${background.name}',
      ),
      (
        'frame',
        SizedBox(
          width: 54,
          height: 54,
          child: FittedBox(
            child: PlayerProfileAvatar(frameId: frame.id, size: 54, showGlow: false, showBreathing: false),
          ),
        ),
        CandyColors.orange,
        '${context.l10n.economyMarco}: ${frame.name}',
      ),
    ];

    Widget card(int i) {
      final (id, picture, color, label) = prizes[i];
      return SizedBox(
        key: Key('prize-$id'),
        width: side,
        height: 118,
        child: _PrizeCard(picture: picture, color: color, label: label)
            .animate()
            .scale(delay: (140 * i).ms, duration: 400.ms, begin: const Offset(0, 0), curve: Curves.easeOutBack),
      );
    }

    Widget row(int first) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [card(first), const SizedBox(width: gap), card(first + 1)],
        );

    return Column(mainAxisSize: MainAxisSize.min, children: [row(0), const SizedBox(height: gap), row(2)]);
  }
}

class _UnlockItem {
  final IconData icon;
  final String label;
  final String desc;
  final Color color;
  const _UnlockItem({
    required this.color,
    required this.icon,
    required this.label,
    required this.desc,
  });
}

BoxDecoration _candyTile(Color color) => BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [CandyColors.lighten(color, 0.15), CandyColors.darken(color, 0.25)],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 2),
      boxShadow: [BoxShadow(color: CandyColors.darken(color, 0.55), offset: const Offset(0, 5))],
    );

Widget _medal(IconData icon, Color color, double size) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: Icon(icon, size: size * 0.6, color: color),
    );

/// A feature of the game: behind a padlock until its turn comes.
class _FeatureCard extends StatelessWidget {
  final _UnlockItem item;
  final bool open;
  const _FeatureCard({super.key, required this.item, required this.open});

  @override
  Widget build(BuildContext context) {
    final color = open ? item.color : CandyColors.darken(CandyColors.disabled, 0.35);
    final card = Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _candyTile(color),
      child: Row(
        children: [
          _medal(open ? item.icon : Icons.lock_rounded, CandyColors.darken(color, 0.15), 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        shadows: candyTextShadow)),
                Text(item.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, height: 1.2, color: Colors.white)),
              ],
            ),
          ),
          if (open) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 26),
        ],
      ),
    );
    if (!open) return card;
    return card.animate().scale(duration: 450.ms, begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack);
  }
}

/// One prize of the tutorial.
class _PrizeCard extends StatelessWidget {
  final Widget picture;
  final Color color;
  final String label;
  const _PrizeCard({required this.picture, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      decoration: _candyTile(color),
      child: Column(
        children: [
          picture,
          Expanded(
            child: Center(
              child: Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 14,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      shadows: candyTextShadow)),
            ),
          ),
        ],
      ),
    );
  }
}
