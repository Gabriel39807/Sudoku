import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Every so often the child shakes, as if something inside wanted out.
class Wiggle extends StatefulWidget {
  final bool strong;
  final Widget child;

  const Wiggle({super.key, required this.child, this.strong = false});

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _clock,
        child: RepaintBoundary(child: widget.child),
        builder: (context, child) {
          // Shake during the first third, rest the others.
          final t = _clock.value * 3;
          final angle = t < 1 ? math.sin(t * math.pi * 6) * math.sin(t * math.pi) : 0.0;
          return Transform.rotate(angle: angle * (widget.strong ? 0.2 : 0.1), child: child);
        },
      );
}
