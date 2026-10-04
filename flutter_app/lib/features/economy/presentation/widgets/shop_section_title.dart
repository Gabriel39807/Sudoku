import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ShopSectionTitle extends StatelessWidget {
  final String title;
  const ShopSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white54,
          letterSpacing: 2,
        )).animate().fade(duration: 300.ms);
  }
}
