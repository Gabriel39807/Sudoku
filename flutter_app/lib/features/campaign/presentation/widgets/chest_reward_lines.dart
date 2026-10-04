import 'package:flutter/material.dart';

import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../domain/chest.dart';

/// One line of what a chest gave.
class ChestLine {
  final IconData icon;
  final String text;
  final Color color;

  const ChestLine(this.icon, this.text, this.color);
}

/// The player-visible lines of what opening a chest really gave: its amounts
/// (with the inventory cap applied), the cosmetic or the gems of a duplicate,
/// and the note about a guaranteed Epic.
List<ChestLine> chestRewardLines(ChestResult result) {
  final r = result.reward;
  final lines = <ChestLine>[];
  if (r.tokens > 0) {
    lines.add(ChestLine(CurrencyAssets.iconFor(CurrencyType.tokens), '+${r.tokens} fichas',
        CurrencyAssets.colorFor(CurrencyType.tokens)));
  }
  if (r.gems > 0) {
    lines.add(ChestLine(CurrencyAssets.iconFor(CurrencyType.gems), '+${r.gems} gemas',
        CurrencyAssets.colorFor(CurrencyType.gems)));
  }
  if (r.hints > 0) {
    lines.add(ChestLine(
      Icons.lightbulb_outline,
      result.hintsAdded == 0
          ? 'Pistas: inventario lleno'
          : '+${result.hintsAdded} pistas${result.hintsCutByCap ? ' (inventario lleno)' : ''}',
      Colors.amber,
    ));
  }
  if (r.advancedNotes > 0) {
    lines.add(ChestLine(
      Icons.auto_awesome,
      result.advancedNotesAdded == 0
          ? 'Notas avanzadas: inventario lleno'
          : '+${result.advancedNotesAdded} notas avanzadas${result.notesCutByCap ? ' (inventario lleno)' : ''}',
      Colors.cyan,
    ));
  }
  if (r.spins > 0) {
    lines.add(ChestLine(Icons.casino_outlined, '+${r.spins} giros de ruleta', Colors.pinkAccent));
  }
  final cosmetic = result.cosmetic;
  if (cosmetic != null) {
    lines.add(ChestLine(Icons.palette_outlined, '${cosmetic.rarity.label} · ${cosmetic.name}', cosmetic.rarity.color));
  }
  final duplicate = result.duplicateOf;
  if (duplicate != null) {
    lines.add(ChestLine(
      Icons.palette_outlined,
      'Ya tenías ${duplicate.name}: +${result.refundGems} gemas',
      duplicate.rarity.color,
    ));
  }
  if (result.pityGuaranteed) {
    lines.add(const ChestLine(Icons.verified_outlined, 'Cofre garantizado: cosmético ÉPICO', Colors.purpleAccent));
  }
  return lines;
}
