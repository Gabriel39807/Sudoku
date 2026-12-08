import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/navigator_key.dart';
import 'app/router/router.dart';
import 'app/scaffold_messenger_key.dart';
import 'app/theme/theme.dart';
import 'core/audio/audio_host.dart';
import 'features/settings/application/locale_provider.dart';
import 'l10n/l10n.dart';
import 'features/notifications/application/notification_scheduler.dart';
import 'features/notifications/data/local_notification_scheduler.dart';
import 'features/notifications/presentation/notification_host.dart';
import 'features/customization/application/customization_provider.dart';
import 'features/legal/application/font_licenses.dart';
import 'features/legal/domain/legal_info.dart';
import 'features/loading/presentation/startup_gate.dart';
import 'features/economy/application/quest_granter.dart';
import 'features/rewards/presentation/reward_overlay_widget.dart';
import 'features/challenge/application/streak_provider.dart';
import 'features/challenge/presentation/streak_event_host.dart';
import 'features/challenge/presentation/streak_snack_bars.dart';

void main() {
  registerFontLicenses();
  runApp(
    ProviderScope(
      overrides: [notificationSchedulerProvider.overrideWithValue(LocalNotificationScheduler())],
      child: const StartupGate(load: _readSavedGame, child: SudokuApp()),
    ),
  );
}

/// Every screen reads its data from here; read once, they all start at once.
Future<void> _readSavedGame() async {
  await SharedPreferences.getInstance();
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
    final locale = ref.watch(localeProvider);
    return StreakSnackBarListener(
      messengerKey: appScaffoldMessengerKey,
      child: MaterialApp.router(
        title: LegalInfo.appName,
        scaffoldMessengerKey: appScaffoldMessengerKey,
        theme: buildTheme(palette),
        routerConfig: goRouter,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        localeResolutionCallback: (device, supported) => resolveLocale(device, supported),
        builder: (context, child) => Stack(
          children: [
            ?child,
            RewardOverlayWidget(navigatorKey: appNavigatorKey),
            // Daily-streak milestones: shown over any screen, whichever win paid them.
            const StreakEventHost(),
            AudioHost(router: goRouter),
            const NotificationHost(),
          ],
        ),
      ),
    );
  }
}
