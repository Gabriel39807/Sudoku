import 'package:flutter/material.dart';
import '../../../../l10n/l10n.dart';

/// Reminder that the next prize will be doubled (a x2 prize is pending).
class DoubleBadge extends StatelessWidget {
  const DoubleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [
          Colors.amber.withValues(alpha: 0.28),
          Colors.orange.withValues(alpha: 0.18),
        ]),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.7)),
        boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.25), blurRadius: 12)],
      ),
      child: Text(context.l10n.wheelX2ActivoTuProximo2,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.amberAccent),
      ),
    );
  }
}
