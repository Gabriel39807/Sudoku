import 'package:go_router/go_router.dart';
import '../navigator_key.dart';
import '../../features/legal/domain/legal_documents.dart';
import '../../features/legal/presentation/legal_screens.dart';
import '../../features/menu/presentation/menu_screen.dart';
import '../../features/difficulty/presentation/difficulty_screen.dart';
import '../../features/game/presentation/game_screen.dart';
import '../../features/game/presentation/victory_screen.dart';
import '../../features/game/presentation/defeat_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/stats/presentation/achievements_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/cosmetics/presentation/customization_screen.dart';
import '../../features/challenge/presentation/daily_challenge_screen.dart';
import '../../features/economy/presentation/shop_screen.dart';
import '../../features/wheel/presentation/lucky_wheel_screen.dart';
import '../../features/campaign/presentation/campaign_screen.dart';
import '../../features/campaign/presentation/world_screen.dart';
import '../../features/campaign/domain/campaign_level.dart';
import '../../features/campaign/presentation/campaign_shell_screen.dart';
import '../../features/campaign/domain/sudoku_variant.dart';
import '../../features/learning/presentation/academy_screen.dart';
import '../../features/learning/presentation/lesson_screen.dart';
import '../../features/onboarding/presentation/intro_screen.dart';
import '../../features/onboarding/presentation/gradual_unlock_screen.dart';
import '../../l10n/l10n.dart';

final goRouter = GoRouter(
  navigatorKey: appNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/intro',
      builder: (context, state) => const IntroScreen(),
    ),
    GoRoute(
      path: '/gradual-unlock',
      builder: (context, state) => const GradualUnlockScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => child,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const MenuScreen(),
        ),
        GoRoute(
          path: '/difficulty',
          builder: (context, state) => const DifficultyScreen(),
        ),
        GoRoute(
          path: '/stats',
          builder: (context, state) => const StatsScreen(),
        ),
        GoRoute(
          path: '/achievements',
          builder: (context, state) => const AchievementsScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/legal/privacy',
          builder: (context, state) => LegalDocumentScreen(banner:  context.l10n.appPrivacidad, document: privacyPolicy),
        ),
        GoRoute(
          path: '/legal/terms',
          builder: (context, state) => LegalDocumentScreen(banner:  context.l10n.appTerminos, document: termsOfUse),
        ),
        GoRoute(
          path: '/legal/odds',
          builder: (context, state) => const OddsScreen(),
        ),
        GoRoute(
          path: '/legal/purchases',
          builder: (context, state) => LegalDocumentScreen(banner:  context.l10n.appCompras, document: purchasesPolicy),
        ),
        GoRoute(
          path: '/legal/ads',
          builder: (context, state) => LegalDocumentScreen(banner:  context.l10n.appAnuncios, document: adsPolicy),
        ),
        GoRoute(
          path: '/legal/licenses',
          builder: (context, state) => const LicensesScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/customization',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final initialTab = extra?[ 'initialTab'] as int? ?? 0;
            return CustomizationScreen(initialTab: initialTab);
          },
        ),
        GoRoute(
          path: '/shop',
          builder: (context, state) => const ShopScreen(),
        ),
        GoRoute(
          path: '/daily',
          builder: (context, state) => DailyChallengeScreen(recoveryDate: state.extra as String?),
        ),
        GoRoute(
          path: '/campaign',
          builder: (context, state) => const CampaignScreen(),
        ),
        GoRoute(
          path: '/campaign/world',
          builder: (context, state) => WorldScreen(
            stage: CampaignStage.values.firstWhere(
              (s) => s.datasetStage == state.extra,
              orElse: () => CampaignStage.miniSudoku,
            ),
          ),
        ),
        GoRoute(
          path: '/academy',
          builder: (context, state) => const AcademyScreen(),
        ),
        GoRoute(
          path: '/academy/lesson',
          builder: (context, state) => const LessonScreen(),
        ),
      ],
    ),
    // Full-screen game routes
    GoRoute(
      path: '/game',
      builder: (context, state) {
        final extra = state.extra;
        assert(extra != null && extra is String,  '/game requires difficulty as String');
        return GameScreen(difficulty: extra as String);
      },
    ),
    GoRoute(
      path: '/campaign-game',
      builder: (context, state) {
        final extra = state.extra;
        assert(extra != null && extra is Map,  '/campaign-game requires extra as Map');
        final data = extra as Map<String, dynamic>;
        if (data['restore'] == true) {
          return const CampaignShellScreen(level: 1, variant: SudokuVariant.mini4, restore: true);
        }
        final level = data['level'] as int;
        final variantName = data['variant'] as String;
        final variant = SudokuVariant.values.firstWhere((v) => v.name == variantName);
        return CampaignShellScreen(level: level, variant: variant);
      },
    ),
    GoRoute(
      path: '/victory',
      builder: (context, state) {
        final extra = state.extra;
        assert(extra != null && extra is String,  '/victory requires difficulty as extra');
        return VictoryScreen(difficulty: extra as String);
      },
    ),
    GoRoute(
      path: '/defeat',
      builder: (context, state) {
        final extra = state.extra;
        assert(extra != null && extra is String,  '/defeat requires difficulty as extra');
        return DefeatScreen(difficulty: extra as String);
      },
    ),
    GoRoute(
      path: '/lucky-wheel',
      builder: (context, state) => const LuckyWheelScreen(),
    ),
  ],
);
