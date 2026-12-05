import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/navigator_key.dart';
import 'app/router/router.dart';
import 'app/scaffold_messenger_key.dart';
import 'app/theme/theme.dart';
import 'core/audio/audio_host.dart';
import 'features/customization/application/customization_provider.dart';
import 'features/economy/application/quest_granter.dart';
import 'features/rewards/presentation/reward_overlay_widget.dart';
import 'features/challenge/application/streak_provider.dart';
import 'features/challenge/presentation/streak_event_host.dart';
import 'features/challenge/presentation/streak_snack_bars.dart';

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
    // Past feats and level prizes are handed over on launch.
    ref.read(questStartupProvider);

    final palette = ref.watch(customizationProvider).palette;
    return StreakSnackBarListener(
      messengerKey: appScaffoldMessengerKey,
      child: MaterialApp.router(
        title: 'Sudoku Classic',
        scaffoldMessengerKey: appScaffoldMessengerKey,
        theme: buildTheme(palette),
        routerConfig: goRouter,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => Stack(
          children: [
            ?child,
            RewardOverlayWidget(navigatorKey: appNavigatorKey),
            // Daily-streak milestones: shown over any screen, whichever win paid them.
            const StreakEventHost(),
            AudioHost(router: goRouter),
          ],
        ),
      ),
    );
  }
}
