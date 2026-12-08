import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/notification_plan.dart';

/// The phone's side of the reminders. The game talks to this; only the real
/// one knows about Android.
abstract class NotificationScheduler {
  /// Asks the system for permission. True when the game may notify.
  Future<bool> requestPermission();

  /// Whether the game may notify right now.
  Future<bool> isAllowed();

  /// Cancels everything planned before and plans [items].
  Future<void> replaceAll(List<PlannedNotification> items);
}

/// Replaced in main by the real scheduler; tests use their own.
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) => const _NoScheduler());

class _NoScheduler implements NotificationScheduler {
  const _NoScheduler();
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<bool> isAllowed() async => false;
  @override
  Future<void> replaceAll(List<PlannedNotification> items) async {}
}
