import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/streak_event.dart';
import '../../../l10n/l10n.dart';

/// The snack bar text of a streak event (Spanish), or null when the event is not
/// shown as a snack bar (a milestone has its own celebration).
String? streakEventMessage(StreakEvent event) => switch (event) {
      StreakShieldConsumed(:final remaining, :final consumed) => consumed == 1
          ? currentL10n.challengeProtectorDeRachaUsado(remaining)
          :  currentL10n.challengeUsasteProtectoresDeRacha(consumed, remaining),
      StreakLost() => currentL10n.challengePerdisteTuRachaDiaria,
      StreakMilestoneReached() => null,
    };

/// Shows the shield and lost-streak events as snack bars.
///
/// It is meant to wrap the `MaterialApp`, so its context is ABOVE the
/// `ScaffoldMessenger`: `ScaffoldMessenger.of(context)` would find nothing and
/// the message would never appear. It reaches the messenger through
/// [messengerKey], the one given to `MaterialApp.scaffoldMessengerKey`.
class StreakSnackBarListener extends ConsumerWidget {
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final Widget child;

  const StreakSnackBarListener({
    super.key,
    required this.messengerKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<List<StreakEvent>>(streakEventProvider, (previous, events) {
      for (final event in events) {
        final message = streakEventMessage(event);
        final messenger = messengerKey.currentState;
        if (message == null || messenger == null) continue;
        messenger.showSnackBar(SnackBar(
          content: Text(message, style: const TextStyle(fontSize: 13)),
          backgroundColor: event is StreakLost ? Colors.redAccent : const Color(0xFFE91E63),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ));
        ref.read(streakEventProvider.notifier).dismiss(event);
      }
    });
    return child;
  }
}
