import 'package:flutter/material.dart';

/// A block designed for a phone that grows to use a bigger screen and shrinks
/// when it does not fit.
class ScaledBlock extends StatelessWidget {
  /// Design width of [child].
  final double width;
  final Widget child;

  /// Where the block sits when there is room to spare.
  final Alignment alignment;

  const ScaledBlock({super.key, required this.width, required this.child, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final maxScale = tablet ? 1.6 : 1.0;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width * maxScale),
        // Expanded on purpose: a FittedBox under loose constraints never grows.
        child: SizedBox.expand(
          child: FittedBox(
            alignment: alignment,
            fit: tablet ? BoxFit.contain : BoxFit.scaleDown,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );
  }
}
