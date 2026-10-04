import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/game/application/game_provider.dart';
import 'package:flutter_app/features/game/domain/game_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('one hint counts once, in the state and in the session', () async {
    final (container, notifier) = await startGame();
    expect(await hintAt(notifier, 0), HintResult.applied);
    final state = container.read(gameProvider);
    expect(state.usedHints, 1);
    expect(state.session!.hintsUsed, 1);
    expect(state.hintsUsed, 1);
    await finish(notifier);
  });

  test('two hints count twice (not four times)', () async {
    final (container, notifier) = await startGame();
    await hintAt(notifier, 0);
    await hintAt(notifier, 1);
    final state = container.read(gameProvider);
    expect(state.usedHints, 2);
    expect(state.session!.hintsUsed, 2);
    await finish(notifier);
  });

  test('after the free hints run out each hint spends one from the wallet', () async {
    final (container, notifier) = await startGame(wallet: const Wallet(hintConsumables: 1));
    expect(await hintAt(notifier, 0), HintResult.applied); // free 1 of 2
    expect(await hintAt(notifier, 1), HintResult.applied); // free 2 of 2
    expect(container.read(gameProvider).remainingHints, 0);
    expect(await hintAt(notifier, 2), HintResult.applied); // wallet hint
    expect(container.read(walletProvider).hintConsumables, 0);
    // The counter must stay at 0, otherwise the next hint would be free.
    expect(container.read(gameProvider).remainingHints, 0);
    expect(await hintAt(notifier, 3), HintResult.noHints);
    expect(container.read(gameProvider).usedHints, 3);
    await finish(notifier);
  });
}
