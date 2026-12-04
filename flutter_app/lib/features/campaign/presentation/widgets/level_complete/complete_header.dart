import '../../../../../shared/widgets/candy.dart';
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
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(defeat?.title ?? 'INTÉNTALO DE NUEVO', color: CandyColors.red, fontSize: 22)).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text(defeat?.subtitle ?? 'Nivel $level · Reintenta para avanzar',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.white),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (isBoss) ...[
          Icon(Icons.whatshot, size: 34, color: Colors.orange.shade400)
              .animate().shake(duration: 600.ms),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner('JEFE DERROTADO', color: CandyColors.orange, fontSize: 22)).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('${bossType?.label ?? ''} · ${bossType?.description ?? ''}',
              style: const TextStyle(fontSize: 11, color: Colors.white),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (stars == 3) ...[
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner('PERFECTO', color: CandyColors.orange, fontSize: 22)).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 13, color: Colors.white),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else if (stars == 2) ...[
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner('NIVEL SUPERADO', color: CandyColors.green, fontSize: 22)).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 13, color: Colors.white),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
        ] else ...[
          FittedBox(fit: BoxFit.scaleDown, child: CandyBanner('NIVEL SUPERADO', color: CandyColors.pink, fontSize: 22)).animate().fade(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text('Todavía podés mejorar este nivel',
              style: const TextStyle(fontSize: 12, color: Colors.white),
          ).animate().fade(delay: 400.ms, duration: 400.ms),
          const SizedBox(height: 2),
          Text('Nivel $level · $stageName',
              style: const TextStyle(fontSize: 12, color: Colors.white),
          ).animate().fade(delay: 450.ms, duration: 400.ms),
        ],
      ],
    );
  }
}
