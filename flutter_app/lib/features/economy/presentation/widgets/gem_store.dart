import 'package:flutter/material.dart';

import '../../../../shared/widgets/candy.dart';

/// Gems and tokens for real money. Nothing is sold or granted here until the
/// store billing is set up, so no price is promised either.
class GemStore extends StatelessWidget {
  const GemStore({super.key});

  static const _packs = [
    ('Puñado de gemas', '300 gemas', Icons.diamond, CandyColors.pink),
    ('Cofre de gemas', '1500 gemas', Icons.diamond, CandyColors.purple),
    ('Montaña de gemas', '5000 gemas', Icons.diamond, CandyColors.orange),
    ('Bolsa de fichas', '500 fichas', Icons.water_drop, CandyColors.blue),
    ('Pack inicial', '500 gemas + 200 fichas', Icons.redeem, CandyColors.green),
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
                              style: const TextStyle(
                                  fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white))),
                      FittedBox(
                          child: Text(content,
                              style: const TextStyle(color: CandyColors.gold, fontWeight: FontWeight.w900))),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(
                              content: Text('Las compras con dinero real todavía no están activas'))),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(99)),
                          child: const FittedBox(
                              child: Text('PRÓXIMAMENTE',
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
