import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../../l10n/l10n.dart';

/// Gems and tokens for real money. Nothing is sold or granted here until the
/// store billing is set up, so no price is promised either.
class GemStore extends StatelessWidget {
  const GemStore({super.key});

  static List<(String, String, IconData, Color)> get _packs => [
    ( currentL10n.economyPunadoDeGemas,  currentL10n.economyT300Gemas, Icons.diamond, CandyColors.pink),
    ( currentL10n.economyCofreDeGemas,  currentL10n.economyT1500Gemas, Icons.diamond, CandyColors.purple),
    ( currentL10n.economyMontanaDeGemas,  currentL10n.economyT5000Gemas, Icons.diamond, CandyColors.orange),
    ( currentL10n.economyBolsaDeFichas,  currentL10n.economyT500Fichas, Icons.water_drop, CandyColors.blue),
    ( currentL10n.economyPackInicial,  currentL10n.economyT500Gemas200Fichas, Icons.redeem, CandyColors.green),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth / 200).floor().clamp(2, 5);
        final width = ((box.maxWidth - 12 * (columns - 1)) / columns).floorToDouble();
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (name, content, icon, color) in _packs)
              SizedBox(
                width: width,
                child: CandyPanel(
                  accent: color,
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Icon(icon, size: 48, color: Colors.white),
                      FittedBox(
                          child: Text(name,
                              style: TextStyle(
                                  fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white))),
                      FittedBox(
                          child: Text(content,
                              style: const TextStyle(color: CandyColors.gold, fontWeight: FontWeight.w900))),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                              content: Text(context.l10n.economyLasComprasConDinero))),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(99)),
                          child: FittedBox(
                              child: Text(context.l10n.campaignProximamente,
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
