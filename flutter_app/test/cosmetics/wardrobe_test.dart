import 'package:flutter_app/features/cosmetics/domain/collections.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the wardrobe lists the classics and only the collection pieces already won', () {
    expect(inWardrobe('geo_circle', owned: false), isTrue);
    expect(inWardrobe('col_a_fresa_0', owned: false), isFalse);
    expect(inWardrobe('col_a_fresa_0', owned: true), isTrue);
  });
}
