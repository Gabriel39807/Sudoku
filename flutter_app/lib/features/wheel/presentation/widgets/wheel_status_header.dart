import 'package:flutter/material.dart';
import '../../application/wheel_provider.dart';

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
  final double pulseValue;

  const HeaderText({
    super.key,
    required this.state,
    required this.ready,
    required this.offline,
    required this.cooldown,
    required this.pulseValue,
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
      final glow = 0.5 + pulseValue * 0.5;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('SIN TIRADAS',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: Colors.white.withValues(alpha: 0.9),
                shadows: [
                  Shadow(color: Colors.amber.withValues(alpha: glow * 0.35), blurRadius: 8 + pulseValue * 6),
                ],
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
      text = 'SIN CONEXIÓN'; subtext = ''; color = Colors.white38;
    } else if (ready && state.hasFreeSpin) {
      text = 'TIRADA GRATIS'; subtext = state.timeUntilReset; color = Colors.greenAccent;
    } else if (ready && state.extraSpins > 0) {
      text = 'GIROS DISPONIBLES'; subtext = '${state.extraSpins} restantes'; color = Colors.orangeAccent;
    } else if (ready && state.adSpins > 0) {
      text = 'GIRO PUBLICITARIO'; subtext = '${state.adSpins} disponible'; color = Colors.cyanAccent;
    } else {
      text = 'SIN TIRADAS'; subtext = ''; color = Colors.white38;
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
