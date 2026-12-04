import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/reward_queue_provider.dart';
import 'reward_summary_dialog.dart';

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
        if (!navigatorContext.mounted) break;
        final items = ref.read(rewardQueueProvider.notifier).dequeueAll();
        if (items.isEmpty) break;
        dev.log('[RewardOverlay] Showing ${items.length} rewards');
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
