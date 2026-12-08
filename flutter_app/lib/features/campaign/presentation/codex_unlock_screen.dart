import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../domain/adventure_content.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/candy.dart';

class CodexUnlockScreen extends StatefulWidget {
  final CodexEntry entry;
  final int totalSeen;

  const CodexUnlockScreen({super.key, required this.entry, required this.totalSeen});

  @override
  State<CodexUnlockScreen> createState() => _CodexUnlockScreenState();
}

class _CodexUnlockScreenState extends State<CodexUnlockScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _ctrl.forward();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showContent = true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tierColor = switch (widget.entry.tier) {
      1 => Colors.green,
      2 => Colors.cyan,
      3 => Colors.blue,
      4 => Colors.purple,
      5 => Colors.deepOrange,
      6 => Colors.red,
      7 => Colors.amber,
      _ => CandyColors.purple,
    };

    return Material(
      child: CandyBackdrop(
        color: CandyColors.darken(tierColor, 0.25),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeIn),
                child: ScaleTransition(
                  scale: CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: CandyPanel(
                      accent: tierColor,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: CandyColors.gold, width: 5),
                            ),
                            child: Center(
                              child: Text(widget.entry.icon, style: const TextStyle(fontSize: 44)),
                            ),
                          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                          const SizedBox(height: 16),
                          Text(context.l10n.campaignTecnicaDescubierta,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: CandyFonts.display,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                letterSpacing: 2,
                                color: CandyColors.gold,
                                shadows: candyTextShadow,
                              )).animate().fade(duration: 400.ms),
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CandyBanner(widget.entry.name, color: tierColor, fontSize: 24),
                          ).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.2),
                          if (_showContent) ...[
                            const SizedBox(height: 16),
                            Text(widget.entry.description,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.4))
                                .animate()
                                .fade(duration: 400.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 10),
                            Text(context.l10n.campaignTierTotalseen(widget.entry.tier, widget.totalSeen, CodexEntry.registry.length),
                                style: const TextStyle(fontSize: 12, color: Colors.white70)),
                            const SizedBox(height: 20),
                            CandyButton(
                              label: context.l10n.menuContinuar,
                              expand: true,
                              height: 58,
                              fontSize: 20,
                              onPressed: () => Navigator.pop(context),
                            ).animate().fade(duration: 400.ms, delay: 600.ms).slideY(begin: 0.3),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
