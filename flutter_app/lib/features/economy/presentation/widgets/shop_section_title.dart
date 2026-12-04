import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/widgets/candy.dart';

class ShopSectionTitle extends StatelessWidget {
  final String title;
  final Color color;
  const ShopSectionTitle({super.key, required this.title, this.color = CandyColors.pink});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CandyBanner(title, color: color, fontSize: 17),
    ).animate().fade(duration: 300.ms);
  }
}
