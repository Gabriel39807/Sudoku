import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/notifications/application/notification_controller.dart';
import 'package:flutter_app/features/notifications/application/notification_scheduler.dart';
import 'package:flutter_app/features/notifications/domain/notification_plan.dart';
import 'package:flutter_app/features/notifications/domain/notification_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeScheduler implements NotificationScheduler {
  _FakeScheduler({this.grants = true});
  bool grants;
  bool allowed = false;
  int asked = 0;
  List<PlannedNotification> planned = const [];
  int replaced = 0;

  @override
  Future<bool> requestPermission() async {
    asked++;
    allowed = grants;
    return grants;
  }

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<void> replaceAll(List<PlannedNotification> items) async {
    replaced++;
    planned = items;
  }
}

final _now = DateTime(2026, 12, 5, 9);

Future<(ProviderContainer, _FakeScheduler)> _open({
  bool grants = true,
  bool spinUsed = false,
  Map<String, Object> saved = const {},
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final fake = _FakeScheduler(grants: grants);
  final container = ProviderContainer(overrides: [
    notificationSchedulerProvider.overrideWithValue(fake),
    streakClockProvider.overrideWithValue(() => _now),
    freeSpinUsedLookupProvider.overrideWithValue(() async => spinUsed),
  ]);
  addTearDown(container.dispose);
  await container.read(notificationControllerProvider.notifier).ready;
  return (container, fake);
}

void main() {
  test('starts undecided and plans nothing', () async {
    final (container, fake) = await _open();
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.undecided);
    await container.read(notificationControllerProvider.notifier).refresh();
    expect(fake.planned, isEmpty);
  });

  test('turning them on asks the system once and plans the notices', () async {
    final (container, fake) = await _open();
    final controller = container.read(notificationControllerProvider.notifier);
    expect(await controller.enable(), isTrue);
    expect(fake.asked, 1);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.enabled);
    expect(fake.planned.map((n) => n.kind), contains(NoticeKind.dailyChallenge));
  });

  test('a refused permission counts as a no and is remembered', () async {
    final (container, fake) = await _open(grants: false);
    final controller = container.read(notificationControllerProvider.notifier);
    expect(await controller.enable(), isFalse);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.declined);
    expect(fake.planned, isEmpty);
    expect((await SharedPreferences.getInstance()).getString('notice_decision'), 'declined');
  });

  test('"not now" never asks the system', () async {
    final (container, fake) = await _open();
    await container.read(notificationControllerProvider.notifier).decline();
    expect(fake.asked, 0);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.declined);
  });

  test('the choice survives a restart', () async {
    final (container, _) = await _open();
    await container.read(notificationControllerProvider.notifier).enable();
    final (again, _) = await _open(saved: {'notice_decision': 'enabled', 'notice_streak': false});
    final prefs = again.read(notificationControllerProvider);
    expect(prefs.decision, NoticeDecision.enabled);
    expect(prefs.streakRisk, isFalse);
  });

  test('a used free spin is announced for tomorrow', () async {
    final (container, fake) = await _open(spinUsed: true);
    await container.read(notificationControllerProvider.notifier).enable();
    expect(fake.planned.map((n) => n.kind), contains(NoticeKind.freeSpin));
  });

  test('switching one notice off replans without it', () async {
    final (container, fake) = await _open(spinUsed: true);
    final controller = container.read(notificationControllerProvider.notifier);
    await controller.enable();
    await controller.setNotice(NoticeKind.freeSpin, false);
    expect(fake.planned.map((n) => n.kind), isNot(contains(NoticeKind.freeSpin)));
    expect(container.read(notificationControllerProvider).freeSpin, isFalse);
  });

  test('if the system permission is taken away, nothing stays planned', () async {
    final (container, fake) = await _open();
    final controller = container.read(notificationControllerProvider.notifier);
    await controller.enable();
    fake.allowed = false;
    await controller.refresh();
    expect(fake.planned, isEmpty);
  });

  test('turning them off cancels what was planned', () async {
    final (container, fake) = await _open();
    final controller = container.read(notificationControllerProvider.notifier);
    await controller.enable();
    expect(fake.planned, isNotEmpty);
    await controller.turnOff();
    expect(fake.planned, isEmpty);
    expect(container.read(notificationControllerProvider).decision, NoticeDecision.declined);
  });

  test('the first win is the moment to ask, and only once', () async {
    final (container, _) = await _open();
    final controller = container.read(notificationControllerProvider.notifier);
    expect(controller.worthAsking(hasWon: false), isFalse);
    expect(controller.worthAsking(hasWon: true), isTrue);
    await controller.decline();
    expect(controller.worthAsking(hasWon: true), isFalse);
  });
}
