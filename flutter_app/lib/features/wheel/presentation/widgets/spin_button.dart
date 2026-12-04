import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';

class SpinButton extends StatelessWidget {
  final bool canSpin;
  final bool spinning;
  final VoidCallback onSpin;

  const SpinButton({
    super.key,
    required this.canSpin,
    required this.spinning,
    required this.onSpin,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: CandyButton(
        label: spinning ? 'GIRANDO...' : '¡GIRAR!',
        color: CandyColors.green,
        height: 60,
        fontSize: 24,
        expand: true,
        onPressed: canSpin && !spinning ? onSpin : null,
      ),
    );
  }
}
