import 'dart:convert';

import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_app/features/wheel/domain/wheel_claim.dart';
import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wheel notifier that skips the network clock and connectivity checks of the
/// real one, so the claim/spin rules can be tested offline.
class _TestWheelNotifier extends WheelNotifier {
  final WheelState initial;
  _TestWheelNotifier(this.initial);

  @override
  WheelState build() => initial;
}

WheelReward byId(String id) => wheelSegments.firstWhere((s) => s.reward.id == id).reward;

Future<(ProviderContainer, WheelNotifier, WalletNotifier)> start({
  Wallet wallet = const Wallet(),
  Map<String, Object> prefs = const {},
  WheelState initial = const WheelState(status: WheelStatus.ready, isOnline: true),
}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(wallet.toJson()),
    ...prefs,
  });
  final container = ProviderContainer(overrides: [
    wheelProvider.overrideWith(() => _TestWheelNotifier(initial)),
  ]);
  addTearDown(container.dispose);
  final walletNotifier = container.read(walletProvider.notifier);
  await walletNotifier.ready;
  return (container, container.read(wheelProvider.notifier), walletNotifier);
}

void main() {
  tearDown(() {
    WheelStorage.windowIdOverride = null;
    WheelStorage.epochOverride = null;
  });

  group('claimReward: cada premio entrega exactamente lo que dice', () {
    for (final segment in wheelSegments) {
      final reward = segment.reward;
      test('${reward.id} (${reward.label} ${reward.amount})', () async {
        final (container, notifier, _) = await start();
        final claim = await notifier.claimReward(reward);
        final w = container.read(walletProvider);
        final extras = await WheelStorage.getExtraSpins();

        expect(w.tokens, reward.kind == WheelPrizeKind.tokens ? reward.amount : 0);
        expect(w.gems, reward.kind == WheelPrizeKind.gems ? reward.amount : 0);
        expect(w.hintConsumables, reward.kind == WheelPrizeKind.hints ? reward.amount : 0);
        expect(w.advancedNoteConsumables, reward.kind == WheelPrizeKind.advancedNotes ? reward.amount : 0);
        expect(extras, reward.kind == WheelPrizeKind.freeSpin ? reward.amount : 0);
        expect(await WheelStorage.isDoubleNextArmed(), reward.isX2Reward);
        expect(claim.reward.id, reward.id);
        expect(claim.multiplier, 1);
        expect(claim.compensationTokens, 0);
        expect(claim.notice, reward.isX2Reward ? isNotNull : isNull);

        // Only the wallet fields above can change; nothing else is granted.
        final others = [
          w.streakShields,
          w.errorCheckConsumables,
          w.eagleEyeConsumables,
          w.errorShieldConsumables,
          w.timeFreezeConsumables,
          w.reviveConsumables,
        ];
        expect(others, everyElement(0));
      });
    }

    test('el premio se guarda en disco (sobrevive a recargar el wallet)', () async {
      final (container, notifier, wallet) = await start();
      await notifier.claimReward(byId('hint_2'));
      await notifier.claimReward(byId('advanced_notes_2'));
      await notifier.claimReward(byId('token_20'));
      await wallet.reload();
      final w = container.read(walletProvider);
      expect([w.hintConsumables, w.advancedNoteConsumables, w.tokens], [2, 2, 20]);
    });

    test('las notas avanzadas ya no dan gemas (bug: antes daban 3 gemas)', () async {
      final (container, notifier, _) = await start();
      await notifier.claimReward(byId('advanced_notes_1'));
      final w = container.read(walletProvider);
      expect(w.gems, 0);
      expect(w.advancedNoteConsumables, 1);
    });

    test('un giro gratis suma un giro extra y actualiza el estado', () async {
      final (container, notifier, _) = await start();
      await notifier.claimReward(byId('free_spin'));
      expect(container.read(wheelProvider).extraSpins, 1);
      expect(container.read(wheelProvider).status, WheelStatus.ready);
    });
  });

  group('claimReward: inventario lleno', () {
    test('si no cabe nada, se compensa en tokens al precio de tienda y se avisa', () async {
      final (container, notifier, _) = await start(
        wallet: const Wallet(hintConsumables: EconomyConfig.maxHints),
      );
      final claim = await notifier.claimReward(byId('hint_3'));
      final w = container.read(walletProvider);
      expect(w.hintConsumables, EconomyConfig.maxHints);
      expect(claim.granted, 0);
      expect(claim.compensationTokens, 3 * EconomyConfig.hintTokenCost);
      expect(w.tokens, 3 * EconomyConfig.hintTokenCost);
      expect(claim.notice, contains('pistas'));
      expect(claim.notice, contains('${3 * EconomyConfig.hintTokenCost}'));
    });

    test('si cabe una parte, se entrega lo que cabe y se compensa el resto', () async {
      final (container, notifier, _) = await start(
        wallet: const Wallet(hintConsumables: EconomyConfig.maxHints - 1),
      );
      final claim = await notifier.claimReward(byId('hint_3'));
      final w = container.read(walletProvider);
      expect(w.hintConsumables, EconomyConfig.maxHints);
      expect(claim.granted, 1);
      expect(claim.compensationTokens, 2 * EconomyConfig.hintTokenCost);
      expect(w.tokens, 2 * EconomyConfig.hintTokenCost);
      expect(claim.notice, isNotNull);
    });

    test('las notas avanzadas se compensan a su precio de tienda', () async {
      final (container, notifier, _) = await start(
        wallet: const Wallet(advancedNoteConsumables: EconomyConfig.maxAdvancedNotes),
      );
      final claim = await notifier.claimReward(byId('advanced_notes_2'));
      expect(claim.compensationTokens, 2 * EconomyConfig.advancedNoteTokenCost);
      expect(container.read(walletProvider).tokens, 2 * EconomyConfig.advancedNoteTokenCost);
      expect(container.read(walletProvider).advancedNoteConsumables, EconomyConfig.maxAdvancedNotes);
    });

    test('con espacio de sobra no hay compensacion ni aviso', () async {
      final (container, notifier, _) = await start(wallet: const Wallet(hintConsumables: 5));
      final claim = await notifier.claimReward(byId('hint_3'));
      expect(claim.compensationTokens, 0);
      expect(claim.notice, isNull);
      expect(container.read(walletProvider).hintConsumables, 8);
      expect(container.read(walletProvider).tokens, 0);
    });

    test('compensationTokensFor usa los precios de tienda y 0 para otros items', () {
      expect(WheelClaim.compensationTokensFor(ConsumableType.hint, 2), 2 * EconomyConfig.hintTokenCost);
      expect(WheelClaim.compensationTokensFor(ConsumableType.advancedNote, 3), 3 * EconomyConfig.advancedNoteTokenCost);
      expect(WheelClaim.compensationTokensFor(ConsumableType.hint, 0), 0);
    });
  });

  group('claimReward: x2 duplica el siguiente premio', () {
    test('x2 queda armado, se guarda y avisa al jugador', () async {
      final (container, notifier, _) = await start();
      final claim = await notifier.claimReward(byId('x2_reward'));
      expect(claim.armedDouble, isTrue);
      expect(claim.notice, contains('próximo'));
      expect(container.read(wheelProvider).doubleNext, isTrue);
      expect(await WheelStorage.isDoubleNextArmed(), isTrue);
    });

    test('el siguiente premio de tokens se duplica y x2 se gasta', () async {
      final (container, notifier, _) = await start();
      await notifier.claimReward(byId('x2_reward'));
      final claim = await notifier.claimReward(byId('token_10'));
      expect(claim.multiplier, 2);
      expect(claim.granted, 20);
      expect(container.read(walletProvider).tokens, 20);
      expect(container.read(wheelProvider).doubleNext, isFalse);
      expect(await WheelStorage.isDoubleNextArmed(), isFalse);
      // The one after is not doubled.
      await notifier.claimReward(byId('token_10'));
      expect(container.read(walletProvider).tokens, 30);
    });

    test('duplica gemas, pistas, notas y giros gratis', () async {
      for (final (id, check) in <(String, bool Function(Wallet w, int extras))>[
        ('gem_5', (w, e) => w.gems == 10),
        ('hint_2', (w, e) => w.hintConsumables == 4),
        ('advanced_notes_1', (w, e) => w.advancedNoteConsumables == 2),
        ('free_spin', (w, e) => e == 2),
      ]) {
        final (container, notifier, _) = await start();
        await notifier.claimReward(byId('x2_reward'));
        final claim = await notifier.claimReward(byId(id));
        expect(claim.doubled, isTrue, reason: id);
        expect(check(container.read(walletProvider), await WheelStorage.getExtraSpins()), isTrue, reason: id);
      }
    });

    test('"Intentar de nuevo" no gasta el x2', () async {
      final (container, notifier, _) = await start();
      await notifier.claimReward(byId('x2_reward'));
      final claim = await notifier.claimReward(byId('empty'));
      expect(claim.multiplier, 1);
      expect(claim.keepsDouble, isTrue);
      expect(container.read(wheelProvider).doubleNext, isTrue);
      expect(await WheelStorage.isDoubleNextArmed(), isTrue);
    });

    test('otro x2 no se acumula (sigue siendo x2, no x4) y no se pierde', () async {
      final (container, notifier, _) = await start();
      await notifier.claimReward(byId('x2_reward'));
      await notifier.claimReward(byId('x2_reward'));
      await notifier.claimReward(byId('token_5'));
      expect(container.read(walletProvider).tokens, 10);
    });

    test('x2 con pistas y el inventario casi lleno compensa lo que sobra', () async {
      final (container, notifier, _) = await start(
        wallet: const Wallet(hintConsumables: EconomyConfig.maxHints - 1),
      );
      await notifier.claimReward(byId('x2_reward'));
      final claim = await notifier.claimReward(byId('hint_3')); // 6 hints, 1 fits
      expect(claim.granted, 1);
      expect(claim.compensationTokens, 5 * EconomyConfig.hintTokenCost);
      expect(container.read(walletProvider).tokens, 5 * EconomyConfig.hintTokenCost);
    });
  });

  group('comprar giros con tokens', () {
    test('cada paquete cobra su precio y suma sus giros', () async {
      for (final pack in EconomyConfig.wheelTokenSpinPacks) {
        final (container, notifier, _) = await start(wallet: Wallet(tokens: pack.tokenCost + 3));
        final outcome = await notifier.buyWithTokens(pack.tokenCost, pack.spins);
        expect(outcome, SpinPurchaseOutcome.success, reason: '${pack.tokenCost}');
        expect(container.read(walletProvider).tokens, 3);
        expect(await WheelStorage.getExtraSpins(), pack.spins);
        expect(container.read(wheelProvider).extraSpins, pack.spins);
      }
    });

    test('sin tokens suficientes no cambia nada', () async {
      final (container, notifier, _) = await start(wallet: const Wallet(tokens: 14));
      expect(await notifier.buyWithTokens(15, 1), SpinPurchaseOutcome.insufficientTokens);
      expect(container.read(walletProvider).tokens, 14);
      expect(await WheelStorage.getExtraSpins(), 0);
    });

    test('si el paquete pasa del limite de giros guardados se rechaza sin cobrar', () async {
      final (container, notifier, _) = await start(
        wallet: const Wallet(tokens: 500),
        prefs: {'wheel_extra_spins': EconomyConfig.wheelMaxStoredSpins - 3},
      );
      expect(await notifier.buyWithTokens(110, 10), SpinPurchaseOutcome.spinLimit);
      expect(container.read(walletProvider).tokens, 500);
      expect(await WheelStorage.getExtraSpins(), EconomyConfig.wheelMaxStoredSpins - 3);
      // A pack that fits is still sold.
      expect(await notifier.buyWithTokens(50, 4), SpinPurchaseOutcome.spinLimit);
      expect(await notifier.buyWithTokens(15, 1), SpinPurchaseOutcome.success);
    });
  });

  group('giro gratuito diario y estado guardado', () {
    void fixWindow(String id) {
      WheelStorage.windowIdOverride = () async => id;
      WheelStorage.epochOverride = () async => 1000;
    }

    test('una ventana nueva da un giro gratis; se consume y vuelve en la ventana siguiente', () async {
      fixWindow('2026-10-04');
      await start();
      expect(await WheelStorage.hasFreeSpinAvailable(), isTrue);
      await WheelStorage.useFreeSpin();
      expect(await WheelStorage.hasFreeSpinAvailable(), isFalse);
      fixWindow('2026-10-05');
      expect(await WheelStorage.hasFreeSpinAvailable(), isTrue);
    });

    test('spin() gasta el giro gratis y devuelve el premio del segmento marcado', () async {
      fixWindow('2026-10-04');
      final (container, notifier, _) = await start(
        initial: const WheelState(status: WheelStatus.ready, isOnline: true, hasFreeSpin: true),
      );
      final reward = await notifier.spin();
      final s = container.read(wheelProvider);
      expect(s.hasFreeSpin, isFalse);
      expect(s.status, WheelStatus.spinning);
      expect(wheelSegments[s.targetIndex].reward.id, reward.id);
      expect(await WheelStorage.hasFreeSpinAvailable(), isFalse);
    });

    test('sin giro gratis gasta un giro extra; sin nada lanza', () async {
      fixWindow('2026-10-04');
      final (container, notifier, _) = await start(
        prefs: {'wheel_extra_spins': 2},
        initial: const WheelState(status: WheelStatus.ready, isOnline: true, extraSpins: 2),
      );
      await notifier.spin();
      expect(container.read(wheelProvider).extraSpins, 1);
      expect(await WheelStorage.getExtraSpins(), 1);

      final (_, empty, _) = await start();
      expect(empty.spin(), throwsException);
    });

    test('un estado guardado antes de x2 (sin esa clave) sigue cargando', () async {
      fixWindow('2026-10-04');
      final (container, notifier, _) = await start(
        prefs: {
          'wheel_daily_window': '2026-10-03',
          'wheel_free_used': true,
          'wheel_last_spin_epoch': 900,
          'wheel_extra_spins': 3,
          'wheel_ad_spins': 1,
        },
      );
      await notifier.refreshExtraSpins();
      final s = container.read(wheelProvider);
      expect(s.extraSpins, 3);
      expect(s.adSpins, 1);
      expect(s.doubleNext, isFalse);
      expect(await WheelStorage.hasFreeSpinAvailable(), isTrue); // window changed
      expect(await WheelStorage.isDoubleNextArmed(), isFalse);
    });

    test('resetAll tambien borra el x2 pendiente', () async {
      await start();
      await WheelStorage.setDoubleNext(true);
      await WheelStorage.resetAll();
      expect(await WheelStorage.isDoubleNextArmed(), isFalse);
    });
  });
}
