import 'package:flutter/material.dart';
import '../data/campaign_autosave.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/sudoku_variant.dart';
import '../domain/campaign_level.dart';
import '../domain/chest.dart';
import '../../onboarding/application/onboarding_provider.dart';
import '../../game/application/game_provider.dart';
import 'campaign_game_screen.dart';
import 'chest_unlock_screen.dart';

class CampaignShellScreen extends ConsumerStatefulWidget {
  final int level;
  final SudokuVariant variant;
  final bool restore;

  const CampaignShellScreen({
    super.key,
    required this.level,
    required this.variant,
    this.restore = false,
  });

  @override
  ConsumerState<CampaignShellScreen> createState() => _CampaignShellScreenState();
}

class _CampaignShellScreenState extends ConsumerState<CampaignShellScreen> {
  late int _currentLevel;
  late SudokuVariant _currentVariant;
  bool _restoreConsumed = false;
  int _transitionId = 0;

  /// True while the level of the saved game is being read.
  late bool _loadingSave = widget.restore;

  @override
  void initState() {
    super.initState();
    _currentLevel = widget.level;
    _currentVariant = widget.variant;
    _restoreConsumed = !widget.restore;
    if (widget.restore) _adoptSavedLevel();
  }

  /// The route does not know which level was saved: without this the screen
  /// would show, repeat and continue from the level it was opened with.
  Future<void> _adoptSavedLevel() async {
    final saved = await CampaignAutosave.restore();
    if (!mounted) return;
    setState(() {
      _currentLevel = saved?.level ?? _currentLevel;
      _currentVariant = saved?.variant ?? _currentVariant;
      _loadingSave = false;
    });
  }

  /// True while a chest is on screen, so a second tap does not repeat it.
  bool _offering = false;

  Future<void> _onContinue() async {
    if (_offering) return;
    _offering = true;
    try {
      await offerChests(context, ref, ref.read(gameProvider.notifier).campaignLevel);
    } finally {
      _offering = false;
    }
    if (!mounted) return;

    final notifier = ref.read(gameProvider.notifier);

    final currentLevel = notifier.campaignLevel;
    final nextLevel = currentLevel + 1;

    if (currentLevel == 5) {
      final onboarding = ref.read(onboardingProvider);
      if (!onboarding.tutorialCompleted && !onboarding.claimedRewards) {
        context.pushReplacement('/gradual-unlock');
        return;
      }
    }

    // The last level of a world leads to its celebration and crown chest.
    final finished = worldFinishedBy(currentLevel);
    if (finished != null) {
      _openWorld(finished);
      return;
    }

    final stage = CampaignStage.fromLevel(nextLevel);
    if (nextLevel > stage.levelEnd || stage.comingSoon) {
      context.go('/');
      return;
    }

    setState(() {
      _currentLevel = nextLevel;
      _currentVariant = stage.variant;
      _restoreConsumed = true;
      _transitionId++;
    });
  }

  void _onRepeat() {
    final stage = CampaignStage.fromLevel(_currentLevel);
    setState(() {
      _currentVariant = stage.variant;
      _restoreConsumed = true;
      _transitionId++;
    });
  }

  void _onHome() {
    context.go('/');
  }

  /// The world's map, with the campaign and the menu behind it.
  void _openWorld(CampaignStage stage) {
    final router = GoRouter.of(context);
    router.go('/');
    router.push('/campaign');
    router.push('/campaign/world', extra: stage.datasetStage);
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingSave) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
      },
      child: CampaignGameScreen(
        key: ValueKey('campaign_${_currentLevel}_$_transitionId'),
        level: _currentLevel,
        variant: _currentVariant,
        restore: widget.restore && !_restoreConsumed,
        onContinue: _onContinue,
        onRepeat: _onRepeat,
        onHome: _onHome,
        onMap: () => _openWorld(CampaignStage.fromLevel(_currentLevel)),
      ),
    );
  }
}
