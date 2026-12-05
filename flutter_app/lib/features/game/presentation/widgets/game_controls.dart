import 'package:flutter/material.dart';

import 'game_area_layout.dart';

/// The help buttons and the number pad. Held upright the helps go above the
/// numbers; sideways the numbers go first and the helps close the column.
class GameControls extends StatelessWidget {
  final Widget actions;
  final Widget keypad;

  /// Occasional button (autocomplete), always between the two.
  final Widget? extra;

  const GameControls({super.key, required this.actions, required this.keypad, this.extra});

  @override
  Widget build(BuildContext context) {
    final extraRow = extra == null
        ? null
        : Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: extra);
    if (GameAreaLayout.isWide(context)) {
      return Column(
        children: [
          const SizedBox(height: 10),
          Expanded(child: keypad),
          if (extraRow != null) extraRow,
          const SizedBox(height: 10),
          actions,
        ],
      );
    }
    return Column(
      children: [
        const SizedBox(height: 8),
        actions,
        if (extraRow != null) extraRow,
        Expanded(
          child: Padding(
            // The extra button borrows the bottom margin from the keys.
            padding: EdgeInsets.only(left: 16, right: 16, bottom: extra == null ? 24 : 4),
            child: keypad,
          ),
        ),
      ],
    );
  }
}
