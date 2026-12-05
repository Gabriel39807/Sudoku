import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/presentation/shop_screen.dart';
import 'package:flutter_app/features/economy/presentation/widgets/shop_cosmetic_card.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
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

Future<void> _tab(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('the shop is built from candy ribbons, panels and buttons', (tester) async {
    await _open(tester, const Size(800, 1200));

    expect(find.widgetWithText(CandyBanner, 'TIENDA'), findsOneWidget);
    await _tab(tester, 'ESTILO');
    expect(find.widgetWithText(CandyBanner, 'FONDOS PREMIUM'), findsOneWidget);
    expect(find.byType(CandyPanel), findsWidgets);
    expect(find.widgetWithText(CandyButton, '1400'), findsWidgets);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cosmetics sit side by side, also on a phone', (tester) async {
    await _open(tester, const Size(360, 780));

    await _tab(tester, 'ESTILO');
    final cards = find.byType(ShopCosmeticCard);
    expect(tester.getTopLeft(cards.at(0)).dy, tester.getTopLeft(cards.at(1)).dy);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });
}
