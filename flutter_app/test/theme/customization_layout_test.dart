import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/customization/application/customization_provider.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/player_profile_avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _open(WidgetTester tester, Size size, {int tab = 0}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: CustomizationScreen(initialTab: tab)),
  ));
  await tester.pump(const Duration(seconds: 2));
  return container;
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  const preview = ValueKey('avatar-preview');

  testWidgets('on a tablet the preview sits beside the catalogue', (tester) async {
    // The owner's tablet sideways; upright the preview goes on top.
    await _open(tester, const Size(1138, 711));
    expect(tester.getSize(find.byKey(preview)).width, lessThan(320));
    expect(find.text('COMUNES'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('on a phone the preview sits on top', (tester) async {
    await _open(tester, const Size(360, 780));
    expect(tester.getSize(find.byKey(preview)).width, greaterThan(300));
    expect(find.byType(PlayerProfileAvatar), findsWidgets);
    await _close(tester);
  });

  testWidgets('every tab is reachable and a palette can still be chosen', (tester) async {
    final container = await _open(tester, const Size(900, 1200));
    for (final label in ['Marcos', 'Tablero', 'Fondos', 'Estilo', 'Paletas']) {
      await tester.tap(find.text(label));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('PALETAS DE COLOR'), findsOneWidget);
    // A free one: locked palettes are tested with the unlock rules.
    final other = AppPalette.all[1];
    await tester.tap(find.text(other.label));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(customizationProvider).palette, other);
    await _close(tester);
  });
}
