import 'dart:math' as math;

import 'look_unlocks.dart';

/// A shop piece at a discount, for one day.
class DailyDeal {
  final LookKind kind;
  final String id;
  final int fullPrice;
  final int price;

  const DailyDeal(this.kind, this.id, this.fullPrice, this.price);
}

class DailyDeals {
  DailyDeals._();

  static const percentOff = 30;

  /// Four pieces of different sections, the same all day.
  static List<DailyDeal> of(DateTime day) {
    final rng = math.Random(day.year * 10000 + day.month * 100 + day.day);
    final kinds = LookKind.values.toList()..shuffle(rng);
    return [
      for (final kind in kinds.take(4)) _deal(kind, rng),
    ];
  }

  static DailyDeal _deal(LookKind kind, math.Random rng) {
    final ids = [
      for (final id in LookUnlocks.ids(kind))
        if (LookUnlocks.of(kind, id).gems != null) id,
    ];
    final id = ids[rng.nextInt(ids.length)];
    final full = LookUnlocks.of(kind, id).gems!;
    return DailyDeal(kind, id, full, full * (100 - percentOff) ~/ 100);
  }
}
