import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/presentation/chest_modal.dart';
import 'package:flutter_app/features/campaign/presentation/chest_unlock_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'world_map_test.dart' show close, saved, settle, skipShow;

/// A button that does what leaving a won level does.
Future<void> _finish(WidgetTester tester, {required int level, required int done}) async {
  SharedPreferences.setMockInitialValues(saved(done));
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      home: Consumer(
        builder: (context, ref, _) => TextButton(
          onPressed: () => offerChests(context, ref, level),
          child: const Text('seguir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('seguir'));
  await settle(tester);
}

void main() {
  testWidgets('reaching a chest unlocks it and it can be opened right away', (tester) async {
    await _finish(tester, level: 10, done: 10);
    expect(find.text('¡COFRE DESBLOQUEADO!'), findsOneWidget);
    await tester.tap(find.text('ABRIR AHORA'));
    await settle(tester);
    expect(find.byType(ChestOpenModal), findsOneWidget);
    await skipShow(tester);
    await tester.tap(find.text('RECOGER'));
    await settle(tester);
    expect(find.byType(ChestUnlockScreen), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('adventure_chests'), contains('s1_mini'));
    await close(tester);
  });

  testWidgets('the chest can be left for later without losing it', (tester) async {
    await _finish(tester, level: 10, done: 10);
    await tester.tap(find.text('Más tarde'));
    await settle(tester);
    expect(find.byType(ChestUnlockScreen), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('adventure_chests') ?? '', isNot(contains('s1_mini')));
    await close(tester);
  });

  testWidgets('a level without a chest shows nothing', (tester) async {
    await _finish(tester, level: 9, done: 9);
    expect(find.byType(ChestUnlockScreen), findsNothing);
    await close(tester);
  });
}
