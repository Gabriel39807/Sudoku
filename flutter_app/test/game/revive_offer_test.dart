import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/game/presentation/widgets/revive_offer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  Future<bool?> answer(WidgetTester tester, String button) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showReviveDialog(context, stock: 2),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('accepting returns true', (tester) async {
    expect(await answer(tester, 'REVIVIR (2)'), isTrue);
  });

  testWidgets('declining returns false', (tester) async {
    expect(await answer(tester, 'NO, GRACIAS'), isFalse);
  });

  testWidgets('without stock it offers to buy one with gems', (tester) async {
    final (container, notifier) = (await tester.runAsync(
        () => startGame(wallet: const Wallet(gems: 100))))!;
    bool? result;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () async => result = await offerRevive(context, ref),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('COMPRAR Y REVIVIR · 25'), findsOneWidget);
    await tester.tap(find.text('NO, GRACIAS'));
    await tester.pump(const Duration(seconds: 1));
    expect(result, isFalse);
    expect(container.read(walletProvider).gems, 100);
    await tester.runAsync(() => finish(notifier));
  });
}
