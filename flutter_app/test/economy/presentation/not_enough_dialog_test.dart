import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/presentation/not_enough_dialog.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_app/ui/currency/currency_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Future<void> open(WidgetTester tester, CurrencyType currency, {Size size = const Size(360, 640), bool fromWheel = false}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
              onPressed: () => showNotEnough(context, currency: currency, missing: 35, fromWheel: fromWheel), child: const Text('abrir')),
        ),
      ),
      GoRoute(path: '/lucky-wheel', builder: (_, _) => const Text('la ruleta')),
    ]);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  for (final (currency, name) in [(CurrencyType.gems, 'GEMAS'), (CurrencyType.tokens, 'FICHAS')]) {
    testWidgets('says how many $name are missing', (tester) async {
      await open(tester, currency);
      expect(find.text('Te faltan 35 $name'), findsOneWidget);
    });
  }

  testWidgets('real money is announced but cannot be pressed yet', (tester) async {
    await open(tester, CurrencyType.gems);
    final buy = tester.widget<CandyButton>(find.widgetWithText(CandyButton, 'COMPRAR · PRONTO'));
    expect(buy.onPressed, isNull);
  });

  testWidgets('offers the free way: the wheel', (tester) async {
    await open(tester, CurrencyType.tokens);
    await tester.tap(find.text('GANAR EN LA RULETA'));
    await tester.pumpAndSettle();
    expect(find.text('la ruleta'), findsOneWidget);
  });

  testWidgets('asked from the wheel, it does not send you to the wheel', (tester) async {
    await open(tester, CurrencyType.tokens, fromWheel: true);
    expect(find.text('GANAR EN LA RULETA'), findsNothing);
  });

  testWidgets('can be closed, and fits a phone sideways', (tester) async {
    await open(tester, CurrencyType.gems, size: const Size(640, 340));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Ahora no'));
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();
    expect(find.text('Te faltan 35 GEMAS'), findsNothing);
  });
}
