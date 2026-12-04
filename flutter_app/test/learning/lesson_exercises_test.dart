import 'package:flutter_app/features/learning/data/lesson_catalog.dart';
import 'package:flutter_app/features/learning/data/lesson_positions.dart';
import 'package:flutter_app/features/learning/domain/lesson.dart';
import 'package:flutter_app/features/learning/domain/technique_finder.dart';
import 'package:flutter_test/flutter_test.dart';

/// All solutions of [values], stopping at two.
List<List<int>> _solve(List<int> values) {
  final board = [...values];
  final found = <List<int>>[];
  void go() {
    if (found.length > 1) return;
    var best = -1;
    Set<int> options = {};
    for (var i = 0; i < 81; i++) {
      if (board[i] != 0) continue;
      final c = CandidateGrid.fromValues(board).candidates[i];
      if (best == -1 || c.length < options.length) {
        best = i;
        options = c;
      }
    }
    if (best == -1) {
      found.add([...board]);
      return;
    }
    for (final d in options) {
      board[best] = d;
      go();
      board[best] = 0;
    }
  }

  go();
  return found;
}

void main() {
  test('every stored position is a real puzzle and its logic is sound', () {
    expect(lessonPositions.keys.toSet(), TechniqueKind.values.toSet());
    for (final MapEntry(key: kind, value: positions) in lessonPositions.entries) {
      expect(positions.length, greaterThanOrEqualTo(2), reason: '$kind');
      for (final p in positions) {
        final solutions = _solve(p.values);
        expect(solutions, hasLength(1), reason: '$kind');
        final solution = solutions.single;
        for (var i = 0; i < 81; i++) {
          if (p.values[i] != 0) continue;
          expect(p.candidates[i], contains(solution[i]), reason: '$kind cell $i');
        }
        final matches = TechniqueFinder.find(CandidateGrid(p.values, p.candidates), kind);
        final match = matches.firstWhere((m) => m.key == p.matchKey);
        for (final MapEntry(key: cell, value: digits) in match.eliminations.entries) {
          expect(digits, isNot(contains(solution[cell])), reason: '$kind cell $cell');
        }
        if (match.placement != null) {
          expect(match.digits.single, solution[match.placement!], reason: '$kind');
        }
      }
    }
  });

  test('covered lessons practise their own technique with varied answers', () {
    for (final MapEntry(key: id, value: kind) in LessonTechniqueRegistry.coveredKinds.entries) {
      final lesson = LessonTechniqueRegistry.byId(id)!;
      expect(lesson.exercises.length, greaterThanOrEqualTo(4), reason: id);
      expect(lesson.demonstration, isNotEmpty, reason: id);
      final boards = {for (final e in lesson.exercises) e.boardValues.join()};
      expect(boards.length, lessonPositions[kind]!.length, reason: id);
      final answers = {
        for (final e in lesson.exercises) (e.correctAnswer as List<int>).join(','),
      };
      expect(answers.length, greaterThan(1), reason: id);
      for (final e in lesson.exercises) {
        expect(
          [PracticeType.tapCell, PracticeType.tapCells, PracticeType.tapCandidate],
          contains(e.type),
        );
        expect(e.correctAnswer as List<int>, isNotEmpty, reason: id);
      }
    }
    expect(LessonTechniqueRegistry.coveredKinds.length, 63);
    expect(LessonTechniqueRegistry.all().length, 65);
  });
}
