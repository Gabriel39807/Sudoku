import 'package:flutter/material.dart';
import '../../../../shared/rarity.dart';

class RarityChip extends StatelessWidget {
  final Rarity rarity;
  const RarityChip({super.key, required this.rarity});

  @override
  Widget build(BuildContext context) {
    final color = rarity.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(rarity.label,
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
    );
  }
}
