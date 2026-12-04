import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/gem_frame.dart';
import 'package:flutter_app/features/game/presentation/widgets/sudoku_board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every animated frame has a style drawn in code', () {
    for (final id in [
      'default',
      'electric_blue',
      'electric_green',
      'infernal_orange',
      'nebula_red',
      'obsidian_purple',
    ]) {
      expect(GemFrameStyle.of(id), isNotNull, reason: id);
    }
    expect(GemFrameStyle.of('gold'), isNull);
  });

  test('the legendary Sovereign frames are drawn too, with a crest', () {
    for (final id in [
      'felfire_sovereign',
      'frostbite_sovereign',
      'infernal_sovereign',
      'void_sovereign',
      'volcanic_sovereign',
    ]) {
      expect(GemFrameStyle.of(id)?.crest, isTrue, reason: id);
    }
    expect(GemFrameStyle.of('default')!.crest, isFalse);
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
