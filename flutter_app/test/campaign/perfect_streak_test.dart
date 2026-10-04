import 'package:flutter_app/features/campaign/application/adventure_provider.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PerfectStreak (consecutive perfect wins, not the daily streak)', () {
    test('a perfect win extends the streak and tracks the best', () {
      final s = const PerfectStreak().recordWin(true).recordWin(true);
      expect(s.currentStreak, 2);
      expect(s.bestStreak, 2);
    });

    test('a win that was not perfect ends the streak but keeps the best', () {
      final s = const PerfectStreak().recordWin(true).recordWin(true).recordWin(false);
      expect(s.currentStreak, 0);
      expect(s.bestStreak, 2);
    });

    test('a loss ends the streak but keeps the best and the claimed rewards', () {
      final s = const PerfectStreak(currentStreak: 7, bestStreak: 9, streakRewardLevels: {10}).recordLoss();
      expect(s.currentStreak, 0);
      expect(s.bestStreak, 9);
      expect(s.streakRewardLevels, {10});
    });

    test('reads the saved JSON of the previous version', () {
      final s = PerfectStreak.fromJson({'currentStreak': 3, 'bestStreak': 5});
      expect(s.currentStreak, 3);
      expect(s.bestStreak, 5);
      expect(s.streakRewardLevels, isEmpty);
    });
  });

  group('AdventureNotifier.recordPerfectStreakResult', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(adventureProvider.notifier).ready;
      await container.read(walletProvider.notifier).ready;
    });

    AdventureNotifier notifier() => container.read(adventureProvider.notifier);

    test('a perfect win moves the streak and reports the multiplier it earned', () async {
      final first = await notifier().recordPerfectStreakResult(won: true, perfect: true);
      expect(first.streakBefore, 0);
      expect(first.streakAfter, 1);
      expect(container.read(adventureProvider).perfectStreak.currentStreak, 1);

      final second = await notifier().recordPerfectStreakResult(won: true, perfect: true);
      expect(second.streakBefore, 1);
      expect(second.gemMultiplierApplied, 1.05);
    });

    test('a win with errors breaks the streak', () async {
      await notifier().recordPerfectStreakResult(won: true, perfect: true);
      final result = await notifier().recordPerfectStreakResult(won: true, perfect: false);
      expect(result.broken, isTrue);
      expect(container.read(adventureProvider).perfectStreak.currentStreak, 0);
    });

    test('a loss breaks the streak and keeps the best', () async {
      for (var i = 0; i < 3; i++) {
        await notifier().recordPerfectStreakResult(won: true, perfect: true);
      }
      await notifier().recordPerfectStreakResult(won: false, perfect: false);
      final streak = container.read(adventureProvider).perfectStreak;
      expect(streak.currentStreak, 0);
      expect(streak.bestStreak, 3);
    });

    test('the streak is saved', () async {
      await notifier().recordPerfectStreakResult(won: true, perfect: true);
      final other = ProviderContainer();
      addTearDown(other.dispose);
      await other.read(adventureProvider.notifier).ready;
      expect(other.read(adventureProvider).perfectStreak.currentStreak, 1);
    });

    test('the 10 win milestone pays gems and tokens', () async {
      SharedPreferences.setMockInitialValues({
        'adventure_streak': '{"currentStreak":9,"bestStreak":9}',
      });
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(adventureProvider.notifier).ready;
      await c.read(walletProvider.notifier).ready;
      final result = await c.read(adventureProvider.notifier).recordPerfectStreakResult(won: true, perfect: true);
      expect(result.streakAfter, 10);
      expect(c.read(walletProvider).gems, 20);
      expect(c.read(walletProvider).tokens, 10);
    });
  });
}
