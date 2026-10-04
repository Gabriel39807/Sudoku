import '../../campaign/domain/sudoku_variant.dart';

/// Fog (boss mechanic): the cells the player filled are only visible while
/// they share a row, column or block with the selected cell. Given cells
/// (the clues of the puzzle) are always visible, and with nothing selected every
/// cell the player filled is hidden.
class FogRule {
  FogRule._();

  /// True when the cell at ([row], [col]) must be drawn hidden.
  static bool isHidden({
    required BoardConfig config,
    required int row,
    required int col,
    required bool isFixed,
    required int? selectedRow,
    required int? selectedCol,
  }) {
    if (isFixed) return false;
    if (selectedRow == null || selectedCol == null) return true;
    if (row == selectedRow || col == selectedCol) return false;
    return config.blockOf(row, col) != config.blockOf(selectedRow, selectedCol);
  }
}
