
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';
import 'boss_game_test.dart' show enterWrongDigit;

Future<(ProviderContainer, GameNotifier)> start(int level, ConsumableType type, int stock) async {
  final (container, notifier) = await startCampaignLevel(level);
  await container.read(walletProvider.notifier).addConsumable(type, stock);
  return (container, notifier);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  int stockOf(ProviderContainer c, ConsumableType t) => c.read(walletProvider).countOf(t);

  test('the error shield is spent once and cannot be stacked', () async {
    final (c, game) = await start(30, ConsumableType.errorShield, 2);
    expect(await game.useErrorShield(), isTrue);
    expect(await game.useErrorShield(), isFalse);
    expect(c.read(gameProvider).mistakeShields, 1);
    expect(stockOf(c, ConsumableType.errorShield), 1);
    await finishCampaignGame(game);
  });

  test('two quick taps spend only one error shield', () async {
    final (c, game) = await start(30, ConsumableType.errorShield, 2);
    await Future.wait([game.useErrorShield(), game.useErrorShield()]);
    expect(stockOf(c, ConsumableType.errorShield), 1);
    await finishCampaignGame(game);
  });

  test('freeze time is spent and freezes for the configured seconds', () async {
    final (c, game) = await start(30, ConsumableType.timeFreeze, 1);
    expect(await game.useTimeFreeze(), isTrue);
    expect(c.read(gameProvider).freezeMs, EconomyConfig.timeFreezeSeconds * 1000);
    expect(stockOf(c, ConsumableType.timeFreeze), 0);
    await finishCampaignGame(game);
  });

  test('without stock nothing happens', () async {
    final (c, game) = await startCampaignLevel(30);
    expect(await game.useErrorShield(), isFalse);
    expect(await game.useTimeFreeze(), isFalse);
    expect(c.read(gameProvider).mistakeShields, 0);
    expect(c.read(gameProvider).freezeMs, 0);
    await finishCampaignGame(game);
  });

  test('revive is only spent on a lost game', () async {
    final (c, game) = await start(250, ConsumableType.revive, 1);
    expect(await game.useRevive(), isFalse);
    expect(stockOf(c, ConsumableType.revive), 1);

    enterWrongDigit(c, game);
    expect(await game.useRevive(), isTrue);
    expect(c.read(gameProvider).status, GameStatus.playing);
    expect(stockOf(c, ConsumableType.revive), 0);
    await finishCampaignGame(game);
  });

  test('consumables without an effect are not for sale', () {
    expect(
      ConsumableType.values.where((t) => !t.isForSale),
      [ConsumableType.errorCheck, ConsumableType.eagleEye],
    );
  });
}
