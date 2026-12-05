import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/special_rewards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('four golden sets reward long streaks', () {
    final golden = SpecialRewards.goals.where((g) => g.title.contains('Dorad')).toList();
    expect(golden.map((g) => g.target), [14, 60, 180, 500]);
    expect(golden.every((g) => g.metric == SpecialMetric.streakDays), isTrue);
    for (final goal in golden) {
      // Gold, whatever the drawing underneath.
      expect(AvatarCatalog.byId('sp_a_${goal.id}')!.color1.r, greaterThan(0.8), reason: goal.id);
    }
  });
}
