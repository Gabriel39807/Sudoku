import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../campaign/support/campaign_harness.dart';
import '../game/boss_game_test.dart' show enterWrongDigit;

/// Skips the network clock and connectivity checks of the real wheel.
class _OfflineWheel extends WheelNotifier {
  @override
  WheelState build() => const WheelState(status: WheelStatus.cooldown, isOnline: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an ad revives a lost game without touching the revive stock, only once', () async {
    // Level 250 is lost by a single mistake.
    final (c, game) = await startCampaignLevel(250);
    await c.read(walletProvider.notifier).addConsumable(ConsumableType.revive, 2);
    expect(game.reviveForAd(), isFalse, reason: 'the game is not lost');

    enterWrongDigit(c, game);
    expect(game.reviveForAd(), isTrue);
    expect(c.read(gameProvider).status, GameStatus.playing);
    expect(c.read(gameProvider).revivesUsed, 1);
    expect(c.read(walletProvider).reviveConsumables, 2);

    enterWrongDigit(c, game);
    expect(game.reviveForAd(), isFalse, reason: 'one revive per game');
    expect(await game.useRevive(), isFalse);
    await finishCampaignGame(game);
  });

  test('an ad adds one spin that the wheel can use', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(overrides: [wheelProvider.overrideWith(_OfflineWheel.new)]);
    addTearDown(container.dispose);
    final wheel = container.read(wheelProvider.notifier);

    await wheel.addAdSpin();
    expect(container.read(wheelProvider).adSpins, 1);
    expect(container.read(wheelProvider).canSpin, isTrue);

    await wheel.spin();
    expect(container.read(wheelProvider).adSpins, 0);
    expect(await WheelStorage.getAdSpins(), 0);
  });
}
