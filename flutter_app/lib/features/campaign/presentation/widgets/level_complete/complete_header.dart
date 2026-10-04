import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../domain/campaign_level.dart';
import '../../../domain/defeat_message.dart';

class HeaderSection extends StatelessWidget {
  final bool isBoss;
  final int level;
  final String stageName;
  final BossType? bossType;
  final bool isDefeat;
  final int stars;

  /// Title and reason of the defeat (used when [isDefeat]).
  final DefeatMessage? defeat;

  const HeaderSection({super.key, 
    required this.isBoss,
    required this.level,
    required this.stageName,
    this.bossType,
    this.isDefeat = false,
    this.stars = 0,
    this.defeat,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDefeat) ...[
          const Icon(Icons.sentiment_dissatisfied, size: 34, color: Colors.redAccent)
              .animate().fade().scale(begin: Offset(0, 0), curve: Curves.easeOutBack),
          const SizedBox(height: 4),
          Text(defeat?.title ?? 'INTÉNTALO DE NUEVO',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 2,
                color: Colors.redAccent,
              )).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text(defeat?.subtitle ?? 'Nivel $level · Reintenta para avanzar',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.white54),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (isBoss) ...[
          Icon(Icons.whatshot, size: 34, color: Colors.orange.shade400)
              .animate().shake(duration: 600.ms),
          const SizedBox(height: 4),
          Text('JEFE DERROTADO',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 3,
                color: Colors.amber,
              )).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('${bossType?.label ?? ''} · ${bossType?.description ?? ''}',
              style: const TextStyle(fontSize: 11, color: Colors.white54, letterSpacing: 1),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (stars == 3) ...[
          Text('PERFECTO',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 4,
                color: Color(0xFFFFD700),
              )).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 13, color: Colors.white54),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (stars == 2) ...[
          Text('NIVEL SUPERADO',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 3,
                color: Colors.white,
              )).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 13, color: Colors.white54),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else ...[
          Text('NIVEL SUPERADO',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 3,
                color: Colors.amber.shade200,
              )).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Todavía podés mejorar este nivel',
              style: const TextStyle(fontSize: 12, color: Colors.white54),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
          const SizedBox(height: 2),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 12, color: Colors.white38),
          ).animate().fade(delay: 450.ms, duration: 400.ms),
        ],
      ],
    );
  }
}
