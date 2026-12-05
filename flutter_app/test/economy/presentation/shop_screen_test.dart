import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens the shop with [wallet] saved, waits for it to load and scrolls to
/// the consumable [offerKey].
Future<ProviderContainer> openShop(
  WidgetTester tester,
  Wallet wallet, {
  required String offerKey,
}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(wallet.toJson()),
  });
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: ShopScreen()),
  ));
  await container.read(walletProvider.notifier).ready;
  await tester.pump(const Duration(seconds: 1));
  await tester.tap(find.text('OBJETOS'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.scrollUntilVisible(
    find.byKey(ValueKey('offer_$offerKey')),
    300,
    scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
  );
  await tester.pump(const Duration(seconds: 1));
  return container;
}

void main() {
  testWidgets('buying a pack with tokens updates the wallet and confirms', (tester) async {
    final container = await openShop(tester, const Wallet(tokens: 50), offerKey: 'hint_5');
    await tester.tap(find.byKey(const ValueKey('offer_hint_5')));
    await tester.pump(const Duration(milliseconds: 300));

    final wallet = container.read(walletProvider);
    expect(wallet.tokens, 18);
    expect(wallet.hintConsumables, 5);
    expect(find.text('+5 Pistas · tienes 5/30'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('buying a premium consumable pays with gems', (tester) async {
    final container = await openShop(tester, const Wallet(gems: 40, tokens: 5), offerKey: 'revive');
    await tester.tap(find.byKey(const ValueKey('offer_revive')));
    await tester.pump(const Duration(milliseconds: 300));

    final wallet = container.read(walletProvider);
    expect(wallet.gems, 15);
    expect(wallet.tokens, 5);
    expect(wallet.reviveConsumables, 1);
    expect(find.text('+1 Revivir · tienes 1/3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('an unaffordable offer explains why and charges nothing', (tester) async {
    final container = await openShop(tester, const Wallet(gems: 20), offerKey: 'revive');
    await tester.tap(find.byKey(const ValueKey('offer_revive')));
    await tester.pump(const Duration(milliseconds: 300));

    final wallet = container.read(walletProvider);
    expect(wallet.gems, 20);
    expect(wallet.reviveConsumables, 0);
    expect(find.text('Te faltan 5 GEMAS para comprar Revivir'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('an offer at the cap explains why and charges nothing', (tester) async {
    final wallet = const Wallet(gems: 500).withConsumable(ConsumableType.revive, 3);
    final container = await openShop(tester, wallet, offerKey: 'revive');
    await tester.tap(find.byKey(const ValueKey('offer_revive')));
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(walletProvider).gems, 500);
    expect(find.text('Ya tienes el máximo de Revivir (3/3)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
