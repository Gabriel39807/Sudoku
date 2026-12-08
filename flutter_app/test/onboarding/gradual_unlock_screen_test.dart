import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_inventory.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/cosmetic_inventory.dart';
import 'package:flutter_app/features/onboarding/domain/tutorial_prizes.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/onboarding/presentation/gradual_unlock_screen.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_app/ui/currency/currency_assets.dart';
import 'package:flutter_app/ui/currency/currency_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prizes = ['prize-gems', 'prize-tokens', 'prize-background', 'prize-frame'];

void main() {
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MaterialApp(home: GradualUnlockScreen())));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> advance(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  List<String> features() => [
        currentL10n.onboardingDesafioDiario,
        currentL10n.menuTienda,
        currentL10n.onboardingPersonalizacion,
      ];

  testWidgets('the three features wait behind padlocks and open one by one', (tester) async {
    await open(tester, const Size(400, 850));
    for (final name in features()) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(3));
    final first = tester.getRect(find.text(features().first));

    await advance(tester, 4); // 2.5 s: the daily challenge is open
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
    await advance(tester, 4); // 4.9 s: all three
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    // Opening a card moves nothing.
    expect(tester.getRect(find.text(features().first)), first);
    await close(tester);
  });

  for (final size in const [Size(360, 640), Size(400, 850), Size(1219, 762)]) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('the unlocking is centred at $label', (tester) async {
      await open(tester, size);
      expect(find.byType(CandyKitty), findsOneWidget);
      final top = tester.getRect(find.byType(CandyKitty)).top;
      final bottom = tester.getRect(find.byKey(const Key('feature-2'))).bottom;
      expect((top - (size.height - bottom)).abs(), lessThan(40), reason: 'top $top bottom $bottom');
      if (size.width < size.height) {
        expect(tester.getCenter(find.byKey(const Key('feature-0'))).dx, closeTo(size.width / 2, 1));
      }
      expect(tester.takeException(), isNull);
      await advance(tester, 14);
      await close(tester);
    });

    testWidgets('the prizes form a centred grid at $label', (tester) async {
      await open(tester, size);
      await advance(tester, 14);
      final cards = [for (final key in _prizes) tester.getRect(find.byKey(Key(key)))];
      expect(cards[0].top, cards[1].top);
      expect(cards[2].top, cards[3].top);
      expect(cards[2].top, greaterThan(cards[0].bottom));
      expect(cards.map((c) => c.size).toSet(), hasLength(1), reason: 'four equal cards');
      if (size.width < size.height) {
        expect((cards[0].left + cards[1].right) / 2, closeTo(size.width / 2, 1));
      }
      final button = tester.getRect(find.widgetWithText(CandyButton, currentL10n.onboardingIrAlInicio));
      expect(button.bottom, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('the prizes use the game currencies and are paid', (tester) async {
    await open(tester, const Size(400, 850));
    await advance(tester, 14);
    expect(
        find.descendant(
            of: find.byKey(const Key('prize-gems')), matching: find.byIcon(CurrencyAssets.iconFor(CurrencyType.gems))),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('prize-tokens')),
            matching: find.byIcon(CurrencyAssets.iconFor(CurrencyType.tokens))),
        findsOneWidget);
    expect(container.read(walletProvider).gems, 100);
    expect(container.read(walletProvider).tokens, 25);
    await close(tester);
  });

  testWidgets('the background and the frame are real pieces that stay', (tester) async {
    final background = BackgroundCatalog.byId(TutorialPrizes.backgroundId)!;
    final frame = AvatarFrameCatalog.byId(TutorialPrizes.frameId)!;
    // A real prize: not something every player already has.
    expect(CosmeticInventory.defaultUnlockedIds, isNot(contains(background.id)));
    await open(tester, const Size(400, 850));
    await advance(tester, 14);
    expect(find.textContaining(background.name), findsOneWidget);
    expect(find.textContaining(frame.name), findsOneWidget);
    expect((await CosmeticInventory.load()).isUnlocked(background.id), isTrue);
    expect((await AvatarInventory.load()).ownsFrame(frame.id), isTrue);
    await close(tester);
  });

  test('whoever was given the background that never existed gets the real one', () async {
    SharedPreferences.setMockInitialValues({'cosmetic_unlocked_backgrounds': '["celestial_horizon"]'});
    expect((await CosmeticInventory.load()).unlockedBackgrounds, [TutorialPrizes.backgroundId]);
  });

}
