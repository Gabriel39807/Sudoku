import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ad_cap_storage.dart';
import '../domain/ad_service.dart';

/// The rules of rewarded ads, whatever the network behind them: the player asks,
/// the reward is paid only for a finished ad, and each place has a daily limit.
class RewardedAds {
  final AdService _service;
  final DateTime Function() _now;
  bool _showing = false;

  RewardedAds(this._service, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Whether the button of [placement] should be offered.
  Future<bool> canOffer(AdPlacement placement) async =>
      _service.isReady(placement) &&
      await AdCapStorage.paidOn(placement, _now()) < placement.dailyCap;

  /// Shows an ad and runs [grant] if it was watched to the end. Returns whether
  /// the reward was paid.
  Future<bool> watch(AdPlacement placement, Future<void> Function() grant) async {
    if (_showing) return false;
    _showing = true;
    try {
      if (!await canOffer(placement)) return false;
      if (await _service.show(placement) != AdResult.earned) return false;
      // Counted first: a reward that fails must not leave the limit open.
      await AdCapStorage.recordPaid(placement, _now());
      await grant();
      return true;
    } finally {
      _showing = false;
    }
  }
}

/// Replace with the real network once its SDK is added.
final adServiceProvider = Provider<AdService>((ref) => const NoAdService());

final rewardedAdsProvider =
    Provider<RewardedAds>((ref) => RewardedAds(ref.watch(adServiceProvider)));
