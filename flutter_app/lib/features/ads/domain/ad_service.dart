/// Where a rewarded ad can be offered, and how many a day each place pays.
/// The limits keep ads from outgrowing what playing earns.
enum AdPlacement {
  /// Continue a lost game without spending a revive.
  revive(3),

  /// One more spin of the wheel.
  wheelSpin(2),

  /// Recover a missed daily challenge instead of paying tokens.
  recovery(1),

  /// Double the gems of a won game.
  doubleGems(3);

  final int dailyCap;
  const AdPlacement(this.dailyCap);
}

/// How an ad ended. Only [earned] pays.
enum AdResult { earned, dismissed, unavailable }

/// The ad network, as the game sees it.
abstract interface class AdService {
  /// Whether an ad is loaded and can be shown now.
  bool isReady(AdPlacement placement);

  /// Shows the ad and completes once the player is back in the game.
  Future<AdResult> show(AdPlacement placement);
}

/// No network plugged in: nothing is ever offered.
class NoAdService implements AdService {
  const NoAdService();

  @override
  bool isReady(AdPlacement placement) => false;

  @override
  Future<AdResult> show(AdPlacement placement) async => AdResult.unavailable;
}
