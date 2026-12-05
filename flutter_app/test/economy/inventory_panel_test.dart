import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/presentation/widgets/inventory_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the backpack lists every consumable in use with how many are held', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: InventoryPanel())))));
    await tester.pump(const Duration(seconds: 1));
    for (final type in ConsumableType.values.where((t) => t.isForSale)) {
      expect(find.text(type.pluralLabel), findsOneWidget, reason: type.name);
    }
    expect(find.textContaining('x'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
