import 'package:flutter/material.dart';

/// Round close button in the top-right corner of the roulette modal.
class WheelCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const WheelCloseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.only(top: 4, right: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: const Icon(Icons.close, size: 20, color: Colors.white54),
      ),
    );
  }
}
