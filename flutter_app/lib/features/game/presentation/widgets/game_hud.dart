import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../../l10n/l10n.dart';

/// Spanish name of a difficulty id.
String difficultyLabel(String id) =>
    {
      'easy':  currentL10n.gameFacil,
      'intermediate':  currentL10n.gameIntermedio,
      'evil':  currentL10n.gameMalvado,
      'daily':  currentL10n.gameDiario,
      'medium':  currentL10n.gameMedio,
      'hard':  currentL10n.gameDificil,
      'expert':  currentL10n.gameExperto,
      'extreme':  currentL10n.gameExtremo,
      'master':  currentL10n.gameMaestro,
      'mythic':  currentL10n.statsMitico,
    }[id.toLowerCase()] ??
    id.toUpperCase();

/// Header shared by every game mode: where you are, the clock and the way out.
class GameHud extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? caption;
  final bool highlightCaption;
  final Color color;
  final Widget? clock;
  final VoidCallback onExit;

  const GameHud({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.onExit,
    this.caption,
    this.highlightCaption = false,
    this.color = CandyColors.pink,
    this.clock,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Tooltip(
              message: context.l10n.gameSalir,
              child: GestureDetector(
                onTap: onExit,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CandyColors.red,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [BoxShadow(color: Color(0x80200A52), offset: Offset(0, 4))],
                  ),
                  child: const Icon(Icons.logout_rounded, size: 22, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(eyebrow,
                        style: TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 11,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w900,
                            color: CandyColors.gold,
                            shadows: candyTextShadow)),
                    CandyBanner(title, color: color, fontSize: 17),
                    if (caption != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(caption!,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: highlightCaption ? Colors.orangeAccent : Colors.white)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            clock ?? const SizedBox(width: 44),
          ],
        ),
      ),
    );
  }
}

/// The clock as a candy pill. [urgent] turns it red and [critical] makes it beat.
class GameClock extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool urgent;
  final bool critical;

  const GameClock({
    super.key,
    required this.text,
    this.icon = Icons.timer_outlined,
    this.urgent = false,
    this.critical = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget digits = Text(
      text,
      style: TextStyle(
        fontFamily: CandyFonts.display,
        fontWeight: FontWeight.w900,
        fontSize: urgent ? 20 : 17,
        color: urgent ? Colors.redAccent : Colors.white,
      ),
    );
    if (critical) {
      digits = digits.animate(onPlay: (c) => c.repeat(reverse: true)).scale(
            begin: const Offset(1, 1),
            end: const Offset(1.15, 1.15),
            duration: 450.ms,
          );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xCC200A52),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: urgent ? Colors.redAccent : CandyColors.gold, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: urgent ? Colors.redAccent : CandyColors.gold),
          const SizedBox(width: 4),
          digits,
        ],
      ),
    );
  }
}

/// The card that holds the header of a game and its figures together.
class GameScoreboard extends StatelessWidget {
  final Widget header;
  final Widget stats;

  const GameScoreboard({super.key, required this.header, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      decoration: BoxDecoration(
        color: const Color(0xB3200A52),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [header, stats],
      ),
    );
  }
}

/// One named figure of the game.
class GameStat {
  final String label;
  final String value;
  final Color color;

  const GameStat(this.label, this.value, {this.color = CandyColors.blue});
}

/// The figures in equal tiles across the whole width.
class GameStatsRow extends StatelessWidget {
  final List<GameStat> stats;

  const GameStatsRow(this.stats, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        children: [
          for (final stat in stats)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                      stat.color.withValues(alpha: 0.7), const Color(0xFF200A52)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                ),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(stat.label,
                          style: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                              color: Colors.white70)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(stat.value,
                          style: TextStyle(
                              fontFamily: CandyFonts.display,
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
