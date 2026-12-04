import 'package:flutter_app/features/campaign/application/campaign_autosave_provider.dart';
import 'package:flutter_app/features/campaign/data/campaign_autosave.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/campaign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('"save and exit" keeps the level so it can be resumed', () async {
    final (c, game) = await startCampaignLevel(60);
    final board = c.read(gameProvider).session!.currentBoard;
    game.togglePause();

    await game.leaveCampaignSaved();
    expect(c.read(gameProvider).session, isNull);

    await game.restoreCampaign();
    final state = c.read(gameProvider);
    expect(state.errorMessage, isNull);
    expect(state.session!.currentBoard, board);
    expect(state.session!.paused, isFalse);
    expect(game.campaignLevel, 60);
    await finishCampaignGame(game);
  });

  test('the menu stops offering to resume once the save is gone', () async {
    final (c, game) = await startCampaignLevel(60);
    await CampaignAutosave.save(c.read(gameProvider), 60, game.campaignVariant!);
    final sub = c.listen(campaignAutosaveExistsProvider, (_, _) {});
    expect(await c.read(campaignAutosaveExistsProvider.future), isTrue);

    game.abandonGame();
    await pumpEventQueue(times: 40);

    expect(await c.read(campaignAutosaveExistsProvider.future), isFalse);
    sub.close();
  });
}
