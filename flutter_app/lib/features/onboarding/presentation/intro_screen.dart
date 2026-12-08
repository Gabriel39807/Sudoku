import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../campaign/domain/campaign_level.dart';
import '../application/onboarding_provider.dart';
import '../../../shared/widgets/candy.dart';
import '../../campaign/presentation/widgets/level_complete/stars_row.dart';
import '../../../l10n/l10n.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  /// What the journey promises, one idea per card.
  static List<(String, IconData, Color)> get _steps => [
    ( currentL10n.onboardingSudokuNoEsSolo, Icons.grid_on_rounded, CandyColors.purple),
    ( currentL10n.onboardingEsConcentracion, Icons.psychology_rounded, CandyColors.blue),
    ( currentL10n.onboardingPatrones, Icons.extension_rounded, CandyColors.green),
    ( currentL10n.onboardingVelocidad, Icons.bolt_rounded, CandyColors.orange),
    ( currentL10n.onboardingDominio, Icons.emoji_events_rounded, CandyColors.pink),
    ( currentL10n.onboardingAquiComienzaTuViaje, Icons.map_rounded, CandyColors.purple),
  ];

  int _index = 0;
  bool _showButton = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule(1800);
  }

  void _schedule(int ms) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: ms), _advance);
  }

  /// Runs on its own, or as fast as the player taps.
  void _advance() {
    if (_showButton) return;
    if (_index < _steps.length - 1) {
      setState(() => _index++);
      _schedule(2600);
    } else {
      _timer?.cancel();
      setState(() => _showButton = true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onStart() {
    ref.read(onboardingProvider.notifier).completeIntro();
    final stage = CampaignStage.fromLevel(1);
    context.pushReplacement('/campaign-game', extra: {'level': 1, 'variant': stage.variant.name});
  }

  @override
  Widget build(BuildContext context) {
    final (text, icon, color) = _steps[_index];
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _advance,
        child: CandyBackdrop(
          color: color,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CandyStar(size: 56, lit: true),
                          CandyStar(size: 84, lit: true),
                          CandyStar(size: 56, lit: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FittedBox(child: CandyBanner(context.l10n.onboardingBienvenido, fontSize: 30)),
                      const SizedBox(height: 24),
                      AnimatedSwitcher(
                        duration: 450.ms,
                        switchInCurve: Curves.easeOutBack,
                        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                        child: SizedBox(
                          key: ValueKey(_index),
                          width: double.infinity,
                          child: CandyPanel(
                            accent: color,
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(icon, size: 72, color: Colors.white),
                                const SizedBox(height: 12),
                                Text(
                                  text,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: CandyFonts.display,
                                    fontSize: 26,
                                    color: Colors.white,
                                    shadows: candyTextShadow,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _steps.length; i++)
                            AnimatedContainer(
                              duration: 250.ms,
                              width: i == _index ? 26 : 10,
                              height: 10,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i <= _index ? CandyColors.gold : Colors.white30,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 70,
                        child: _showButton
                            ? CandyButton(
                                label: context.l10n.campaignComenzar,
                                color: CandyColors.green,
                                height: 62,
                                fontSize: 22,
                                onPressed: _onStart,
                              ).animate().scale(duration: 500.ms, curve: Curves.elasticOut)
                            : Center(
                                child: Text(context.l10n.onboardingTocaParaSeguir, style: TextStyle(color: Colors.white70)),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
