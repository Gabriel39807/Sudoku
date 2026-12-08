import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/customization/application/customization_provider.dart';
import 'landscape_painter.dart';
import 'scenery.dart';

/// Draws [child] over the sky the player chose and the land that goes with it.
class GameBackgroundWrapper extends ConsumerWidget {
  final Widget child;

  const GameBackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bg = ref.watch(customizationProvider).background;
    return CustomPaint(
      painter: LandscapePainter(
        skyTop: bg.gradientColors.first,
        horizon: bg.gradientColors.last,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              key: const Key('scenery-land'),
              widthFactor: 1,
              heightFactor: _landHeight,
              child: IgnorePointer(
                // A touch of the horizon colour keeps skies that share a land apart.
                child: Image.asset(
                  sceneryArt(bg),
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  color: bg.gradientColors.last.withValues(alpha: 0.2),
                  colorBlendMode: BlendMode.srcATop,
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  /// Part of the screen the land may use; the rest stays open for the board.
  static const _landHeight = 0.5;
}

/// Gives every page its own landscape, so transparent scaffolds never show the
/// page underneath during a transition.
class LandscapePageTransitions extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;

  const LandscapePageTransitions(this.inner);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      GameBackgroundWrapper(child: child),
    );
  }
}
