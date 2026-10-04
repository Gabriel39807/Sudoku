import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('winning pays the reward of the calculator', () {
    test('a perfect hard game credits gems, tokens and XP once', () async {
      final (container, notifier) = await startGame(blanks: 1);
      final done = notifier.gameOverEvent.first;
      notifier.selectCell(0, 0);
      notifier.inputNumber(gameTestSolution[0]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      expect(reward.perfect, isTrue);
      expect(reward.tokens, 5); // hard 4 + 1 perfect
      expect(reward.gems, inInclusiveRange(12, 14)); // 10-12 + 20 %
      expect(reward.xp, 195); // 100 * (1 + .30 + .20) * 1.30 (first win of the day)
      expect(notifier.lastEarnedXp, reward.xp);

      final wallet = container.read(walletProvider);
      expect(wallet.gems, reward.gems);
      expect(wallet.tokens, reward.tokens);
      await finish(notifier);
    });

    test('a game with a hint is not perfect and pays no bonus token', () async {
      final (container, notifier) = await startGame(blanks: 2);
      final done = notifier.gameOverEvent.first;
      await hintAt(notifier, 0);
      notifier.selectCell(0, 1);
      notifier.inputNumber(gameTestSolution[1]);
      expect(await done, isTrue);

      final reward = notifier.lastReward!;
      expect(reward.perfect, isFalse);
      expect(reward.tokens, 4);
      expect(container.read(walletProvider).tokens, 4);
      await finish(notifier);
    });
  });
}
