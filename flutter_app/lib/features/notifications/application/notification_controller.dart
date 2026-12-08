import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../challenge/application/streak_provider.dart';
import '../../economy/application/wallet_provider.dart';
import '../../wheel/data/wheel_storage.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_prefs.dart';
import 'notification_scheduler.dart';

/// Whether today's free spin is already gone. A provider so tests can decide.
final freeSpinUsedLookupProvider = Provider<Future<bool> Function()>(
  (ref) => () async => !(await WheelStorage.hasFreeSpinAvailable()),
);

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationPrefs>(NotificationController.new);

/// Keeps the reminders in step with what the player chose and what they did.
class NotificationController extends Notifier<NotificationPrefs> {
  late Future<void> _ready;
  bool _disposed = false;

  Future<void> get ready => _ready;

  @override
  NotificationPrefs build() {
    ref.onDispose(() => _disposed = true);
    _ready = _load();
    return const NotificationPrefs();
  }

  Future<void> _load() async {
    final loaded = await NotificationPrefs.load();
    if (_disposed) return;
    state = loaded;
  }

  /// Asking is worth it once, after the first win, and only if they never chose.
  bool worthAsking({required bool hasWon}) => hasWon && state.decision == NoticeDecision.undecided;

  /// Asks the system and, if it agrees, turns the reminders on.
  Future<bool> enable() async {
    await _ready;
    final granted = await ref.read(notificationSchedulerProvider).requestPermission();
    await _set(state.copyWith(decision: granted ? NoticeDecision.enabled : NoticeDecision.declined));
    await refresh();
    return granted;
  }

  /// "Not now": remembered so the game does not ask again.
  Future<void> decline() async {
    await _ready;
    await _set(state.copyWith(decision: NoticeDecision.declined));
    await refresh();
  }

  Future<void> turnOff() => decline();

  Future<void> setNotice(NoticeKind kind, bool on) async {
    await _ready;
    await _set(switch (kind) {
      NoticeKind.freeSpin => state.copyWith(freeSpin: on),
      NoticeKind.dailyChallenge => state.copyWith(dailyChallenge: on),
      NoticeKind.streakRisk => state.copyWith(streakRisk: on),
    });
    await refresh();
  }

  Future<void> _set(NotificationPrefs next) async {
    state = next;
    await next.save();
  }

  /// Plans again from what the player has done. Called when the game starts,
  /// goes to the background, or a choice changes. Never throws: a reminder that
  /// cannot be planned must not break the game.
  Future<void> refresh() async {
    try {
      await _ready;
      final scheduler = ref.read(notificationSchedulerProvider);
      if (state.decision != NoticeDecision.enabled || !await scheduler.isAllowed()) {
        await scheduler.replaceAll(const []);
        return;
      }
      final now = ref.read(streakClockProvider)();
      final today = DateTime(now.year, now.month, now.day);
      final streakNotifier = ref.read(streakProvider.notifier);
      await streakNotifier.ready;
      await ref.read(walletProvider.notifier).ready;
      final streak = ref.read(streakProvider);
      final shields = ref.read(walletProvider).streakShields;

      var spinUsed = false;
      try {
        spinUsed = await ref.read(freeSpinUsedLookupProvider)();
      } catch (_) {
        // No clock to ask: simply no spin notice this time.
      }
      if (_disposed) return;

      await scheduler.replaceAll(planNotifications(
        now: now,
        freeSpinUsedToday: spinUsed,
        streakDays: streak.effectiveStreak(today, shields: shields),
        wonToday: streak.completedOn(today),
        choices: state.choices,
      ));
    } catch (e, st) {
      dev.log('notifications: could not plan', error: e, stackTrace: st);
    }
  }
}
