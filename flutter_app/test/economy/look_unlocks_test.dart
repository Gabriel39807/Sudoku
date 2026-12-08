import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_app/features/economy/application/look_ownership_provider.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  List<LookUnlock> rules(LookKind kind) => [for (final id in LookUnlocks.ids(kind)) LookUnlocks.of(kind, id)];

  test('every section has free starters, level prizes and shop pieces', () {
    for (final kind in LookKind.values) {
      final all = rules(kind);
      // Avatars and their frames start with the default one only.
      final starters = kind == LookKind.avatar || kind == LookKind.avatarFrame ? 1 : 4;
      expect(all.where((r) => r.free).length, greaterThanOrEqualTo(starters), reason: kind.name);
      expect(all.where((r) => r.level != null), isNotEmpty, reason: kind.name);
      expect(all.where((r) => r.gems != null), isNotEmpty, reason: kind.name);
      expect(all.every((r) => r.level == null || r.gems == null), isTrue);
    }
    expect(LookUnlocks.ids(LookKind.boardFrame).length, GemFrameStyle.all.length);
    expect(LookUnlocks.of(LookKind.boardFrame, 'default').free, isTrue);
    expect(LookUnlocks.of(LookKind.sky, GameBackgroundTheme.darkSpace.id).free, isTrue);
    expect(LookUnlocks.of(LookKind.palette, '0').free, isTrue);
  });

  test('every section is dealt between shop, level and quests; chests too where they can', () {
    for (final kind in LookKind.values) {
      final all = rules(kind);
      expect(all.where((r) => r.quest != null), isNotEmpty, reason: kind.name);
      expect(all.where((r) => r.quest?.hidden ?? false), isNotEmpty, reason: kind.name);
    }
    for (final kind in const [LookKind.avatar, LookKind.avatarFrame, LookKind.background]) {
      // The reclassified moving backgrounds keep a level of their own.
      const apart = {'firefly_meadow', 'calm_bubbles', 'quiet_snow', 'gentle_rain', 'falling_petals', 'soft_lights'};
      final locked = [
        for (final id in LookUnlocks.ids(kind))
          if (!apart.contains(id) && !id.startsWith('col_') && !LookUnlocks.of(kind, id).free) LookUnlocks.of(kind, id),
      ];
      for (final count in [
        locked.where((r) => r.gems != null).length,
        locked.where((r) => r.chest).length,
        locked.where((r) => r.level != null).length,
        locked.where((r) => r.quest != null).length,
      ]) {
        // The shop shelf adds a couple of pieces on top of an even share.
        expect(count, closeTo(locked.length / 4, 3), reason: kind.name);
      }
    }
  });

  test('secrets do not say how they are earned', () {
    for (final kind in LookKind.values) {
      for (final rule in rules(kind).where((r) => r.quest?.hidden ?? false)) {
        expect(rule.label, startsWith('???'));
      }
    }
  });

  test('level prizes spread from the first levels up to a hundred', () {
    final levels = [for (final k in LookKind.values) ...rules(k).map((r) => r.level).nonNulls];
    expect(levels.reduce((a, b) => a < b ? a : b), lessThanOrEqualTo(3));
    expect(levels.reduce((a, b) => a > b ? a : b), inInclusiveRange(95, 100));
    final first = LookUnlocks.announcementsAt(
        rules(LookKind.boardFrame).map((r) => r.level).nonNulls.first);
    expect(first, isNotEmpty);
  });

  test('a piece is owned when free, reached, bought or already worn', () {
    final prize = LookUnlocks.ids(LookKind.boardFrame).firstWhere((id) => LookUnlocks.of(LookKind.boardFrame, id).level != null);
    final level = LookUnlocks.of(LookKind.boardFrame, prize).level!;
    final key = LookUnlocks.key(LookKind.boardFrame, prize);
    expect(LookOwnership(level: level - 1).owns(LookKind.boardFrame, prize), isFalse);
    expect(LookOwnership(level: level).owns(LookKind.boardFrame, prize), isTrue);
    expect(LookOwnership(level: 1, bought: {key}).owns(LookKind.boardFrame, prize), isTrue);
    expect(LookOwnership(level: 1, kept: {key}).owns(LookKind.boardFrame, prize), isTrue);
  });

  test('every shop cosmetic really exists', () {
    for (final item in ShopCatalog.premiumBackgrounds) {
      expect(BackgroundCatalog.byId(item.id), isNotNull, reason: item.id);
    }
    for (final item in ShopCatalog.premiumFrames) {
      expect(GemFrameStyle.of(item.id), isNotNull, reason: item.id);
      expect(item.gemCost, LookUnlocks.of(LookKind.boardFrame, item.id).gems, reason: item.id);
    }
  });

  testWidgets('a locked board frame can be bought from the menu, once confirmed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MaterialApp(home: CustomizationScreen(initialTab: 2))));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Marcos'));
    await tester.pump(const Duration(seconds: 1));
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -900));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byIcon(Icons.lock), findsWidgets);
    await tester.tap(find.byIcon(Icons.lock).hitTestable().first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining(RegExp('se desbloquea en el nivel|Comprar por|Te faltan|Te quedarán')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('palettes are named by their saved position', () {
    expect(LookUnlocks.ids(LookKind.palette).length, AppPalette.all.length);
  });
}
