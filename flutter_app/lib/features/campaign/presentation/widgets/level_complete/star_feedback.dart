import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../l10n/l10n.dart';

class ObjectiveFeedback extends StatelessWidget {
  final int stars;
  final int mistakes;
  final int elapsedSeconds;
  final int maxTime;
  final int hints;
  final int retries;
  final int continueCount;

  const ObjectiveFeedback({super.key, 
    required this.stars,
    required this.mistakes,
    required this.elapsedSeconds,
    required this.maxTime,
    required this.hints,
    required this.retries,
    required this.continueCount,
  });

  @override
  Widget build(BuildContext context) {
    final timeOk = elapsedSeconds <= maxTime;
    final noErrors = mistakes == 0;
    final noHints = hints == 0;
    final noRetries = retries == 0;
    final noContinues = continueCount == 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.withValues(alpha: 0.06), Colors.orange.withValues(alpha: 0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_border, size: 16, color: Colors.amber.shade300),
              const SizedBox(width: 6),
              Text(context.l10n.campaignObjetivoPerdido,
                  style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w900,                    color: Colors.amber.shade300,
                  )),
            ],
          ),
          const SizedBox(height: 10),
          ObjectiveRow(icon: Icons.timer_outlined, label: context.l10n.campaignTiempo, ok: timeOk, detail: '$elapsedSeconds s / $maxTime s'),
          const SizedBox(height: 4),
          ObjectiveRow(icon: Icons.block, label: context.l10n.campaignSinErrores, ok: noErrors, detail: mistakes > 0 ? context.l10n.campaignErroresN(mistakes) : '0'),
          if (hints > 0) ...[
            const SizedBox(height: 4),
            ObjectiveRow(icon: Icons.lightbulb_outline, label: context.l10n.campaignSinAyudas, ok: noHints, detail: context.l10n.campaignAyudasN(hints)),
          ],
          if (retries > 0) ...[
            const SizedBox(height: 4),
            ObjectiveRow(icon: Icons.replay, label: context.l10n.campaignSinReinicios, ok: noRetries, detail: context.l10n.campaignReiniciosN(retries)),
          ],
          if (continueCount > 0) ...[
            const SizedBox(height: 4),
            ObjectiveRow(icon: Icons.autorenew, label: context.l10n.campaignSinContinuar, ok: noContinues, detail: context.l10n.campaignContinuacionesN(continueCount)),
          ],
          if (noErrors && noHints && noRetries && noContinues && !timeOk) ...[],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome, size: 12, color: Colors.amber.shade300),
              const SizedBox(width: 6),
              Text(context.l10n.campaignReintentaParaConseguirPlatino,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade300)),
            ],
          ),
        ],
      ),
    ).animate().fade(delay: 700.ms, duration: 400.ms).slideY(begin: 0.15, delay: 700.ms, duration: 400.ms);
  }
}

class ObjectiveRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool ok;
  final String detail;
  const ObjectiveRow({super.key, required this.icon, required this.label, required this.ok, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ok ? Icons.check_circle : Icons.cancel, size: 14,
            color: ok ? Colors.greenAccent : Colors.redAccent),
        const SizedBox(width: 6),
        Icon(icon, size: 12, color: Colors.white38),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
        const Spacer(),
        Text(detail,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: ok ? Colors.greenAccent : Colors.redAccent.shade200)),
      ],
    );
  }
}

// ── 1★: DETAILED FEEDBACK ────────────────────────────────────────────────────

class OneStarFeedback extends StatelessWidget {
  final int stars;
  final int mistakes;
  final int elapsedSeconds;
  final int maxTime;
  final int hints;
  final int retries;
  final int continueCount;
  final String message;

  const OneStarFeedback({super.key, 
    required this.stars,
    required this.mistakes,
    required this.elapsedSeconds,
    required this.maxTime,
    required this.hints,
    required this.retries,
    required this.continueCount,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blueGrey.withValues(alpha: 0.08), Colors.blueGrey.withValues(alpha: 0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FeedbackRow(icon: Icons.block, label: context.l10n.campaignErrores, value: mistakes.toString()),
          const SizedBox(height: 4),
          FeedbackRow(icon: Icons.lightbulb_outline, label: context.l10n.campaignAyudas, value: hints.toString()),
          const SizedBox(height: 4),
          FeedbackRow(icon: Icons.timer_outlined, label: context.l10n.campaignTiempo, value: '$elapsedSeconds s'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.psychology_outlined, size: 14, color: Colors.amber.shade200),
              const SizedBox(width: 6),
              Flexible(
                child: Text(message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.amber.shade200, fontStyle: FontStyle.italic)),
              ),
            ],
          ),
        ],
      ),
    ).animate().fade(delay: 700.ms, duration: 400.ms).slideY(begin: 0.15, delay: 700.ms, duration: 400.ms);
  }
}

class FeedbackRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const FeedbackRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.white38),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    );
  }
}
