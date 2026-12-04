import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Places the scoreboard, the board and its controls. Tall areas stack them; on
/// wide ones the board keeps the full height and the scoreboard heads the
/// control column, so nothing is left alone in a corner.
class GameAreaLayout extends StatelessWidget {
  final Widget? header;
  final Widget board;
  final Widget controls;

  const GameAreaLayout({super.key, this.header, required this.board, required this.controls});

  /// True inside a layout that put the controls beside the board.
  static bool isWide(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Wide>() != null;

  /// Widest the game screen content may grow for the current orientation.
  static double maxContentWidth(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape ? 1200 : 700;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > constraints.maxHeight) {
          // The screen margins only matter when this is the whole screen.
          final framed = header != null;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: board),
              SizedBox(
                width: math.min(420, constraints.maxWidth * 0.45),
                child: Padding(
                  padding: framed ? const EdgeInsets.fromLTRB(0, 8, 14, 8) : EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (header != null) header!,
                      Expanded(child: _Wide(child: controls)),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        // The controls take what they need; the rest belongs to the board.
        final controlsHeight = (constraints.maxHeight * 0.38).clamp(250.0, 360.0);
        return Column(
          children: [
            if (header != null)
              Padding(padding: const EdgeInsets.fromLTRB(10, 6, 10, 6), child: header),
            Expanded(child: board),
            SizedBox(height: controlsHeight, child: controls),
          ],
        );
      },
    );
  }
}

/// Marks the side column, so its content can order itself for it.
class _Wide extends InheritedWidget {
  const _Wide({required super.child});

  @override
  bool updateShouldNotify(_Wide old) => false;
}
