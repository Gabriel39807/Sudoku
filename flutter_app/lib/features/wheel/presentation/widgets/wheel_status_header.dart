import 'package:flutter/material.dart';
import '../../application/wheel_provider.dart';
import '../../../../l10n/l10n.dart';

// ── Status message (replaces lock) ───────────────────────────────────────

class StatusMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String submessage;
  final Color color;

  const StatusMessage({
    super.key,
    required this.icon,
    required this.message,
    required this.submessage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 28, color: color),
        const SizedBox(height: 8),
        Text(message,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 2, color: color)),
        const SizedBox(height: 4),
        Text(submessage,
            style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.6))),
      ],
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────

class HeaderText extends StatelessWidget {
  final WheelState state;
  final bool ready;
  final bool offline;
  final bool cooldown;

  const HeaderText({
    super.key,
    required this.state,
    required this.ready,
    required this.offline,
    required this.cooldown,
  });

  @override
  Widget build(BuildContext context) {
    if (cooldown) {
      final secs = state.remainingSeconds.clamp(0, 86400);
      final h = secs ~/ 3600;
      final m = (secs % 3600) ~/ 60;
      final s = secs % 60;
      final timeStr =
          '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.wheelSinTiradas,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: Colors.white,
              )),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
            child: Text(
              timeStr,
              key: ValueKey(timeStr),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white70, letterSpacing: 2),
            ),
          ),
        ],
      );
    }

    late final String text;
    late final String subtext;
    late final Color color;
    if (offline) {
      text =  context.l10n.wheelSinConexion2; subtext = ''; color = Colors.white38;
    } else if (ready && state.hasFreeSpin) {
      text =  context.l10n.wheelTiradaGratis; subtext = state.timeUntilReset; color = Colors.greenAccent;
    } else if (ready && state.extraSpins > 0) {
      text =  context.l10n.wheelGirosDisponibles; subtext =  context.l10n.wheelRestantes(state.extraSpins); color = Colors.orangeAccent;
    } else if (ready && state.adSpins > 0) {
      text =  context.l10n.wheelGiroPublicitario; subtext =  context.l10n.wheelDisponible(state.adSpins); color = Colors.cyanAccent;
    } else {
      text =  context.l10n.wheelSinTiradas; subtext = ''; color = Colors.white38;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2, color: color)),
        if (subtext.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtext,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ],
    );
  }
}
