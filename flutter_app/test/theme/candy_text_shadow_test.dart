import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Blurred glyph shadows left dark stray digits and icons on the owner's tablet.
  test('the candy text shadow is a hard drop shadow, without blur', () {
    expect(candyTextShadow, isNotEmpty);
    for (final shadow in candyTextShadow) {
      expect(shadow.blurRadius, 0);
      expect(shadow.offset.dy, greaterThan(0));
    }
  });
}
