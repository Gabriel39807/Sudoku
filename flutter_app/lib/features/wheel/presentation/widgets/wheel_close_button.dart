import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../../l10n/l10n.dart';

/// Round close button in the top-right corner of the roulette modal.
class WheelCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const WheelCloseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: context.l10n.challengeCerrar,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: CandyColors.red,
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 2),
      ),
      icon: const Icon(Icons.close, size: 22),
    );
  }
}
