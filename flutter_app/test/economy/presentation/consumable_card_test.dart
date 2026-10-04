import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/domain/consumable_purchase.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/economy/presentation/widgets/consumable_card.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

/// Pumps [widget] and lets the entrance animation (and its timer) finish.
Future<void> pumpHost(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump(const Duration(seconds: 1));
}

ConsumableCard card(
  ConsumableType type,
  Wallet wallet, {
  void Function(ShopConsumable)? onBuy,
  void Function(ShopConsumable, PurchaseOutcome)? onRefused,
}) =>
    ConsumableCard(
      type: type,
      offers: ShopCatalog.offersFor(type),
      wallet: wallet,
      onBuy: onBuy ?? (_) {},
      onRefused: onRefused ?? (_, _) {},
    );

void main() {
  testWidgets('shows name, description, stock and every offer price', (tester) async {
    final wallet = const Wallet(tokens: 100).withConsumable(ConsumableType.hint, 3);
    await pumpHost(tester, host(card(ConsumableType.hint, wallet)));

    expect(find.text('Pista'), findsOneWidget);
    expect(find.text('1 pista instantánea'), findsOneWidget);
    expect(find.text('3/30'), findsOneWidget);
    for (final id in ['hint_1', 'hint_5', 'hint_15']) {
      expect(find.byKey(ValueKey('offer_$id')), findsOneWidget, reason: id);
    }
    expect(find.text('8'), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
    expect(find.text('90'), findsOneWidget);
  });

  testWidgets('shows the discount of packs', (tester) async {
    await pumpHost(tester, host(card(ConsumableType.hint, const Wallet(tokens: 100))));
    // 32 for 5 instead of 40 = 20 % off; 90 for 15 instead of 120 = 25 % off.
    expect(find.text('-20%'), findsOneWidget);
    expect(find.text('-25%'), findsOneWidget);
  });

  testWidgets('a token offer shows the token icon, a gem offer the gem icon', (tester) async {
    await pumpHost(tester, host(Column(children: [
      card(ConsumableType.hint, const Wallet(tokens: 100)),
      card(ConsumableType.revive, const Wallet(gems: 100)),
    ])));
    expect(
      find.descendant(of: find.byKey(const ValueKey('offer_hint_1')), matching: find.byIcon(Icons.water_drop)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('offer_revive')), matching: find.byIcon(Icons.diamond)),
      findsOneWidget,
    );
  });

  testWidgets('tapping an affordable offer calls onBuy', (tester) async {
    ShopConsumable? bought;
    await pumpHost(tester, host(card(
      ConsumableType.hint,
      const Wallet(tokens: 100),
      onBuy: (o) => bought = o,
    )));
    await tester.tap(find.byKey(const ValueKey('offer_hint_5')));
    expect(bought?.id, 'hint_5');
  });

  testWidgets('an unaffordable offer does not buy and reports insufficient funds', (tester) async {
    ShopConsumable? bought;
    PurchaseOutcome? refused;
    await pumpHost(tester, host(card(
      ConsumableType.hint,
      const Wallet(tokens: 10),
      onBuy: (o) => bought = o,
      onRefused: (o, outcome) => refused = outcome,
    )));
    await tester.tap(find.byKey(const ValueKey('offer_hint_5')));
    expect(bought, isNull);
    expect(refused, PurchaseOutcome.insufficientFunds);
  });

  testWidgets('at the cap the card says it is full and nothing can be bought', (tester) async {
    ShopConsumable? bought;
    PurchaseOutcome? refused;
    final wallet = const Wallet(tokens: 999).withConsumable(ConsumableType.hint, 30);
    await pumpHost(tester, host(card(
      ConsumableType.hint,
      wallet,
      onBuy: (o) => bought = o,
      onRefused: (o, outcome) => refused = outcome,
    )));
    expect(find.text('LLENO'), findsOneWidget);
    expect(find.text('30/30'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('offer_hint_1')));
    expect(bought, isNull);
    expect(refused, PurchaseOutcome.inventoryFull);
  });

  testWidgets('a pack that does not fit is refused but a single unit is allowed', (tester) async {
    ShopConsumable? bought;
    PurchaseOutcome? refused;
    final wallet = const Wallet(tokens: 999).withConsumable(ConsumableType.hint, 28);
    await pumpHost(tester, host(card(
      ConsumableType.hint,
      wallet,
      onBuy: (o) => bought = o,
      onRefused: (o, outcome) => refused = outcome,
    )));
    await tester.tap(find.byKey(const ValueKey('offer_hint_5')));
    expect(bought, isNull);
    expect(refused, PurchaseOutcome.inventoryFull);
    await tester.tap(find.byKey(const ValueKey('offer_hint_1')));
    expect(bought?.id, 'hint_1');
  });

  testWidgets('lays out on a narrow phone screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpHost(tester, host(Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        for (final type in ConsumableType.values)
          card(type, const Wallet(tokens: 999, gems: 999)),
      ]),
    )));
    // A RenderFlex overflow would be reported as an exception by the test binding.
    expect(tester.takeException(), isNull);
  });
}
