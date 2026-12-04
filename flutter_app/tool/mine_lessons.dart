// Regenerates lib/features/learning/data/lesson_positions.dart:
//   dart run tool/mine_lessons.dart
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter_app/features/learning/domain/technique_finder.dart';

const wanted = 3;

int solutions(List<int> board, [Random? random, int limit = 2]) {
  var best = -1;
  Set<int> options = {};
  final grid = CandidateGrid.fromValues(board);
  for (var i = 0; i < 81; i++) {
    if (board[i] != 0) continue;
    if (best == -1 || grid.candidates[i].length < options.length) {
      best = i;
      options = grid.candidates[i];
    }
  }
  if (best == -1) return 1;
  var count = 0;
  for (final d in options.toList()..shuffle(random)) {
    board[best] = d;
    count += solutions(board, random, limit - count);
    if (count >= limit) {
      // Keeps the filled board for the generator.
      if (limit == 1) return count;
      board[best] = 0;
      return count;
    }
    board[best] = 0;
  }
  return count;
}

List<int> puzzle(Random random) {
  final board = List<int>.filled(81, 0);
  solutions(board, random, 1);
  for (final i in List.generate(81, (i) => i)..shuffle(random)) {
    final value = board[i];
    board[i] = 0;
    if (solutions([...board]) != 1) board[i] = value;
  }
  return board;
}

/// A uniquely solvable puzzle whose givens map onto each other by a half turn.
List<int> symmetricPuzzle(Random random) {
  while (true) {
    final digits = List.generate(9, (i) => i + 1)..shuffle(random);
    final map = <int, int>{digits[0]: digits[0]};
    for (var k = 1; k < 9; k += 2) {
      map[digits[k]] = digits[k + 1];
      map[digits[k + 1]] = digits[k];
    }
    final board = List<int>.filled(81, 0)..[40] = digits[0];
    var steps = 0;
    bool fill(int i) {
      if (i == 40) return true;
      if (++steps > 20000) return false;
      for (final d in List.generate(9, (k) => k + 1)..shuffle(random)) {
        if (CandidateGrid.peers[i].any((p) => board[p] == d)) continue;
        board[i] = d;
        if (!CandidateGrid.peers[80 - i].any((p) => board[p] == map[d])) {
          board[80 - i] = map[d]!;
          if (fill(i + 1)) return true;
          board[80 - i] = 0;
        }
        board[i] = 0;
      }
      return false;
    }

    if (!fill(0)) continue;
    board[40] = 0;
    for (final i in List.generate(40, (i) => i)..shuffle(random)) {
      final a = board[i];
      final b = board[80 - i];
      board[i] = 0;
      board[80 - i] = 0;
      if (solutions([...board]) != 1) {
        board[i] = a;
        board[80 - i] = b;
      }
    }
    if (solutions([...board]) == 1) return board;
  }
}

/// Whether the question about [m] has only one right answer.
bool unambiguous(TechniqueKind kind, TechniqueMatch m, List<TechniqueMatch> all) => switch (kind) {
      TechniqueKind.nakedSingle || TechniqueKind.fullHouse => true,
      TechniqueKind.hiddenSingle =>
        all.where((o) => o.unit == m.unit && o.digits.single == m.digits.single).length == 1,
      TechniqueKind.pointing || TechniqueKind.claiming =>
        all.where((o) => o.unit == m.unit && o.digits.single == m.digits.single).length == 1,
      TechniqueKind.xWing ||
      TechniqueKind.swordfish ||
      TechniqueKind.jellyfish ||
      TechniqueKind.xyWing ||
      TechniqueKind.xyzWing =>
        all.where((o) => o.digits.single == m.digits.single).length == 1,
      _ => m.unit == null || all.where((o) => o.unit == m.unit).length == 1,
    };

void main() {
  final random = Random(7);
  final stored = {for (final k in TechniqueKind.values) k: <String>[]};
  final digitsSeen = {for (final k in TechniqueKind.values) k: <String>{}};

  void record(TechniqueKind kind, CandidateGrid grid, TechniqueMatch m) {
    stored[kind]!.add("LessonPosition('${grid.values.join()}', "
        "'${grid.candidates.map((c) => (c.toList()..sort()).join()).join(',')}', "
        "'${m.key}')");
  }

  // Symmetry only happens in puzzles built for it.
  while (stored[TechniqueKind.gurth]!.length < wanted) {
    final grid = CandidateGrid.fromValues(symmetricPuzzle(random));
    for (final m in TechniqueFinder.find(grid, TechniqueKind.gurth)) {
      if (digitsSeen[TechniqueKind.gurth]!.add(m.digits.join())) {
        record(TechniqueKind.gurth, grid, m);
      }
    }
  }

  bool done() => stored.values.every((l) => l.length >= wanted);

  final clock = Stopwatch()..start();
  for (var n = 0; !done() && clock.elapsed.inSeconds < 1500; n++) {
    final grid = CandidateGrid.fromValues(puzzle(random));
    final used = <TechniqueKind>{};
    while (true) {
      for (final kind in TechniqueKind.values) {
        if (stored[kind]!.length >= wanted || used.contains(kind)) continue;
        final all = TechniqueFinder.find(grid, kind);
        for (final m in all) {
          final answer = m.digits.join();
          if (digitsSeen[kind]!.contains(answer) || !unambiguous(kind, m, all)) continue;
          digitsSeen[kind]!.add(answer);
          used.add(kind);
          record(kind, grid, m);
          break;
        }
      }
      // Advance with the simplest technique that does something.
      TechniqueMatch? step;
      for (final kind in TechniqueKind.values) {
        // The expensive searches are only recorded, never used to advance.
        if (kind.index >= TechniqueKind.nishio.index) break;
        final all = TechniqueFinder.find(grid, kind);
        if (all.isNotEmpty) {
          step = all[random.nextInt(all.length)];
          break;
        }
      }
      if (step == null) break;
      if (step.placement case final cell?) {
        final d = step.digits.single;
        grid.values[cell] = d;
        grid.candidates[cell].clear();
        for (final p in CandidateGrid.peers[cell]) {
          grid.candidates[p].remove(d);
        }
      } else {
        step.eliminations.forEach((cell, digits) => grid.candidates[cell].removeAll(digits));
      }
    }
    if (n % 50 == 0) {
      print('$n ${stored.entries.where((e) => e.value.length < wanted).map((e) => '${e.key.name}:${e.value.length}').join(' ')}');
    }
  }

  final out = StringBuffer()
    ..writeln('// Generated by tool/mine_lessons.dart. Do not edit by hand.')
    ..writeln("import '../domain/technique_finder.dart';")
    ..writeln()
    ..writeln('/// A real moment of a puzzle where a technique applies.')
    ..writeln('class LessonPosition {')
    ..writeln('  final String _values;')
    ..writeln('  final String _candidates;')
    ..writeln('  final String matchKey;')
    ..writeln()
    ..writeln('  const LessonPosition(this._values, this._candidates, this.matchKey);')
    ..writeln()
    ..writeln("  List<int> get values => [for (final c in _values.split('')) int.parse(c)];")
    ..writeln()
    ..writeln('  List<Set<int>> get candidates => [')
    ..writeln("        for (final cell in _candidates.split(','))")
    ..writeln("          {for (final c in cell.split('')) int.parse(c)},")
    ..writeln('      ];')
    ..writeln('}')
    ..writeln()
    ..writeln('const lessonPositions = <TechniqueKind, List<LessonPosition>>{');
  for (final MapEntry(key: kind, value: list) in stored.entries) {
    out.writeln('  TechniqueKind.${kind.name}: [');
    for (final p in list) {
      out.writeln('    $p,');
    }
    out.writeln('  ],');
    print('${kind.name}: ${list.length}');
  }
  out.writeln('};');
  File('lib/features/learning/data/lesson_positions.dart').writeAsStringSync(out.toString());
}
