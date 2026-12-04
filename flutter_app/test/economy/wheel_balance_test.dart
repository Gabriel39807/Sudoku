import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_test/flutter_test.dart';

/// Average tokens a spin gives back, counting hints and notes at shop price and
/// the extra spins of "free spin".
double _tokensPerSpin() {
  var tokens = 0.0;
  var freeSpins = 0.0;
  for (final s in wheelSegments) {
    final share = s.weight / totalWeight;
    final r = s.reward;
    tokens += share *
        switch (r.kind) {
          WheelPrizeKind.tokens => r.amount,
          WheelPrizeKind.hints => r.amount * EconomyConfig.hintTokenCost,
          WheelPrizeKind.advancedNotes => r.amount * EconomyConfig.advancedNoteTokenCost,
          _ => 0,
        };
    if (r.kind == WheelPrizeKind.freeSpin) freeSpins += share * r.amount;
  }
  return tokens / (1 - freeSpins);
}

void main() {
  test('bought spins never pay back more tokens than they cost', () {
    for (final pack in EconomyConfig.wheelTokenSpinPacks) {
      final price = pack.tokenCost / pack.spins;
      // 10 % headroom for the x2 prize.
      expect(_tokensPerSpin() * 1.1, lessThan(price), reason: '${pack.spins} spins');
      expect(_tokensPerSpin(), greaterThan(price * 0.4), reason: 'too stingy');
    }
  });
}
