import 'dart:async';

import 'package:flutter_app/features/ads/domain/ad_service.dart';

/// Plays the part of the ad network: ready or not, and ends as told. Set
/// [onScreen] to keep an ad open until the test closes it.
class FakeAdService implements AdService {
  bool ready = true;
  AdResult result = AdResult.earned;
  Completer<AdResult>? onScreen;
  final shown = <AdPlacement>[];

  @override
  bool isReady(AdPlacement placement) => ready;

  @override
  Future<AdResult> show(AdPlacement placement) {
    shown.add(placement);
    return onScreen?.future ?? Future.value(result);
  }
}
