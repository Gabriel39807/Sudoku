import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/theme/theme_palette.dart';

/// Tells the player they do not have enough tokens for the chosen spin pack.
void showInsufficientTokensDialog(BuildContext context, AppPalette p) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Saldo insuficiente',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, anim, _) => FadeTransition(
      opacity: anim,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.surface, p.surface.withValues(alpha: 0.95)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.border),
                boxShadow: [BoxShadow(color: p.glow.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 4)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.danger.withValues(alpha: 0.12),
                    ),
                    child: Icon(Icons.money_off, color: p.danger, size: 24),
                  ),
                  const SizedBox(height: 16),
                  const Text('Sin tokens suficientes',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Gana más tokens resolviendo\npartidas y desafíos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () { try { Navigator.maybeOf(ctx)?.pop(); } catch (_) {} },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.buttonPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('CERRAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
