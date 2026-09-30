import 'package:flutter_riverpod/flutter_riverpod.dart';

sealed class StreakEvent {
  const StreakEvent();
}

class StreakShieldConsumed extends StreakEvent {
  final int remaining;
  const StreakShieldConsumed(this.remaining);
}

class StreakLost extends StreakEvent {
  const StreakLost();
}

class StreakEventNotifier extends Notifier<StreakEvent?> {
  @override
  StreakEvent? build() => null;

  void emit(StreakEvent? event) {
    state = event;
  }
}

final streakEventProvider = NotifierProvider<StreakEventNotifier, StreakEvent?>(
  StreakEventNotifier.new,
);
