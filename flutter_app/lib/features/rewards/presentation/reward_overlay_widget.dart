import '../../../core/audio/audio_events.dart';
import '../../../core/audio/sfx.dart';
import '../../economy/application/quest_granter.dart';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/reward_queue_provider.dart';
import 'reward_summary_dialog.dart';

/// Shows what was held back, waits for the player to close it and opens the
/// gate again. Call it before leaving a result screen.
Future<void> showHeldRewards(BuildContext context, WidgetRef ref) async {
  final gate = ref.read(rewardGateProvider.notifier);
  // The caller navigates after this, so nothing here may keep the player in.
  try {
    // What this result earned by quest joins the same screen.
    debugPrint('[Rewards] syncing quests');
    await ref.read(questGranterProvider).sync().timeout(const Duration(seconds: 2));
    final items = ref.read(rewardQueueProvider.notifier).dequeueAll();
    debugPrint('[Rewards] showing ${items.length}');
    if (items.isNotEmpty && context.mounted) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => RewardSummaryDialog(rewards: [for (final item in items) item.reward]),
      );
    }
    debugPrint('[Rewards] done');
  } catch (error, stack) {
    // Queued rewards stay and are shown by the overlay once the gate opens.
    debugPrint('[Rewards] skipped: $error');
    debugPrintStack(stackTrace: stack);
  } finally {
    gate.release();
  }
}

class RewardOverlayWidget extends ConsumerStatefulWidget {
  const RewardOverlayWidget({super.key, required this.navigatorKey});

  /// Key of the app's root Navigator. This widget is mounted above it, so its
  /// own context cannot open dialogs.
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  ConsumerState<RewardOverlayWidget> createState() =>
      _RewardOverlayWidgetState();
}

class _RewardOverlayWidgetState extends ConsumerState<RewardOverlayWidget> {
  bool _isShowing = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(rewardQueueProvider, (prev, next) {
      if (next.isNotEmpty && !_isShowing) {
        _processQueue();
      }
    });
    ref.listen(rewardGateProvider, (prev, held) {
      if (!held && ref.read(rewardQueueProvider).isNotEmpty) _processQueue();
    });
    return const SizedBox.shrink();
  }

  Future<void> _processQueue() async {
    if (_isShowing) return;
    _isShowing = true;
    try {
      while (mounted) {
        // Checked before dequeuing, so a reward is not lost without a Navigator.
        final navigatorContext = widget.navigatorKey.currentContext;
        if (navigatorContext == null) break;
        // Rewards granted by one event are queued one by one: wait a frame so
        // they all share one screen.
        await WidgetsBinding.instance.endOfFrame;
        if (!navigatorContext.mounted || ref.read(rewardGateProvider)) break;
        final items = ref.read(rewardQueueProvider.notifier).dequeueAll();
        if (items.isEmpty) break;
        dev.log('[RewardOverlay] Showing ${items.length} rewards');
        Sfx.play(AudioEvent.rewardUnlocked);
        await showDialog<void>(
          context: navigatorContext,
          barrierDismissible: false,
          builder: (_) => RewardSummaryDialog(
            rewards: [for (final item in items) item.reward],
          ),
        );
      }
    } finally {
      _isShowing = false;
    }
  }
}
