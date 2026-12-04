import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/data/game_autosave.dart';
import 'package:flutter_app/features/game/data/save/global_saved_game.dart';
import 'package:flutter_test/flutter_test.dart';

import '../campaign/support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('spent boosters survive closing a campaign game', () async {
    final (c, game) = await startCampaignLevel(275);
    final wallet = c.read(walletProvider.notifier);
    await wallet.addConsumable(ConsumableType.errorShield, 1);
    await wallet.addConsumable(ConsumableType.timeFreeze, 1);
    await game.useErrorShield();
    await game.useTimeFreeze();
    await pumpEventQueue(times: 40);

    await game.restoreCampaign();

    expect(c.read(gameProvider).mistakeShields, 1);
    expect(c.read(gameProvider).freezeMs, 60000);
    await finishCampaignGame(game);
  });

  test('the autosave and the global slot keep the boosters', () async {
    final (c, game) = await startCampaignLevel(275);
    final state = c.read(gameProvider).copyWith(mistakeShields: 1, freezeMs: 5000, timeBonusSeconds: 30);

    await GameAutosave.save(state);
    final restored = (await GameAutosave.restoreForDifficulty(state.session!.difficulty))!;
    expect(
      (restored.mistakeShields, restored.freezeMs, restored.timeBonusSeconds),
      (1, 5000, 30),
    );

    game.addMistakeShield();
    game.saveToGlobalSlot();
    await pumpEventQueue(times: 40);
    expect((await GlobalSaveStorage.load())!.boosters['mistakeShields'], 1);
    await finishCampaignGame(game);
  });
}
