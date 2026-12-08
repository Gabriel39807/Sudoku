import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// How Gomi feels. The screens only pick one.
enum KittyMood { idle, happy, sad, cheer, sleepy }

/// Gomi, the candy kitty of the game: a glossy pink gummy with a candy-cane
/// tail. Each mood is a looping 3D animation rendered with `tool/gomi/`.
class CandyKitty extends StatelessWidget {
  final KittyMood mood;

  /// Width and height in logical pixels. It shrinks to fit a smaller space.
  final double size;

  const CandyKitty({super.key, this.mood = KittyMood.idle, this.size = 160});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: context.l10n.kittyEtiqueta,
      image: true,
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: RepaintBoundary(
            child: Image.asset(
              'assets/gomi/${mood.name}${still ? '_still' : ''}.webp',
              width: size,
              height: size,
              // The last frame stays up while the next mood loads.
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
