import '../../../../../shared/widgets/candy.dart';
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
    final accent = isDefeat
        ? CandyColors.red
        : isBoss
            ? CandyColors.orange
            : isPlatinum || stars == 3
                ? CandyColors.gold
                : CandyColors.pink;

    return LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: constraints.maxHeight * 0.92,
        ),
        child: CandyPanel(
          accent: accent,
          radius: 28,
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
