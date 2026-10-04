import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/game/domain/fog_rule.dart';
import 'package:flutter_test/flutter_test.dart';

bool hidden(int row, int col, {bool fixed = false, int? sr, int? sc, BoardConfig config = BoardConfig.normal9}) =>
    FogRule.isHidden(
      config: config,
      row: row,
      col: col,
      isFixed: fixed,
      selectedRow: sr,
      selectedCol: sc,
    );

void main() {
  group('FogRule', () {
    test('given cells are always visible', () {
      expect(hidden(0, 0, fixed: true), isFalse);
      expect(hidden(8, 8, fixed: true, sr: 0, sc: 0), isFalse);
    });

    test('with no selection everything the player filled is hidden', () {
      expect(hidden(4, 4), isTrue);
    });

    test('the selected cell itself is visible', () {
      expect(hidden(4, 4, sr: 4, sc: 4), isFalse);
    });

    test('its row, column and block are visible', () {
      expect(hidden(4, 0, sr: 4, sc: 4), isFalse); // same row
      expect(hidden(0, 4, sr: 4, sc: 4), isFalse); // same column
      expect(hidden(3, 3, sr: 4, sc: 4), isFalse); // same block
      expect(hidden(5, 5, sr: 4, sc: 4), isFalse); // same block
    });

    test('everything else is hidden', () {
      expect(hidden(0, 0, sr: 4, sc: 4), isTrue);
      expect(hidden(8, 2, sr: 4, sc: 4), isTrue);
    });

    test('uses the blocks of the board size (6x6 has 3x2 blocks)', () {
      // Block of (0,0) in 6x6 is rows 0-1, cols 0-2.
      expect(hidden(1, 2, sr: 0, sc: 0, config: BoardConfig.mini6), isFalse);
      expect(hidden(2, 1, sr: 0, sc: 0, config: BoardConfig.mini6), isTrue);
    });
  });
}
