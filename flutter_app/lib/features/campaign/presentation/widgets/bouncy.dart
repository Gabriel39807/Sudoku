import 'package:flutter/material.dart';

/// A gentle hop and squash that says "tap me". Only the layer moves.
class Bouncy extends StatefulWidget {
  final Widget child;
  const Bouncy({super.key, required this.child});

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> with SingleTickerProviderStateMixin {
  late final AnimationController _hop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _hop.stop();
    } else if (!_hop.isAnimating) {
      _hop.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.08).animate(CurvedAnimation(parent: _hop, curve: Curves.easeInOut)),
        child: RepaintBoundary(child: widget.child),
      );
}
