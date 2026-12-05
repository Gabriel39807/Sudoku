import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_app/features/economy/presentation/widgets/consumable_card.dart';
import 'package:flutter_app/features/economy/presentation/widgets/pack_carousel.dart';
import 'package:flutter_app/features/economy/presentation/widgets/pack_cover.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester tester, Size size) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ShopScreen())));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

double _page(WidgetTester tester) => tester
    .widget<PageView>(find.descendant(
        of: find.byType(PackCarousel), matching: find.byType(PageView)))
    .controller!
    .page!;

void main() {
  testWidgets('the carousel moves on its own and wraps around', (tester) async {
    await _open(tester, const Size(360, 780));
    final start = _page(tester).round();

    for (var step = 1; step <= 3; step++) {
      // Wait for the next turn, frame by frame, then let it settle.
      for (var i = 0; i < 60 && _page(tester) <= start + step - 1; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      expect(_page(tester).round(), start + step);
    }
    await _close(tester);
  });

  testWidgets('it waits while the player is touching it', (tester) async {
    await _open(tester, const Size(360, 780));
    final start = _page(tester).round();
    final finger = await tester.startGesture(tester.getCenter(find.byType(PackCarousel)));
    await tester.pump(PackCarousel.autoAdvance * 2);
    expect(_page(tester).round(), start);
    await finger.up();
    await _close(tester);
  });

  testWidgets('packs have drawn covers', (tester) async {
    await _open(tester, const Size(800, 1200));
    expect(find.byType(PackCover), findsWidgets);
    await _close(tester);
  });

  testWidgets('a wide screen is used: consumables sit side by side', (tester) async {
    await _open(tester, const Size(1138, 711));
    await tester.tap(find.text('OBJETOS'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('CONSUMIBLES'), 300, scrollable: list);
    await tester.drag(list, const Offset(0, -300));
    await tester.pump(const Duration(seconds: 1));
    final cards = find.byType(ConsumableCard);
    final tops = [for (var i = 0; i < cards.evaluate().length; i++) tester.getTopLeft(cards.at(i)).dy];
    expect(tops.toSet().length, lessThan(tops.length));
    expect(tester.takeException(), isNull);
    await _close(tester);
  });
}
