import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../application/notification_scheduler.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_texts.dart';
import '../../../l10n/catalog/catalog.dart';

/// The real scheduler: Android's own alarms, no server involved.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  // Only Android is set up so far.
  bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_sugar')),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> isAllowed() async {
    if (!_supported) return false;
    await _init();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<void> replaceAll(List<PlannedNotification> items) async {
    if (!_supported) return;
    try {
      await _init();
      await _plugin.cancelAll();
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final text = noticeText(item.kind);
        await _plugin.zonedSchedule(
          id: i + 1,
          title: text.title,
          body: text.body,
          // The same instant, written in UTC: no time zone database needed.
          scheduledDate: tz.TZDateTime.from(item.at, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders',
              tr('Recordatorios'),
              channelDescription: tr('Ruleta, desafío diario y racha'),
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              icon: 'ic_stat_sugar',
            ),
          ),
          // Inexact on purpose: no exact-alarm permission to ask for.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e, st) {
      dev.log('notifications: could not schedule', error: e, stackTrace: st);
    }
  }
}
