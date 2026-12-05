import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/application/avatar_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/special_rewards.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/avatar_art.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const goals = SpecialRewards.goals;

  test('there are goals for streaks and for wins of every difficulty', () {
    expect(goals.length, greaterThanOrEqualTo(12));
    expect([...goals, ...SpecialRewards.trophies].map((g) => g.metric).toSet(), SpecialMetric.values.toSet());
    expect(goals.where((g) => g.metric == SpecialMetric.easyWins).map((g) => g.target), contains(100));
  });

  test('every goal pays one exclusive piece in every section', () {
    for (final goal in goals) {
      expect(AvatarCatalog.byId('sp_a_${goal.id}'), isNotNull, reason: goal.id);
      expect(hasAvatarArt(AvatarCatalog.byId('sp_a_${goal.id}')!.art ?? 'sp_a_${goal.id}'), isTrue, reason: goal.id);
      expect(AvatarFrameCatalog.byId('sp_f_${goal.id}'), isNotNull, reason: goal.id);
      expect(GemFrameStyle.of('sp_b_${goal.id}'), isNotNull, reason: goal.id);
      expect(BackgroundCatalog.byId('sp_g_${goal.id}'), isNotNull, reason: goal.id);
      expect(GameBackgroundTheme.values.where((s) => s.id == 'sp_s_${goal.id}'), hasLength(1), reason: goal.id);
      expect(AppPalette.specials[goal.id], isNotNull, reason: goal.id);
    }
  });

  test('specials never mix with what chests, shop and levels hand out', () {
    expect(AvatarCatalog.all.where((a) => a.id.startsWith('sp_')), isEmpty);
    expect(AvatarFrameCatalog.all.where((f) => f.id.startsWith('sp_')), isEmpty);
    expect(BackgroundCatalog.all.where((b) => b.id.startsWith('sp_')), isEmpty);
    expect(GemFrameStyle.all.where((f) => f.id.startsWith('sp_')), isEmpty);
  });

  test('a special palette is saved apart, so new palettes never shift it', () {
    final palette = AppPalette.specials['easy100']!;
    expect(AppPalette.indexOf(palette), greaterThanOrEqualTo(100));
    expect(AppPalette.fromIndex(AppPalette.indexOf(palette)), same(palette));
    expect(AppPalette.fromIndex(AppPalette.indexOf(AppPalette.all.last)), same(AppPalette.all.last));
  });

  test('a goal is earned only when the number is reached', () {
    const progress = SpecialProgress(bestStreak: 8, winsByDifficulty: {'easy': 99});
    expect(progress.earned('streak7'), isTrue);
    expect(progress.earned('streak30'), isFalse);
    expect(progress.earned('easy100'), isFalse);
    final easy = goals.firstWhere((g) => g.id == 'easy100');
    expect(progress.valueOf(easy.metric), 99);
  });

  testWidgets('the menu shows the goals and lets an earned one be worn', (tester) async {
    SharedPreferences.setMockInitialValues({'wins_easy': 100});
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MaterialApp(home: CustomizationScreen())));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.textContaining('ESPECIALES'));
    await tester.pump(); // the sheet starts to slide in
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Racha de 7 días'), findsOneWidget);
    expect(find.text('0 / 7'), findsWidgets);
    final earned = AvatarCatalog.byId('sp_a_easy100')!;
    await tester.ensureVisible(find.text(earned.name));
    await tester.pump();
    await tester.tap(find.text(earned.name));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(avatarInventoryProvider).selectedAvatarId, earned.id);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
