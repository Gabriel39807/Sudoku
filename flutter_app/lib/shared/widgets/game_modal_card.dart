import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameModalCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry padding;

  const GameModalCard({
    super.key,
    required this.child,
    this.onClose,
    this.padding = const EdgeInsets.fromLTRB(28, 28, 28, 24),
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      // The theme gives dialogs a border; the card draws its own.
      shape: const RoundedRectangleBorder(),
      insetAnimationDuration: 300.ms,
      insetAnimationCurve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9B3FC8), Color(0xFF4B45C4), Color(0xFF0F7C95)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x99200A52), offset: Offset(0, 8), blurRadius: 18),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: padding,
              child: child.animate().fade(duration: 300.ms).scale(
                begin: const Offset(0.92, 0.92),
                duration: 350.ms,
                curve: Curves.easeOutCubic,
              ),
            ),
            if (onClose != null)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 22, color: Colors.white),
                  onPressed: onClose,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    ).animate().fade(duration: 200.ms, curve: Curves.easeOut);
  }
}
