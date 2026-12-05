import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/avatar_art.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/player_profile_avatar.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every rarity offers every kind of avatar', () {
    for (final rarity in Rarity.values) {
      final kinds = AvatarCatalog.all.where((a) => a.rarity == rarity).map((a) => a.kind).toSet();
      expect(kinds, AvatarKind.values.toSet(), reason: rarity.name);
    }
    expect(AvatarCatalog.all.length, greaterThanOrEqualTo(319));
  });

  test('every avatar has its own drawing and is sold in the shop', () {
    final sold = {for (final a in ShopCatalog.premiumAvatars) a.id: a.name};
    // Collections are sold from their own screen, not from the shelf.
    final classics = AvatarCatalog.all.where((a) => !a.id.startsWith('col_')).toList();
    for (final a in classics) {
      expect(hasAvatarArt(a.id), isTrue, reason: a.id);
      expect(sold[a.id], a.name, reason: a.id);
    }
    expect(AvatarCatalog.all.map((a) => a.id).toSet().length, AvatarCatalog.all.length);
    expect(AvatarCatalog.all.map((a) => a.name).toSet().length, AvatarCatalog.all.length);
  });

  testWidgets('all drawings paint, still and moving', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Wrap(children: [
        for (final a in AvatarCatalog.all) AvatarArt(avatar: a, size: 40),
      ]),
    ));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('only the exclusive avatars move', (tester) async {
    for (final a in AvatarCatalog.all) {
      await tester.pumpWidget(MaterialApp(home: Center(child: AvatarArt(avatar: a, size: 60))));
      await tester.pump(const Duration(milliseconds: 100));
      final exclusive = a.rarity == Rarity.legendary || a.rarity == Rarity.mythic;
      expect(tester.hasRunningAnimations, exclusive, reason: a.id);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('animations off keeps exclusive avatars still', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: AvatarArt(avatar: AvatarCatalog.byId('legend_dragon')!, size: 60),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the profile avatar shows the drawing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: PlayerProfileAvatar(avatarId: 'land_beach'))));
    expect(find.byType(AvatarArt), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the collection can be filtered by kind', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: CustomizationScreen())));
    await tester.pump(const Duration(seconds: 2));
    for (final label in ['Todos', 'Personajes', 'Paisajes', 'Comida', 'Objetos']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Comida'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Dona'), findsOneWidget);
    expect(find.text('Toby'), findsNothing);
    await tester.tap(find.text('Todos'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Toby'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
