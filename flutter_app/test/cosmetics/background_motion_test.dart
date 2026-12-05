import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/background_cosmetic.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/board_backdrop.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final all = BackgroundCatalog.all;

  test('every rarity has a good choice, with a plain classic one first', () {
    expect(all.length, greaterThanOrEqualTo(55));
    expect(all.first.id, 'classic');
    expect(all.first.unlockLevel, isNull);
    for (final rarity in Rarity.values) {
      expect(all.where((b) => b.rarity == rarity).length, greaterThanOrEqualTo(6), reason: rarity.name);
    }
  });

  test('some move, and the first ones arrive early', () {
    final moving = all.where((b) => b.motion != null).toList();
    expect(moving.length, greaterThanOrEqualTo(18));
    expect(moving.map((b) => b.motion).toSet().length, BackgroundMotion.values.length);
    expect(moving.where((b) => (b.unlockLevel ?? 99) <= 15).length, greaterThanOrEqualTo(2));
    for (final b in all.where((b) => b.rarity == Rarity.mythic)) {
      expect(b.motion, isNotNull, reason: b.id);
    }
  });

  testWidgets('motion is gentle, loops and stops when animations are off', (tester) async {
    for (final background in all.where((b) => b.motion != null)) {
      await tester.pumpWidget(MaterialApp(home: BoardBackdrop(background: background)));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull, reason: background.id);
      expect(tester.hasRunningAnimations, isTrue, reason: background.id);
      await tester.pumpWidget(const SizedBox());
    }
    // Slow enough not to pull the eye from the numbers.
    expect(BoardBackdrop.loop.inSeconds, greaterThanOrEqualTo(12));
    final snow = all.firstWhere((b) => b.motion != null);
    await tester.pumpWidget(MaterialApp(home: BoardBackdrop(background: snow, still: true)));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(data: const MediaQueryData(disableAnimations: true), child: BoardBackdrop(background: snow))));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the background can be switched off from the menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MaterialApp(home: CustomizationScreen(initialTab: 2))));
    await tester.pump(const Duration(seconds: 2));
    for (final label in ['Todos', 'Animados', 'Míos', 'Sin fondo']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    String? worn() => container.read(cosmeticInventoryProvider).equippedBackground;
    await tester.tap(find.text('Clásico').last);
    await tester.pump(const Duration(seconds: 1));
    expect(worn(), 'classic');
    await tester.tap(find.text('Sin fondo'));
    await tester.pump(const Duration(seconds: 1));
    expect(worn(), isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
