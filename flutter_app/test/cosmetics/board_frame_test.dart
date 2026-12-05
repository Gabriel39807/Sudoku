import 'package:flutter/material.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetics_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _all = GemFrameStyle.all;

void main() {
  test('there is a wide catalogue in every rarity', () {
    expect(_all.length, greaterThanOrEqualTo(80));
    expect(_all.map((f) => f.id).toSet().length, _all.length);
    expect(_all.map((f) => f.name).toSet().length, _all.length);
    for (final rarity in Rarity.values) {
      expect(_all.where((f) => f.rarity == rarity).length, greaterThanOrEqualTo(8), reason: rarity.name);
    }
    expect(_all.map((f) => f.motif).toSet(), BoardMotif.values.toSet());
    expect(_all.map((f) => (f.motif, f.base, f.light, f.moving)).toSet().length, _all.length);
    for (final f in _all.where((f) => f.rarity.index >= Rarity.legendary.index)) {
      expect(f.moving, isTrue, reason: f.id);
    }
  });

  testWidgets('every drawn frame can be chosen', (tester) async {
    final frames = await tester.runAsync(FrameCatalog.loadAll);
    final ids = frames!.map((f) => f.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, containsAll(_all.map((f) => f.id)));
    expect(ids.first, 'default');
  });

  testWidgets('every frame paints, and only the moving ones animate', (tester) async {
    for (final f in _all) {
      await tester.pumpWidget(MaterialApp(home: Center(child: SizedBox.square(dimension: 360, child: GemFrame(style: f)))));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull, reason: f.id);
      expect(tester.hasRunningAnimations, f.moving, reason: f.id);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('board frames have their own view with filters and can be equipped', (tester) async {
    // Owned already: how pieces are unlocked is tested on its own.
    SharedPreferences.setMockInitialValues({
      'kept_looks': [LookUnlocks.key(LookKind.boardFrame, _all.firstWhere((f) => f.group == BoardFrameGroup.nature).id)],
    });
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CustomizationScreen(initialTab: 0)),
    ));
    await tester.runAsync(FrameCatalog.loadAll);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Tablero'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    for (final label in ['Todos', 'Animados', 'Naturaleza', 'Elementos']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Naturaleza'));
    await tester.pump(const Duration(seconds: 1));
    final first = _all.where((f) => f.group == BoardFrameGroup.nature).first;
    await tester.tap(find.text(first.name));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(cosmeticsProvider).selectedFrame.id, first.id);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
