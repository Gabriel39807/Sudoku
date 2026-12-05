import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/avatar_frame_art.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/player_profile_avatar.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

// Collections are sold from their own screen: they have their own test.
final _frames = AvatarFrameCatalog.all.where((f) => f.id != 'none' && !f.id.startsWith('col_')).toList();

void main() {
  test('every rarity has a rich choice of frames, all sold in the shop', () {
    expect(_frames.length, 98);
    for (final rarity in Rarity.values) {
      expect(_frames.where((f) => f.rarity == rarity).length, greaterThanOrEqualTo(8), reason: rarity.name);
    }
    final sold = {for (final f in ShopCatalog.premiumAvatarFrames) f.id: (f.name, f.gemCost, f.rarity)};
    expect(sold.length, _frames.length);
    for (final f in _frames) {
      expect(sold[f.id], (f.name, f.gemCost, f.rarity.name), reason: f.id);
    }
    expect(_frames.map((f) => f.style).toSet().length, greaterThanOrEqualTo(39));
    // No two frames look the same: style, colours and motion together.
    expect(_frames.map((f) => (f.style, f.primaryColor, f.secondaryColor, f.isAnimated)).toSet().length, _frames.length);
    expect(_frames.map((f) => f.id).toSet().length, _frames.length);
    expect(_frames.map((f) => f.name).toSet().length, _frames.length);
  });

  test('there are flowers that stay still and flowers that move', () {
    expect(AvatarFrameCatalog.byId('frame_flowers')!.isAnimated, isFalse);
    expect(AvatarFrameCatalog.byId('frame_bloom')!.isAnimated, isTrue);
    for (final f in _frames.where((f) => f.rarity.index >= Rarity.legendary.index)) {
      expect(f.isAnimated, isTrue, reason: f.id);
    }
  });

  testWidgets('every frame paints, and only the animated ones move', (tester) async {
    for (final f in _frames) {
      await tester.pumpWidget(MaterialApp(home: Center(child: AvatarFrameArt(frame: f, size: 80))));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull, reason: f.id);
      expect(tester.hasRunningAnimations, f.isAnimated, reason: f.id);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('animations off keeps a frame still', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: AvatarFrameArt(frame: AvatarFrameCatalog.byId('frame_fire')!, size: 80),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the profile avatar wears its frame without growing much', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: PlayerProfileAvatar(frameId: 'frame_fire', size: 100, showBreathing: false)),
    ));
    expect(find.byType(AvatarFrameArt), findsOneWidget);
    expect(tester.getSize(find.byType(PlayerProfileAvatar)).width, closeTo(116, 0.1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('frames can be filtered by theme', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: CustomizationScreen(initialTab: 1))));
    await tester.pump(const Duration(seconds: 2));
    for (final label in ['Todos', 'Animados', 'Colores', 'Naturaleza', 'Elementos', 'Fantasía', 'Diversión']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Naturaleza'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Flores'), findsOneWidget);
    expect(find.text('Metálico'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
