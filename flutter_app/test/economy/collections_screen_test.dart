import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/collections.dart';
import 'package:flutter_app/features/economy/presentation/widgets/collections_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('every collection shows its progress and opens its pieces', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: CollectionsPanel()))),
    ));
    await tester.pump(const Duration(seconds: 1));
    for (final collection in Collections.all) {
      expect(find.text(collection.name), findsOneWidget);
    }
    expect(find.text('0 / 25'), findsNWidgets(Collections.all.length));

    await tester.tap(find.text(Collections.all.first.name));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(find.text('Michi de Fresa'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
