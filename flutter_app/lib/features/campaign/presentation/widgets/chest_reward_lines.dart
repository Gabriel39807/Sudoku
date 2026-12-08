import 'package:flutter/material.dart';

import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../domain/chest.dart';
import '../../../../l10n/l10n.dart';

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
    lines.add(ChestLine(CurrencyAssets.iconFor(CurrencyType.tokens),  currentL10n.campaignFichas2(r.tokens),
        CurrencyAssets.colorFor(CurrencyType.tokens)));
  }
  if (r.gems > 0) {
    lines.add(ChestLine(CurrencyAssets.iconFor(CurrencyType.gems),  currentL10n.campaignGemas2(r.gems),
        CurrencyAssets.colorFor(CurrencyType.gems)));
  }
  if (r.hints > 0) {
    lines.add(ChestLine(
      Icons.lightbulb_outline,
      result.hintsAdded == 0
          ? currentL10n.campaignPistasInventarioLleno
          : result.hintsCutByCap ? currentL10n.campaignHintsAddedFull(result.hintsAdded) : currentL10n.campaignHintsAdded(result.hintsAdded),
      Colors.amber,
    ));
  }
  if (r.advancedNotes > 0) {
    lines.add(ChestLine(
      Icons.auto_awesome,
      result.advancedNotesAdded == 0
          ? currentL10n.campaignNotasAvanzadasInventarioLleno
          : result.notesCutByCap ? currentL10n.campaignNotesAddedFull(result.advancedNotesAdded) : currentL10n.campaignNotesAdded(result.advancedNotesAdded),
      Colors.cyan,
    ));
  }
  if (r.spins > 0) {
    lines.add(ChestLine(Icons.casino_outlined,  currentL10n.campaignGirosDeRuleta(r.spins), Colors.pinkAccent));
  }
  final cosmetic = result.cosmetic;
  if (cosmetic != null) {
    lines.add(ChestLine(Icons.palette_outlined, '${cosmetic.rarity.label} · ${cosmetic.name}', cosmetic.rarity.color));
  }
  final duplicate = result.duplicateOf;
  if (duplicate != null) {
    lines.add(ChestLine(
      Icons.palette_outlined,
       currentL10n.campaignYaTeniasGemas(duplicate.name, result.refundGems),
      duplicate.rarity.color,
    ));
  }
  if (result.pityGuaranteed) {
    lines.add(ChestLine(Icons.verified_outlined,  currentL10n.campaignCofreGarantizadoCosmeticoEpico, Colors.purpleAccent));
  }
  return lines;
}
