import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router/router.dart';
import 'app/scaffold_messenger_key.dart';
import 'app/theme/theme.dart';
import 'features/customization/application/customization_provider.dart';
import 'features/rewards/presentation/reward_overlay_widget.dart';
import 'features/challenge/application/streak_event.dart';
import 'features/challenge/application/streak_provider.dart';
import 'features/challenge/presentation/streak_event_host.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SudokuApp(),
    ),
  );
}

class SudokuApp extends ConsumerWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read at start so the streak is loaded (and the milestones of an old streak
    // are paid) before any screen asks for it.
    ref.read(streakProvider);
    ref.listen<List<StreakEvent>>(streakEventProvider, (prev, events) {
      for (final event in events) {
        final message = switch (event) {
          StreakShieldConsumed(:final remaining, :final consumed) => consumed == 1
              ? '¡Protector de racha usado! Te quedan $remaining.'
              : '¡Usaste $consumed protectores de racha! Te quedan $remaining.',
          StreakLost() => '¡Perdiste tu racha diaria! No tenías suficientes protectores.',
          StreakMilestoneReached() => null,
        };
        if (message == null) continue;
        // The context of this widget is above the MaterialApp, so the messenger
        // is reached through its key.
        appScaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
          content: Text(message, style: const TextStyle(fontSize: 13)),
          backgroundColor: event is StreakLost ? Colors.redAccent : const Color(0xFFE91E63),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ));
        ref.read(streakEventProvider.notifier).dismiss(event);
      }
    });

    final palette = ref.watch(customizationProvider).palette;
    return MaterialApp.router(
      title: 'Sudoku Classic',
      scaffoldMessengerKey: appScaffoldMessengerKey,
      theme: buildTheme(palette),
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Stack(
        children: [
          ?child,
          const RewardOverlayWidget(),
          // Daily-streak milestones: shown over any screen, whichever win paid them.
          const StreakEventHost(),
        ],
      ),
    );
  }
}
