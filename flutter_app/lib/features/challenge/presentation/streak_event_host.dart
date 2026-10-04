import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/streak_event.dart';
import 'streak_milestone_celebration.dart';

/// Shows the daily-streak milestones the player just reached, one after the
/// other, over whatever screen is open.
///
/// It is placed in the `MaterialApp.builder` stack, so it works the same when
/// the win came from the daily challenge, from the campaign or from the app
/// start (an old streak that is paid for the first time), and it needs no
/// navigator. Shield and lost-streak events are not its job: the app shell
/// shows them as snack bars.
class StreakEventHost extends ConsumerWidget {
  const StreakEventHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(streakEventProvider);
    final milestone = events.whereType<StreakMilestoneReached>().firstOrNull;
    if (milestone == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: StreakMilestoneCelebration(
        // A new key per event, so the second of two milestones plays its entry again.
        key: ObjectKey(milestone),
        grant: milestone.grant,
        onClose: () => ref.read(streakEventProvider.notifier).dismiss(milestone),
      ),
    );
  }
}
