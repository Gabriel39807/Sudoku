import 'package:flutter/material.dart';
import '../../../../shared/rarity.dart';
import '../../../../shared/widgets/candy.dart';

class RarityChip extends StatelessWidget {
  final Rarity rarity;
  const RarityChip({super.key, required this.rarity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: CandyColors.darken(rarity.color, 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(rarity.label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
    );
  }
}
