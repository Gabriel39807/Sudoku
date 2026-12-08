import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../campaign/presentation/widgets/chest_show.dart' show CandyBurst;
import '../../../menu/presentation/widgets/sunburst.dart';
import '../../../../l10n/l10n.dart';

String get _word => currentL10n.gameFelicidades;

/// Shows the party of a completed board; it ends on its own or with a tap.
Future<void> celebrateWin(BuildContext context) => showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialog, _, _) => WinCelebration(onDone: () => Navigator.of(dialog).pop()),
    );

/// Full screen: rays, fireworks, confetti and a giant word jumping in letter by
/// letter.
class WinCelebration extends StatefulWidget {
  final VoidCallback onDone;

  const WinCelebration({super.key, required this.onDone});

  @override
  State<WinCelebration> createState() => _WinCelebrationState();
}

class _WinCelebrationState extends State<WinCelebration> with SingleTickerProviderStateMixin {
  late final AnimationController _party =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 2));
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _confetti.play();
    _party.forward().then((_) => _finish());
  }

  @override
  void dispose() {
    _party.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onDone();
  }

  double _part(double from, double to) => ((_party.value - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Material(
        color: const Color(0xF22A1250),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: OverflowBox(
                maxWidth: screen.longestSide * 1.5,
                maxHeight: screen.longestSide * 1.5,
                child: Sunburst(
                  size: screen.longestSide,
                  color: const Color(0x99FF4FA3),
                  child: SizedBox.square(dimension: screen.longestSide),
                ),
              ),
            ),
            // Three volleys of fireworks.
            for (final (i, from, x, y) in const [(0, 0.0, 0.0, 0.0), (1, 0.22, -0.55, -0.5), (2, 0.42, 0.6, 0.45)])
              Align(
                alignment: Alignment(x, y),
                child: SizedBox(
                  width: screen.shortestSide,
                  height: screen.shortestSide,
                  child: AnimatedBuilder(
                    animation: _party,
                    builder: (context, _) => CandyBurst(
                      progress: _part(from, from + 0.45),
                      color: const [CandyColors.gold, CandyColors.blue, CandyColors.green][i],
                    ),
                  ),
                ),
              ),
            // The word takes the whole width of the screen.
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: FittedBox(
                  child: AnimatedBuilder(
                    animation: _party,
                    builder: (context, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.scale(
                          scale: Curves.elasticOut.transform(_part(0, 0.3)),
                          child: const Icon(Icons.emoji_events_rounded, size: 150, color: CandyColors.gold),
                        ),
                        Semantics(
                          label: _word,
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [for (var i = 0; i < _word.length; i++) _letter(i)],
                          ),
                        ),
                        Opacity(
                          opacity: _part(0.45, 0.6),
                          child: Text(context.l10n.gameTableroCompletado,
                              style: TextStyle(
                                  fontFamily: CandyFonts.display,
                                  fontSize: 30,
                                  color: Colors.white,
                                  shadows: candyTextShadow)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.08,
                numberOfParticles: 18,
                gravity: 0.25,
                colors: const [
                  CandyColors.gold,
                  CandyColors.pink,
                  CandyColors.blue,
                  CandyColors.green,
                  CandyColors.orange,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Each letter drops in a moment after the previous one and keeps waving.
  Widget _letter(int i) {
    final from = 0.1 + i * 0.022;
    final enter = Curves.elasticOut.transform(_part(from, from + 0.25));
    final wave = math.sin(_party.value * 22 - i * 0.6) * 6 * _part(0.55, 0.7);
    final color = const [CandyColors.gold, CandyColors.pink, CandyColors.blue, CandyColors.green, CandyColors.orange][i % 5];
    return Transform.translate(
      offset: Offset(0, wave),
      child: Transform.scale(
        scale: enter,
        child: Stack(
          children: [
            // White outline behind the coloured letter.
            Text(_word[i],
                style: TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 72,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 9
                      ..strokeJoin = StrokeJoin.round
                      ..color = Colors.white)),
            Text(_word[i], style: TextStyle(fontFamily: CandyFonts.display, fontSize: 72, color: color)),
          ],
        ),
      ),
    );
  }
}
