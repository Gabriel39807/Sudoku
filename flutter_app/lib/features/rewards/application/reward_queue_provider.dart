import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cosmetics/domain/unlock_reward.dart';

class QueuedRewardItem {
  final UnlockReward reward;
  QueuedRewardItem({required this.reward});
}

class RewardQueueNotifier extends Notifier<List<QueuedRewardItem>> {
  @override
  List<QueuedRewardItem> build() => [];

  void enqueue(UnlockReward reward) {
    state = [...state, QueuedRewardItem(reward: reward)];
  }

  List<QueuedRewardItem> dequeueAll() {
    final items = state;
    if (items.isNotEmpty) state = [];
    return items;
  }
}

/// Closed while a game result is on screen, so rewards never cover it.
class RewardGateNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void hold() => state = true;
  void release() => state = false;
}

final rewardGateProvider = NotifierProvider<RewardGateNotifier, bool>(RewardGateNotifier.new);

final rewardQueueProvider =
    NotifierProvider<RewardQueueNotifier, List<QueuedRewardItem>>(
  RewardQueueNotifier.new,
);
