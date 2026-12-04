import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Places the board and its controls: stacked on tall areas, side by side on
/// wide ones, so the board keeps the full height in landscape.
class GameAreaLayout extends StatelessWidget {
  final Widget board;
  final Widget controls;

  const GameAreaLayout({super.key, required this.board, required this.controls});

  /// Widest the game screen content may grow for the current orientation.
  static double maxContentWidth(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape ? 1200 : 700;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > constraints.maxHeight) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: board),
              SizedBox(
                width: math.min(420, constraints.maxWidth * 0.45),
                child: controls,
              ),
            ],
          );
        }
        // The controls take what they need; the rest belongs to the board.
        final controlsHeight = (constraints.maxHeight * 0.38).clamp(250.0, 360.0);
        return Column(
          children: [
            Expanded(child: board),
            SizedBox(height: controlsHeight, child: controls),
          ],
        );
      },
    );
  }
}
