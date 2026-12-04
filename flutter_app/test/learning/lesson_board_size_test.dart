import 'dart:ui';

import 'package:flutter_app/features/learning/presentation/lesson_board_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the lesson board fits the height of a landscape tablet', () {
    expect(LessonBoardWidget.sizeFor(const Size(1138, 711)), lessThanOrEqualTo(711 * 0.52));
  });

  test('a phone in portrait keeps using the width', () {
    expect(LessonBoardWidget.sizeFor(const Size(360, 780)), 296);
  });

  test('a tablet in portrait is capped', () {
    expect(LessonBoardWidget.sizeFor(const Size(711, 1138)), 560);
  });
}
