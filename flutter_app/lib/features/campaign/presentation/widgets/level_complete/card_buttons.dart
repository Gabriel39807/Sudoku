import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
          label: 'REINTENTAR',
          glowCtrl: glowCtrl,
          color: Colors.redAccent,
          onPressed: onRepeat,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: 'MAPA', onPressed: onHome, delay: 1100),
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
          label: canContinue ? 'CONTINUAR' : 'VOLVER AL MAPA',
          glowCtrl: glowCtrl,
          color: isBoss ? Colors.amber.shade700 : null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        if (canContinue) ...[
          const SizedBox(height: 4),
          Text('Abrir siguiente nivel',
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.3))),
        ],
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: 'REINTENTAR', onPressed: onRepeat, delay: 1100),
          const SizedBox(width: 10),
          SecondaryButton(label: 'MAPA', onPressed: onHome, delay: 1100),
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
          label: canContinue ? 'SIGUIENTE NIVEL' : 'VOLVER AL MAPA',
          glowCtrl: glowCtrl,
          color: null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          if (showPlatinum)
            SecondaryButton(label: 'PLATINAR', onPressed: onPlatinum, delay: 1100, strong: true),
          const SizedBox(width: 10),
          SecondaryButton(label: 'MAPA', onPressed: onHome, delay: 1100),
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
          label: canContinue ? 'SIGUIENTE NIVEL' : 'VOLVER AL MAPA',
          glowCtrl: glowCtrl,
          color: null,
          onPressed: canContinue ? onContinue : onHome,
          delay: 1000,
        ),
        const SizedBox(height: 10),
        SecondaryRow(buttons: [
          SecondaryButton(label: 'REINTENTAR', onPressed: onRepeat, delay: 1100),
          const SizedBox(width: 10),
          SecondaryButton(label: 'MAPA', onPressed: onHome, delay: 1100),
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
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: AnimatedBuilder(
        animation: glowCtrl,
        builder: (context, _) => ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 8 + glowCtrl.value * 4,
            shadowColor: (color ?? Theme.of(context).primaryColor)
                .withValues(alpha: 0.3 + glowCtrl.value * 0.2),
          ),
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2)),
        ),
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
    if (strong) {
      return Expanded(
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber.withValues(alpha: 0.12),
            foregroundColor: Colors.amber.shade200,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            side: BorderSide(color: Colors.amber.withValues(alpha: 0.25)),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome, size: 11, color: Colors.amber.shade200),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1,
                    color: Colors.amber.shade200,
                  )),
            ],
          ),
        ),
      ).animate().fade(delay: delay.ms, duration: 400.ms);
    }
    return Expanded(
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.45), fontWeight: FontWeight.bold)),
      ),
    ).animate().fade(delay: delay.ms, duration: 400.ms);
  }
}
