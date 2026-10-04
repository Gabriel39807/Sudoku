import 'package:flutter/material.dart';

/// The rounded, glowing frame of the level complete card. Its look depends on
/// whether the level is a boss, a defeat or a platinum (3 stars) clear.
class CompleteCardFrame extends StatelessWidget {
  final bool isBoss;
  final bool isDefeat;
  final int stars;
  final bool isPlatinum;
  final List<Widget> children;

  const CompleteCardFrame({
    super.key,
    required this.isBoss,
    required this.isDefeat,
    required this.stars,
    required this.isPlatinum,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: constraints.maxHeight * 0.92,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isBoss
                ? (isDefeat
                    ? [const Color(0xFF2A0A0A), const Color(0xFF1A0A0A)]
                    : [const Color(0xFF2A0A0A), const Color(0xFF1A0A2E)])
                : (isDefeat
                    ? [const Color(0xFF1A0A0A), const Color(0xFF0F0F0F)]
                    : stars == 1
                        ? [const Color(0xFF0D1B2A), const Color(0xFF1B2838)]
                        : [const Color(0xFF1A1A2E), const Color(0xFF16213E)]),
          ),
          border: Border.all(
            color: isBoss
                ? Colors.amber.withValues(alpha: 0.4)
                : isDefeat
                    ? Colors.redAccent.withValues(alpha: 0.3)
                    : isPlatinum
                        ? const Color(0xFFFFD700).withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.1),
            width: isBoss ? 2 : isPlatinum ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isBoss
                  ? Colors.amber.withValues(alpha: 0.25)
                  : isDefeat
                      ? Colors.redAccent.withValues(alpha: 0.15)
                      : isPlatinum
                          ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                          : Colors.amber.withValues(alpha: 0.08),
              blurRadius: isBoss ? 50 : isPlatinum ? 40 : 30,
              spreadRadius: isBoss ? 8 : isPlatinum ? 5 : 3,
            ),
            if (isBoss && !isDefeat)
              BoxShadow(color: Colors.red.withValues(alpha: 0.12), blurRadius: 30, spreadRadius: 3),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
