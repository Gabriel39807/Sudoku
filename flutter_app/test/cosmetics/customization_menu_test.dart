import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetics_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _removed = [
  'electric_blue', 'electric_green', 'infernal_orange', 'nebula_red', 'obsidian_purple', //
  'felfire_sovereign', 'frostbite_sovereign', 'infernal_sovereign', 'void_sovereign', 'volcanic_sovereign',
];

void main() {
  test('the image frames are gone, files included', () {
    for (final id in _removed) {
      expect(GemFrameStyle.of(id), isNull, reason: id);
    }
    expect(Directory('assets/cosmetics/board_frames').existsSync(), isFalse);
    expect(Directory('assets/cosmetics/premium_frames').existsSync(), isFalse);
  });

  test('there is a crystal series, still and moving', () {
    final crystal = GemFrameStyle.all.where((f) => f.group == BoardFrameGroup.crystal).toList();
    expect(crystal.length, greaterThanOrEqualTo(16));
    expect(crystal.any((f) => f.moving), isTrue);
    expect(crystal.any((f) => !f.moving), isTrue);
    expect(GemFrameStyle.all.length, greaterThanOrEqualTo(85));
  });

  testWidgets('a saved frame that no longer exists falls back to the classic one', (tester) async {
    SharedPreferences.setMockInitialValues({'cosmetic_selected_frame': 'void_sovereign'});
    FrameCatalog.invalidateCache();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(cosmeticsProvider);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    expect(container.read(cosmeticsProvider).selectedFrame.id, 'default');
  });

  test('there are more colours to choose from', () {
    expect(AppPalette.all.length, greaterThanOrEqualTo(14));
    expect(AppPalette.all.map((p) => p.label).toSet().length, AppPalette.all.length);
    expect(GameBackgroundTheme.values.length, greaterThanOrEqualTo(16));
    expect(GameBackgroundTheme.values.map((b) => b.id).toSet().length, GameBackgroundTheme.values.length);
  });

  testWidgets('the menu is ordered by what gets dressed up', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: CustomizationScreen())));
    await tester.pump(const Duration(seconds: 2));

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    for (final label in ['Perfil', 'Tablero', 'Estilo', 'Avatares', 'Marcos']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.byKey(const ValueKey('avatar-preview')), findsOneWidget);

    await tap('Tablero');
    expect(find.byKey(const ValueKey('board-preview')), findsOneWidget);
    expect(find.text('Cristal'), findsOneWidget);
    await tap('Fondos');
    expect(find.text('Sin fondo'), findsOneWidget);

    await tap('Estilo');
    await tap('Paletas');
    expect(find.text('PALETAS DE COLOR'), findsOneWidget);

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
