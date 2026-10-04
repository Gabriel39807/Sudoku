import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../core/theme/theme_tokens.dart';

// ── Spin Button ─────────────────────────────────────────────────────────

class SpinButton extends StatelessWidget {
  final bool canSpin;
  final bool spinning;
  final VoidCallback onSpin;
  final AppPalette palette;

  const SpinButton({
    super.key,
    required this.canSpin,
    required this.spinning,
    required this.onSpin,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final label = spinning ? 'GIRANDO...' : '🎡 GIRAR';

    return SizedBox(
      width: 180,
      height: 48,
      child: ElevatedButton(
        onPressed: canSpin ? onSpin : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.buttonPrimary,
          foregroundColor: palette.textPrimary,
          disabledBackgroundColor: palette.buttonDisabled,
          disabledForegroundColor: palette.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ThemeTokens.radiusMd)),
          elevation: 8,
          shadowColor: palette.glow.withValues(alpha: 0.3),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }
}
