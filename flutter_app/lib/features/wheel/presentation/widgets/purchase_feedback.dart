import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';

/// Floating "+N GIROS" confirmation shown right after buying spins.
class PurchaseFeedback extends StatelessWidget {
  final AnimationController controller;
  final int amount;
  final String text;
  final AppPalette palette;

  const PurchaseFeedback({
    super.key,
    required this.controller,
    required this.amount,
    required this.text,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (amount <= 0) return const SizedBox.shrink();
        final fade = controller.value < 0.1
            ? controller.value / 0.1
            : (controller.value > 0.8
                ? (1.0 - controller.value) / 0.2
                : 1.0);
        final scale = 0.5 + controller.value * 0.5;
        return Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.success.withValues(alpha: 0.15), p.success.withValues(alpha: 0.05)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(text,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
