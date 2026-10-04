import 'dart:developer' as dev;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/daily_streak.dart';
import '../data/streak_storage.dart';
import 'streak_event.dart';
import 'streak_milestone_granter.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';

/// Today's date for the daily streak. A provider so tests can move the clock.
final streakClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class StreakNotifier extends Notifier<DailyStreak> {
  late Future<void> _ready;
  Future<void> _queue = Future.value();
  bool _disposed = false;

  /// Completes when the saved streak has been read (and the milestones an old
  /// streak had already reached have been paid). [onDailyWin] waits for it, so
  /// a win right after startup is not applied to an empty streak.
  Future<void> get ready => _ready;

  @override
  DailyStreak build() {
    ref.onDispose(() => _disposed = true);
    _ready = _load();
    return const DailyStreak();
  }

  Future<void> _load() async {
    final loaded = await StreakStorage.load();
    if (_disposed) return;
    state = loaded;
    // Not queued: wins wait for [ready], so nothing else touches the streak now.
    await _claimMilestonesOfOldStreak();
  }

  Future<void> reload() async {
    final loaded = await StreakStorage.load();
    if (_disposed) return;
    state = loaded;
  }

  /// Runs [action] after every earlier call has finished, so two wins that
  /// arrive together (daily challenge and campaign) never count twice.
  Future<void> _serialized(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// Players that had a streak before milestones were paid (their saved streak
  /// has no list of claimed ones) get the milestones of their CURRENT run once.
  /// A run that is already lost gets nothing.
  Future<void> _claimMilestonesOfOldStreak() async {
    if (_disposed || state.milestonesTracked) return;
    final today = ref.read(streakClockProvider)();
    final wallet = ref.read(walletProvider.notifier);
    await wallet.ready;
    final shields = ref.read(walletProvider).streakShields;
    final effective = state.effectiveStreak(today, shields: shields);
    final due = _milestonesUpTo(effective, const {});
    await _saveAndGrant(state.copyWith(claimedMilestones: {for (final m in due) m.days}, milestonesTracked: true), due);
  }

  static List<DailyStreakMilestone> _milestonesUpTo(int streak, Set<int> claimed) => [
        for (final m in EconomyConfig.dailyStreakMilestones)
          if (m.days <= streak && !claimed.contains(m.days)) m,
      ];

  /// Registers a win of the daily challenge or of the campaign.
  ///
  /// ## Rules
  ///
  /// The streak is the number of consecutive calendar days with a win. Winning
  /// twice on a day counts once.
  ///
  /// ## Shields
  ///
  /// A shield covers one missed day and is spent automatically. They are spent
  /// only when there are enough for ALL the missed days; otherwise the streak is
  /// lost (the next run starts at 1) and no shield is spent.
  ///
  /// ## Milestones
  ///
  /// Each milestone is paid once per run (3, 7, 14, 30, 60 and 100 days). The
  /// claim is saved before the reward is handed out, so a failure can never pay
  /// it twice. A lost streak clears the claims: the next run earns them again.
  Future<void> onDailyWin() => _serialized(_applyWin);

  Future<void> _applyWin() async {
    await _ready;
    if (_disposed) return;
    final now = ref.read(streakClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final wallet = ref.read(walletProvider.notifier);
    await wallet.ready;

    final resolution = state.resolveWin(today, shields: ref.read(walletProvider).streakShields);
    if (resolution.alreadyCounted) return;

    for (var i = 0; i < resolution.shieldsToConsume; i++) {
      await wallet.consumeStreakShield();
    }

    final newStreak = resolution.newStreak;
    final claimedBefore = resolution.startsNewRun ? const <int>{} : state.claimedMilestones;
    final due = _milestonesUpTo(newStreak, claimedBefore);

    final next = DailyStreak(
      currentStreak: newStreak,
      bestStreak: newStreak > state.bestStreak ? newStreak : state.bestStreak,
      lastDailyDate: today,
      claimedMilestones: {...claimedBefore, for (final m in due) m.days},
    );

    final events = ref.read(streakEventProvider.notifier);
    if (resolution.streakLost) {
      events.emit(const StreakLost());
    } else if (resolution.shieldsToConsume > 0) {
      events.emit(StreakShieldConsumed(
        ref.read(walletProvider).streakShields,
        consumed: resolution.shieldsToConsume,
      ));
    }
    await _saveAndGrant(next, due);
  }

  /// Saves [next] (with its milestones already marked as claimed) and only then
  /// pays [due], telling the player what each one gave.
  Future<void> _saveAndGrant(DailyStreak next, List<DailyStreakMilestone> due) async {
    state = next;
    await StreakStorage.save(next);
    final granter = ref.read(streakMilestoneGranterProvider);
    final events = ref.read(streakEventProvider.notifier);
    for (final milestone in due) {
      try {
        events.emit(StreakMilestoneReached(await granter.grant(milestone)));
      } catch (e, st) {
        // The claim is already saved: the reward is not paid twice, but the win
        // that reached the milestone must not fail because of it.
        dev.log('Daily streak milestone ${milestone.days} failed: $e', stackTrace: st);
      }
    }
  }
}

final streakProvider = NotifierProvider<StreakNotifier, DailyStreak>(
  StreakNotifier.new,
);

/// The streak the player really has today: 0 once days were missed that the
/// shields cannot cover. The stored number is only refreshed by a win, so the
/// screens and the passive bonuses read this one instead.
final effectiveDailyStreakProvider = Provider<int>((ref) {
  final streak = ref.watch(streakProvider);
  final shields = ref.watch(walletProvider.select((w) => w.streakShields));
  final today = ref.watch(streakClockProvider)();
  return streak.effectiveStreak(today, shields: shields);
});
