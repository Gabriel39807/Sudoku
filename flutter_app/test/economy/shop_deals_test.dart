import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/daily_deals.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/economy/presentation/look_purchase.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_app/features/economy/presentation/widgets/inventory_panel.dart';
import 'package:flutter_app/features/cosmetics/domain/unlock_reward.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const MaterialApp(home: ShopScreen())));
  await tester.pump(const Duration(seconds: 1));
  return container;
}

Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('the deals of a day are fixed, discounted and change the next day', () {
    final today = DailyDeals.of(DateTime(2026, 12, 5, 9));
    expect(today, hasLength(4));
    expect(DailyDeals.of(DateTime(2026, 12, 5, 23)).map((d) => d.id), today.map((d) => d.id));
    expect(DailyDeals.of(DateTime(2026, 12, 6)).map((d) => d.id), isNot(today.map((d) => d.id)));
    for (final deal in today) {
      expect(LookUnlocks.of(deal.kind, deal.id).gems, deal.fullPrice);
      expect(deal.price, lessThan(deal.fullPrice));
    }
  });

  testWidgets('buying a look asks first, then plays the unlock animation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = await open(tester);
    await container.read(walletProvider.notifier).addGems(10000);
    await tester.pump();
    final deal = DailyDeals.of(DateTime.now()).first;
    await tester.scrollUntilVisible(find.byKey(ValueKey('deal_${deal.id}')), 200,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.byKey(ValueKey('deal_${deal.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('deal_${deal.id}')));
    await wait(tester);
    expect(find.byType(LookBuyDialog), findsOneWidget);
    await tester.tap(find.text('COMPRAR'));
    await wait(tester);
    expect(find.byType(CosmeticUnlockModalContent), findsOneWidget);
    expect(container.read(walletProvider).gems, 10000 - deal.price);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the shop shows real money packs as coming soon and the backpack', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester);
    await tester.scrollUntilVisible(find.text('GEMAS Y FICHAS'), 300, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.scrollUntilVisible(find.text('PRÓXIMAMENTE').first, 200, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('OBJETOS'));
    await wait(tester);
    expect(find.byType(InventoryPanel), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
