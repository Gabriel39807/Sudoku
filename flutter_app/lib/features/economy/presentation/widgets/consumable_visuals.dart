import 'package:flutter/material.dart';
import '../../domain/consumable_type.dart';

/// Icon and accent color used to draw a consumable in the shop.
class ConsumableVisual {
  final IconData icon;
  final Color color;

  const ConsumableVisual(this.icon, this.color);

  static ConsumableVisual of(ConsumableType type) => switch (type) {
        ConsumableType.hint => const ConsumableVisual(Icons.lightbulb_outline_rounded, Color(0xFFFFB300)),
        ConsumableType.advancedNote => const ConsumableVisual(Icons.edit_note_rounded, Color(0xFF3498DB)),
        ConsumableType.streakShield => const ConsumableVisual(Icons.shield_outlined, Color(0xFFE91E63)),
        ConsumableType.errorCheck => const ConsumableVisual(Icons.rule_rounded, Color(0xFFFF7043)),
        ConsumableType.eagleEye => const ConsumableVisual(Icons.visibility_outlined, Color(0xFF26C6DA)),
        ConsumableType.errorShield => const ConsumableVisual(Icons.gpp_good_outlined, Color(0xFF66BB6A)),
        ConsumableType.timeFreeze => const ConsumableVisual(Icons.ac_unit_rounded, Color(0xFF4FC3F7)),
        ConsumableType.revive => const ConsumableVisual(Icons.favorite_rounded, Color(0xFFEF5350)),
      };
}
