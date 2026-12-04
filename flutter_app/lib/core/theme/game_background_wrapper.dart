import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/customization/application/customization_provider.dart';
import 'landscape_painter.dart';

/// Draws [child] over the landscape of the background the player chose.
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
      child: child,
    );
  }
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
