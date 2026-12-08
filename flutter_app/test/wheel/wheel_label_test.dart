import 'package:flutter_app/features/wheel/domain/wheel_reward.dart';
import 'package:flutter_app/features/wheel/presentation/widgets/wheel_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A text shadow on a colour emoji is drawn as a black silhouette behind it.
  test('prize icons have no shadow and the numbers keep theirs', () {
    for (final segment in wheelSegments) {
      final reward = segment.reward;
      final spans = WheelPainter.labelSpans(reward, 1);

      expect(spans.first.text, reward.icon, reason: reward.id);
      expect(spans.first.style!.shadows, isNull, reason: reward.id);
      for (final amount in spans.skip(1)) {
        expect(amount.style!.shadows, isNotEmpty, reason: reward.id);
      }
      expect(spans, hasLength(reward.isEmpty ? 1 : 2), reason: reward.id);
    }
  });

  test('the numbers say what each prize gives', () {
    String amountOf(String id) => WheelPainter.labelSpans(
            wheelSegments.firstWhere((s) => s.reward.id == id).reward, 1)
        .last
        .text!;

    expect(amountOf('gem_15'), '15');
    expect(amountOf('free_spin'), '+1');
    expect(amountOf('x2_reward'), 'x2');
  });
}
