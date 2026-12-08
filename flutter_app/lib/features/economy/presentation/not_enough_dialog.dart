import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/candy.dart';
import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../../../l10n/l10n.dart';

/// There is no real-money store yet: its button is announced but disabled.
/// When it exists, turn this on and send the button to the store.
const realMoneyStoreEnabled = false;

/// Shown whenever gems or tokens are not enough to buy something.
Future<void> showNotEnough(
  BuildContext context, {
  required CurrencyType currency,
  required int missing,
  String? message,
  bool fromWheel = false,
}) {
  final router = GoRouter.maybeOf(context);
  return showDialog<void>(
    context: context,
    builder: (dialog) {
      void go(String route) {
        Navigator.pop(dialog);
        router?.push(route);
      }

      final gems = currency == CurrencyType.gems;
      return Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: CandyPanel(
            accent: CandyColors.gold,
            padding: const EdgeInsets.all(18),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(child: CandyBanner(context.l10n.economyCasiLoTienes, fontSize: 20)),
                  const SizedBox(height: 14),
                  Icon(gems ? Icons.diamond : Icons.water_drop,
                          size: 72, color: gems ? CandyColors.pink : CandyColors.blue)
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.elasticOut, begin: const Offset(0.3, 0.3)),
                  const SizedBox(height: 10),
                  Text(
                    message ??  context.l10n.economyTeFaltan(missing, CurrencyAssets.labelFor(currency)),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 22,
                        color: Colors.white,
                        shadows: candyTextShadow),
                  ),
                  const SizedBox(height: 16),
                  if (!fromWheel) ...[
                    CandyButton(
                      label: context.l10n.economyGanarEnLaRuleta,
                      color: CandyColors.green,
                      expand: true,
                      fontSize: 16,
                      onPressed: () => go('/lucky-wheel'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  CandyButton(
                    label: realMoneyStoreEnabled ? context.l10n.economyComprar : context.l10n.economyComprarPronto,
                    color: CandyColors.purple,
                    expand: true,
                    fontSize: 16,
                    onPressed: realMoneyStoreEnabled ? () => go('/shop') : null,
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: Text(context.l10n.economyAhoraNo, style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
