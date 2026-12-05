import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the classic frame is drawn in code', () {
    expect(GemFrameStyle.of('default'), isNotNull);
    expect(GemFrameStyle.of('gold'), isNull);
  });

  test('a drawn frame is thin and fits the grid exactly', () {
    final fit = SudokuBoardWidget.fitBoard(
        shortestSide: 393, slot: const Size(361, 440), drawnFrame: true);

    expect(fit.canvas, 361);
    expect(fit.grid, moreOrLessEquals(361 * (1 - 2 * GemFrameStyle.inset)));
  });

  test('an image frame keeps its own fit', () {
    final fit = SudokuBoardWidget.fitBoard(
        shortestSide: 393, slot: const Size(361, 440), drawnFrame: false);

    expect(fit.grid, moreOrLessEquals(361 * (1 - 2 * 80 / 1024)));
  });
}
