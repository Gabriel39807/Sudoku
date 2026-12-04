import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/wheel/domain/wheel_claim.dart';
import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_app/features/wheel/presentation/widgets/result_overlay.dart';
import 'package:flutter_app/features/wheel/presentation/widgets/token_shop.dart';
import 'package:flutter_app/features/wheel/presentation/widgets/wheel_painter.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

WheelReward byId(String id) => wheelSegments.firstWhere((s) => s.reward.id == id).reward;

Future<void> pumpOverlay(
  WidgetTester tester,
  WheelReward reward, {
  int multiplier = 1,
  WheelClaim? claim,
  VoidCallback? onDone,
}) async {
  final ctrl = AnimationController(vsync: tester, duration: const Duration(milliseconds: 500))..value = 1;
  addTearDown(ctrl.dispose);
  await tester.pumpWidget(MaterialApp(
    home: ResultOverlay(
      reward: reward,
      multiplier: multiplier,
      claim: claim,
      popupCtrl: ctrl,
      onDone: onDone ?? () {},
    ),
  ));
}

void main() {
  group('WheelPainter', () {
    for (final size in [220.0, 300.0, 380.0]) {
      testWidgets('draws every segment at ${size.toInt()} px at any angle', (tester) async {
        for (final angle in [0.0, 1.3, 6.0]) {
          await tester.pumpWidget(MaterialApp(
            home: Center(
              child: CustomPaint(size: Size(size, size), painter: WheelPainter(angle: angle)),
            ),
          ));
          expect(tester.takeException(), isNull);
        }
      });
    }

    test('repaints only when the angle changes', () {
      expect(WheelPainter(angle: 1).shouldRepaint(WheelPainter(angle: 1)), isFalse);
      expect(WheelPainter(angle: 1).shouldRepaint(WheelPainter(angle: 2)), isTrue);
    });
  });

  group('prize popup', () {
    test('big number: doubled amount, x2 and nothing for try again', () {
      expect(rewardAmountText(byId('token_10'), 1), '+10');
      expect(rewardAmountText(byId('token_10'), 2), '+20');
      expect(rewardAmountText(byId('x2_reward'), 1), 'x2');
      expect(rewardAmountText(byId('x2_reward'), 2), 'x2');
      expect(rewardAmountText(byId('empty'), 2), '');
      expect(rewardAmountText(byId('free_spin'), 1), '+1');
    });

    testWidgets('shows the prize already doubled when a x2 is pending', (tester) async {
      await pumpOverlay(tester, byId('token_10'), multiplier: 2);
      expect(find.text('+20'), findsOneWidget);
      expect(find.text('Tokens'), findsOneWidget);
      expect(find.textContaining('x2 ACTIVO'), findsOneWidget);
      expect(find.text('¡RECOGER!'), findsOneWidget);
    });

    testWidgets('jackpot prize is labelled', (tester) async {
      await pumpOverlay(tester, byId('token_75'));
      expect(find.text('¡JACKPOT!'), findsOneWidget);
      expect(find.text('+75'), findsOneWidget);
    });

    testWidgets('try again has no amount and no claim button', (tester) async {
      await pumpOverlay(tester, byId('empty'));
      expect(find.text('Intentar de nuevo'), findsOneWidget);
      expect(find.text('¡RECOGER!'), findsNothing);
      expect(find.text('CONTINUAR'), findsOneWidget);
    });

    testWidgets('tells the player when a full inventory was paid back in tokens', (tester) async {
      const reward = WheelReward(id: 'hint_3', icon: 'i', label: 'Pistas', amount: 3, rarity: RewardRarity.rare);
      final claim = WheelClaim(
        reward: reward,
        multiplier: 1,
        desired: 3,
        granted: 1,
        compensationTokens: 16,
      );
      await pumpOverlay(tester, reward, claim: claim);
      expect(find.textContaining('Solo cupieron 1 de 3 pistas'), findsOneWidget);
      expect(find.textContaining('+16 tokens'), findsOneWidget);
      expect(find.text('¡RECOGER!'), findsOneWidget);
    });

    testWidgets('one screen with one button, in the candy style', (tester) async {
      var done = 0;
      await pumpOverlay(tester, byId('token_10'), onDone: () => done++);
      expect(find.byType(CandyButton), findsOneWidget);
      expect(find.byType(CandyPanel), findsOneWidget);
      expect(find.byType(CandyBanner), findsOneWidget);
      await tester.tap(find.text('¡RECOGER!'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(done, 1);
      expect(find.text('CONTINUAR'), findsNothing);
    });

    testWidgets('x2 prize explains what it does', (tester) async {
      await pumpOverlay(tester, byId('x2_reward'));
      expect(find.text('x2'), findsOneWidget);
      expect(find.text('Tu próximo premio se duplica'), findsOneWidget);
    });
  });

  group('spin shop', () {
    testWidgets('lists the three packs with the spec prices and their savings', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TokenShop(wallet: const Wallet(tokens: 200), palette: AppPalette.classic, onBuy: (_, _) {}),
        ),
      ));
      for (final pack in EconomyConfig.wheelTokenSpinPacks) {
        expect(find.text('${pack.tokenCost}'), findsOneWidget);
      }
      expect(find.text('+1 Giro'), findsOneWidget);
      expect(find.text('+4 Giros'), findsOneWidget);
      expect(find.text('+10 Giros'), findsOneWidget);
      expect(find.text('Ahorras 17%'), findsOneWidget); // 50 vs 4 x 15
      expect(find.text('Ahorras 27%'), findsOneWidget); // 110 vs 10 x 15
    });

    testWidgets('tapping an affordable pack buys it; an unaffordable one does nothing', (tester) async {
      final bought = <(int, int)>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TokenShop(
            wallet: const Wallet(tokens: 60),
            palette: AppPalette.classic,
            onBuy: (cost, spins) => bought.add((cost, spins)),
          ),
        ),
      ));
      await tester.tap(find.text('50'));
      await tester.tap(find.text('110'));
      expect(bought, [(50, 4)]);
    });
  });
}
