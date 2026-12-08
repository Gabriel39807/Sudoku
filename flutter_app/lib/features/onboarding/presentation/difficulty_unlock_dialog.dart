import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/candy.dart';
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../../economy/domain/economy_config.dart';

/// Full-screen presentation of a difficulty, shown the first time it is opened.
class DifficultyUnlockDialog extends StatelessWidget {
  final String difficulty;
  final VoidCallback onPlay;

  /// Called after the screen has closed itself.
  final VoidCallback onBack;

  const DifficultyUnlockDialog({
    super.key,
    required this.difficulty,
    required this.onPlay,
    required this.onBack,
  });

  static const _order = ['easy', 'intermediate', 'hard', 'expert', 'evil', 'mythic'];

  /// Taken from each character, so the whole screen belongs to it.
  static const _colors = {
    'easy': CandyColors.blue,
    'intermediate': CandyColors.green,
    'hard': CandyColors.orange,
    'expert': Color(0xFFFF6A1F),
    'evil': Color(0xFFE5343F),
    'mythic': CandyColors.purple,
  };

  Color get _color => _colors[difficulty] ?? CandyColors.purple;

  String get _name => switch (difficulty) {
        'easy' => currentL10n.gameFacil,
        'intermediate' => currentL10n.gameIntermedio,
        'hard' => currentL10n.gameDificil,
        'expert' => currentL10n.gameExperto,
        'evil' => currentL10n.gameMalvado,
        'mythic' => currentL10n.statsMitico,
        _ => difficulty.toUpperCase(),
      };

  String get _subtitle => switch (difficulty) {
        'easy' => currentL10n.onboardingAprendiz,
        'intermediate' => currentL10n.onboardingIntermedio,
        'hard' => currentL10n.onboardingAvanzado,
        'expert' => currentL10n.settingsExperto,
        'evil' => currentL10n.onboardingCaos,
        'mythic' => currentL10n.onboardingLegendario,
        _ => '',
      };

  String get _description => switch (difficulty) {
        'easy' => currentL10n.onboardingPerfectoParaEmpezarResuelve,
        'intermediate' => currentL10n.onboardingNuevasTecnicasAparecenPares,
        'hard' => currentL10n.onboardingParesSenaladoresYReduccion,
        'expert' => currentL10n.onboardingXwingYSwordfishPatrones,
        'evil' => currentL10n.onboardingXywingCadaMovimientoCuenta,
        'mythic' => currentL10n.onboardingCadenasForzadasSoloLos,
        _ => '',
      };

  void _leave(BuildContext context, VoidCallback then) {
    Navigator.of(context).pop();
    then();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context, onBack);
      },
      child: Material(
        child: CandyBackdrop(
          color: CandyColors.darken(_color, 0.12),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // Wide screens put the character beside the text.
                      final wide = box.maxWidth > box.maxHeight;
                      final art = wide
                          ? math.min(box.maxHeight * 0.55, box.maxWidth * 0.24)
                          : math.min(box.maxHeight * 0.21, box.maxWidth * 0.55);
                      final hero = Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [_character(art), const SizedBox(height: 10), _rank()],
                      );
                      final details = ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _details(context),
                      );
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: wide
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [hero, const SizedBox(width: 40), Flexible(child: details)],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [hero, const SizedBox(height: 10), details],
                                ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: Colors.black26),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => _leave(context, onBack),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _character(double height) {
    return SizedBox(
      width: height * 1.5,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: CandyColors.lighten(_color, 0.6).withValues(alpha: 0.75),
                  blurRadius: height * 0.35,
                  spreadRadius: height * 0.05,
                ),
              ],
            ),
            child: SizedBox.square(dimension: height * 0.6),
          ),
          Positioned.fill(
            child: Image.asset('assets/ui/difficulties/$difficulty.webp', fit: BoxFit.cover),
          ),
        ],
      ),
    ).animate().scale(begin: const Offset(0.3, 0.3), duration: 650.ms, curve: Curves.elasticOut);
  }

  /// How far up the ladder of six this difficulty is.
  Widget _rank() {
    final rank = _order.indexOf(difficulty);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _order.length; i++)
          Icon(
            Icons.star_rounded,
            size: 24,
            color: i <= rank ? CandyColors.gold : Colors.black.withValues(alpha: 0.3),
            shadows: candyTextShadow,
          ),
      ],
    );
  }

  Widget _details(BuildContext context) {
    const headline = TextStyle(
      fontFamily: CandyFonts.display,
      fontWeight: FontWeight.w900,
      color: Colors.white,
      shadows: candyTextShadow,
    );
    final gems = EconomyConfig.gameGemRanges[difficulty];
    final tokens = EconomyConfig.gameTokensByDifficulty[difficulty];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.onboardingDesbloqueado,
            textAlign: TextAlign.center,
            style: headline.copyWith(fontSize: 16, letterSpacing: 3, color: CandyColors.gold)),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(_name, color: _color, fontSize: 30)),
        const SizedBox(height: 10),
        CandyPanel(
          accent: _color,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_subtitle, style: headline.copyWith(fontSize: 19)),
              const SizedBox(height: 4),
              Text(_description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.35, color: Colors.white)),
              if (gems != null && tokens != null) ...[
                const SizedBox(height: 10),
                Text(context.l10n.onboardingPorCadaVictoria,
                    style: headline.copyWith(fontSize: 13, color: CandyColors.gold)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _reward(CurrencyType.gems, '${gems.min}–${gems.max}'),
                    const SizedBox(width: 12),
                    _reward(CurrencyType.tokens, '$tokens'),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        CandyButton(
          label: context.l10n.campaignJugar,
          height: 58,
          fontSize: 22,
          expand: true,
          onPressed: () => _leave(context, onPlay),
        ),
        const SizedBox(height: 6),
        CandyButton(
          label: context.l10n.onboardingVolver,
          color: CandyColors.purple,
          height: 46,
          fontSize: 15,
          expand: true,
          onPressed: () => _leave(context, onBack),
        ),
      ],
    );
  }

  Widget _reward(CurrencyType type, String amount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 4, 14, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(CurrencyAssets.iconFor(type), size: 20, color: CurrencyAssets.colorFor(type)),
          const SizedBox(width: 6),
          Text(amount,
              style: const TextStyle(
                  fontFamily: CandyFonts.display,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF3B2792))),
        ],
      ),
    );
  }
}
