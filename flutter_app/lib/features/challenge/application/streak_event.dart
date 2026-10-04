import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/streak_milestone_grant.dart';

/// Something that happened to the daily streak that the player must be told.
sealed class StreakEvent {
  const StreakEvent();
}

/// Shields were spent to cover missed days.
class StreakShieldConsumed extends StreakEvent {
  /// Shields left.
  final int remaining;

  /// Shields spent (one per missed day).
  final int consumed;

  const StreakShieldConsumed(this.remaining, {this.consumed = 1});
}

/// Days were missed and there were not enough shields: the run starts over.
class StreakLost extends StreakEvent {
  const StreakLost();
}

/// A milestone was reached and paid: show what the player got.
class StreakMilestoneReached extends StreakEvent {
  final StreakMilestoneGrant grant;
  const StreakMilestoneReached(this.grant);
}

/// Events waiting to be shown, oldest first. Several can pile up (a win can
/// spend a shield and reach a milestone), and one can happen before any screen
/// is listening (the app start pays the milestones of an old streak), so it is
/// a queue and not a single slot.
class StreakEventNotifier extends Notifier<List<StreakEvent>> {
  @override
  List<StreakEvent> build() => const [];

  void emit(StreakEvent event) {
    state = [...state, event];
  }

  /// Removes [event] once it has been shown.
  void dismiss(StreakEvent event) {
    state = [
      for (final e in state)
        if (!identical(e, event)) e,
    ];
  }
}

final streakEventProvider = NotifierProvider<StreakEventNotifier, List<StreakEvent>>(
  StreakEventNotifier.new,
);
