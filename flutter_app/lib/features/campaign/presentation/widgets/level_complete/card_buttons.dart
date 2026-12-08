import '../../../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../l10n/l10n.dart';

class ButtonSection extends StatelessWidget {
  final int stars;
  final bool canContinue;
  final bool isBoss;
  final Animation<double> glowCtrl;
  final VoidCallback onContinue;
  final VoidCallback onHome;
  final VoidCallback onRepeat;
  final VoidCallback onPlatinum;
  final bool isDefeatMode;
  final bool showPlatinum;

  const ButtonSection({super.key, 
    required this.stars,
    required this.canContinue,
    required this.isBoss,
    required this.glowCtrl,
    required this.onContinue,
    required this.onHome,
    required this.onRepeat,
    required this.onPlatinum,
    required this.isDefeatMode,
    required this.showPlatinum,
  });

  @override
  Widget build(BuildContext context) {
    if (isDefeatMode) return _defeatButtons();
    if (stars == 3) return _threeStarButtons();
    if (stars == 2) return _twoStarButtons();
    return _oneStarButtons();
  }

  // ── DEFEAT (0★): REINTENTAR + MAPA ──────────────────────────────────────
  Widget _defeatButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          label: currentL10n.campaignReintentar,
          glowCtrl: glowCtrl,
          color: Colors.redAccent,
          onPressed: onRepeat,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: currentL10n.campaignMapa, onPressed: onHome, delay: 1100),
          const SizedBox(width: 10),
          SecondaryButton(label: '', onPressed: null, delay: 0, invisible: true),
        ]),
      ],
    );
  }

  // ── 3★: CONTINUAR + REINTENTAR + MAPA ────────────────────────────────────
  Widget _threeStarButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          label: canContinue ? currentL10n.menuContinuar : currentL10n.campaignVolverAlMapa,
          glowCtrl: glowCtrl,
          color: isBoss ? Colors.amber.shade700 : null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        if (canContinue) ...[
          const SizedBox(height: 4),
          Text(currentL10n.campaignAbrirSiguienteNivel,
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.3))),
        ],
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: currentL10n.campaignReintentar, onPressed: onRepeat, delay: 1100),
          const SizedBox(width: 10),
          SecondaryButton(label: currentL10n.campaignMapa, onPressed: onHome, delay: 1100),
        ]),
      ],
    );
  }

  // ── 2★: SIGUIENTE NIVEL + PLATINAR + MAPA ───────────────────────────────
  Widget _twoStarButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          label: canContinue ? currentL10n.campaignSiguienteNivel : currentL10n.campaignVolverAlMapa,
          glowCtrl: glowCtrl,
          color: null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          if (showPlatinum)
            SecondaryButton(label: currentL10n.campaignPlatinar, onPressed: onPlatinum, delay: 1100, strong: true),
          const SizedBox(width: 10),
          SecondaryButton(label: currentL10n.campaignMapa, onPressed: onHome, delay: 1100),
        ]),
      ],
    );
  }

  // ── 1★: SIGUIENTE NIVEL + REINTENTAR + MAPA ─────────────────────────────
  Widget _oneStarButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          label: canContinue ? currentL10n.campaignSiguienteNivel : currentL10n.campaignVolverAlMapa,
          glowCtrl: glowCtrl,
          color: null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: currentL10n.campaignReintentar, onPressed: onRepeat, delay: 1100),
          const SizedBox(width: 10),
          SecondaryButton(label: currentL10n.campaignMapa, onPressed: onHome, delay: 1100),
        ]),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final Animation<double> glowCtrl;
  final Color? color;
  final VoidCallback onPressed;
  final int delay;

  const PrimaryButton({super.key,
    required this.label,
    required this.glowCtrl,
    this.color,
    required this.onPressed,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    // The glow controller makes the main action breathe.
    return AnimatedBuilder(
      animation: glowCtrl,
      builder: (context, child) =>
          Transform.scale(scale: 1 + glowCtrl.value * 0.03, child: child),
      child: CandyButton(
        label: label,
        color: color ?? CandyColors.green,
        height: 60,
        fontSize: 20,
        expand: true,
        onPressed: onPressed,
      ),
    ).animate().fade(delay: delay.ms, duration: 400.ms).slideY(begin: 0.2, delay: delay.ms, duration: 400.ms);
  }
}

class SecondaryRow extends StatelessWidget {
  final List<Widget> buttons;
  const SecondaryRow({super.key, required this.buttons});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: buttons,
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final int delay;
  final bool strong;
  final bool invisible;

  const SecondaryButton({super.key, 
    required this.label,
    this.onPressed,
    required this.delay,
    this.strong = false,
    this.invisible = false,
  });

  @override
  Widget build(BuildContext context) {
    if (invisible) {
      return const Expanded(child: SizedBox.shrink());
    }
    return Expanded(
      child: CandyButton(
        label: label,
        icon: strong ? Icons.auto_awesome : null,
        color: strong ? CandyColors.orange : CandyColors.blue,
        height: 48,
        fontSize: 14,
        expand: true,
        onPressed: onPressed,
      ).animate().fade(delay: delay.ms, duration: 400.ms),
    );
  }
}
