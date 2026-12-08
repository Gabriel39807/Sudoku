import 'dart:async';

import 'package:flutter_app/features/ads/application/rewarded_ads_provider.dart';
import 'package:flutter_app/features/ads/domain/ad_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_ad_service.dart';

void main() {
  late FakeAdService service;
  late DateTime now;
  late RewardedAds ads;
  var granted = 0;
  Future<void> grant() async => granted++;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = FakeAdService();
    now = DateTime.utc(2026, 12, 5, 10);
    ads = RewardedAds(service, now: () => now);
    granted = 0;
  });

  test('the app offers no ads until a real network is plugged in', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final real = container.read(rewardedAdsProvider);

    for (final placement in AdPlacement.values) {
      expect(await real.canOffer(placement), isFalse, reason: placement.name);
      expect(await real.watch(placement, grant), isFalse, reason: placement.name);
    }
    expect(granted, 0);
  });

  test('a finished ad grants the reward once', () async {
    expect(await ads.watch(AdPlacement.revive, grant), isTrue);
    expect(granted, 1);
    expect(service.shown, [AdPlacement.revive]);
  });

  test('closing the ad early gives nothing and costs nothing', () async {
    service.result = AdResult.dismissed;
    expect(await ads.watch(AdPlacement.recovery, grant), isFalse);
    expect(granted, 0);
    expect(await ads.canOffer(AdPlacement.recovery), isTrue);
  });

  test('each placement stops at its own daily limit', () async {
    for (final placement in AdPlacement.values) {
      for (var i = 0; i < placement.dailyCap; i++) {
        expect(await ads.watch(placement, grant), isTrue, reason: '${placement.name} $i');
      }
      expect(await ads.canOffer(placement), isFalse, reason: placement.name);
      expect(await ads.watch(placement, grant), isFalse, reason: placement.name);
    }
    expect(granted, AdPlacement.values.fold<int>(0, (sum, p) => sum + p.dailyCap));
  });

  test('the limits are the ones agreed for the economy', () {
    expect(
      {for (final p in AdPlacement.values) p: p.dailyCap},
      {
        AdPlacement.revive: 3,
        AdPlacement.wheelSpin: 2,
        AdPlacement.recovery: 1,
        AdPlacement.doubleGems: 3,
      },
    );
  });

  test('the limit survives a restart and opens again the next day', () async {
    await ads.watch(AdPlacement.recovery, grant);

    final reopened = RewardedAds(service, now: () => now);
    expect(await reopened.canOffer(AdPlacement.recovery), isFalse);

    now = now.add(const Duration(days: 1));
    expect(await reopened.canOffer(AdPlacement.recovery), isTrue);
  });

  test('a second tap while the ad is on screen is ignored', () async {
    service.onScreen = Completer<AdResult>();
    final first = ads.watch(AdPlacement.doubleGems, grant);
    final second = ads.watch(AdPlacement.doubleGems, grant);
    expect(await second, isFalse);

    service.onScreen!.complete(AdResult.earned);
    expect(await first, isTrue);
    expect(granted, 1);
    expect(service.shown, hasLength(1));
  });
}
