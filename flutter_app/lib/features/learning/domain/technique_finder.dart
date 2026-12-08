/// Pure Dart: finds solving techniques on a pencil-marked Sudoku grid.
library;

import '../../../l10n/catalog/catalog.dart';

part 'advanced_finders.dart';
part 'master_finders.dart';

enum TechniqueKind {
  fullHouse,
  nakedSingle,
  hiddenSingle,
  pointing,
  claiming,
  nakedPair,
  hiddenPair,
  nakedTriple,
  hiddenTriple,
  nakedQuad,
  hiddenQuad,
  xWing,
  swordfish,
  jellyfish,
  xyWing,
  xyzWing,
  skyscraper,
  stringKite,
  turbotFish,
  emptyRectangle,
  wWing,
  remotePairs,
  coloringTrap,
  coloringWrap,
  xyChain,
  xCycle,
  nishio,
  bowmanBingo,
  trialAndError,
  forcingChain,
  dynamicForcing,
  template,
  patternOverlay,
  alsBasics,
  alsXz,
  aicBasics,
  aicFull,
  niceLoopBasics,
  niceLoopFull,
  uniqueRectangle,
  bugPlusOne,
  finnedXWing,
  wxyzWing,
  multipleColors,
  groupedChain,
  groupedAic,
  deathBlossom,
  krakenFish,
  sueDeCoq,
  mug,
  gurth,
}

class CandidateGrid {
  final List<int> values;

  /// One set per cell, empty for filled cells.
  final List<Set<int>> candidates;

  CandidateGrid(this.values, this.candidates);

  factory CandidateGrid.fromValues(List<int> values) {
    return CandidateGrid([...values], [
      for (var i = 0; i < 81; i++)
        values[i] != 0
            ? <int>{}
            : {
                for (var d = 1; d <= 9; d++)
                  if (!peers[i].any((p) => values[p] == d)) d,
              },
    ]);
  }

  /// Rows are units 0-8, columns 9-17, boxes 18-26.
  static final List<List<int>> units = [
    for (var r = 0; r < 9; r++) [for (var c = 0; c < 9; c++) r * 9 + c],
    for (var c = 0; c < 9; c++) [for (var r = 0; r < 9; r++) r * 9 + c],
    for (var b = 0; b < 9; b++)
      [for (var k = 0; k < 9; k++) (b ~/ 3 * 3 + k ~/ 3) * 9 + b % 3 * 3 + k % 3],
  ];

  static final List<Set<int>> peers = [
    for (var i = 0; i < 81; i++)
      {for (final u in units) if (u.contains(i)) ...u}..remove(i),
  ];

  static String unitName(int unit) => unit < 9
      ? trf('la fila {n}', {'n': unit + 1})
      : unit < 18
          ? trf('la columna {n}', {'n': unit - 8})
          : trf('la caja {n}', {'n': unit - 17});

  static String cellName(int i) => trf('fila {row}, columna {col}', {'row': i ~/ 9 + 1, 'col': i % 9 + 1});
}

/// One occurrence of a technique.
class TechniqueMatch {
  /// Cells that form the pattern.
  final List<int> cells;

  /// Digits the pattern is about.
  final List<int> digits;

  /// Candidates it removes, by cell.
  final Map<int, Set<int>> eliminations;

  /// Unit where the pattern is seen, when there is one.
  final int? unit;

  /// Second unit: the line or box that loses candidates.
  final int? target;

  /// Cell that gets its value, for singles.
  final int? placement;

  const TechniqueMatch({
    required this.cells,
    required this.digits,
    this.eliminations = const {},
    this.unit,
    this.target,
    this.placement,
  });

  String get key => '${cells.join('.')}/${digits.join('.')}/${unit ?? ''}';
}

Iterable<List<T>> _combos<T>(List<T> items, int size, [int from = 0]) sync* {
  if (size == 0) {
    yield [];
    return;
  }
  for (var i = from; i <= items.length - size; i++) {
    for (final rest in _combos(items, size - 1, i + 1)) {
      yield [items[i], ...rest];
    }
  }
}

class TechniqueFinder {
  static List<TechniqueMatch> find(CandidateGrid g, TechniqueKind kind) => switch (kind) {
        TechniqueKind.fullHouse => _fullHouse(g),
        TechniqueKind.nakedSingle => _nakedSingle(g),
        TechniqueKind.hiddenSingle => _hiddenSingle(g),
        TechniqueKind.pointing => _locked(g, fromBox: true),
        TechniqueKind.claiming => _locked(g, fromBox: false),
        TechniqueKind.nakedPair => _nakedSubset(g, 2),
        TechniqueKind.hiddenPair => _hiddenSubset(g, 2),
        TechniqueKind.nakedTriple => _nakedSubset(g, 3),
        TechniqueKind.hiddenTriple => _hiddenSubset(g, 3),
        TechniqueKind.nakedQuad => _nakedSubset(g, 4),
        TechniqueKind.hiddenQuad => _hiddenSubset(g, 4),
        TechniqueKind.xWing => _fish(g, 2),
        TechniqueKind.swordfish => _fish(g, 3),
        TechniqueKind.jellyfish => _fish(g, 4),
        TechniqueKind.xyWing => _wing(g, xyz: false),
        TechniqueKind.xyzWing => _wing(g, xyz: true),
        TechniqueKind.skyscraper => _twoLinks(g, TechniqueKind.skyscraper),
        TechniqueKind.stringKite => _twoLinks(g, TechniqueKind.stringKite),
        TechniqueKind.turbotFish => _twoLinks(g, TechniqueKind.turbotFish),
        TechniqueKind.emptyRectangle => _emptyRectangle(g),
        TechniqueKind.wWing => _wWing(g),
        TechniqueKind.remotePairs => _remotePairs(g),
        TechniqueKind.coloringTrap => _coloring(g, wrap: false),
        TechniqueKind.coloringWrap => _coloring(g, wrap: true),
        TechniqueKind.xyChain => _xyChain(g),
        TechniqueKind.xCycle => _xCycle(g),
        TechniqueKind.nishio => advancedFinders(g, TechniqueKind.nishio),
        TechniqueKind.bowmanBingo => advancedFinders(g, TechniqueKind.bowmanBingo),
        TechniqueKind.trialAndError => advancedFinders(g, TechniqueKind.trialAndError),
        TechniqueKind.forcingChain => advancedFinders(g, TechniqueKind.forcingChain),
        TechniqueKind.dynamicForcing => advancedFinders(g, TechniqueKind.dynamicForcing),
        TechniqueKind.template => advancedFinders(g, TechniqueKind.template),
        TechniqueKind.patternOverlay => advancedFinders(g, TechniqueKind.patternOverlay),
        TechniqueKind.alsBasics => advancedFinders(g, TechniqueKind.alsBasics),
        TechniqueKind.alsXz => advancedFinders(g, TechniqueKind.alsXz),
        TechniqueKind.aicBasics => advancedFinders(g, TechniqueKind.aicBasics),
        TechniqueKind.aicFull => advancedFinders(g, TechniqueKind.aicFull),
        TechniqueKind.niceLoopBasics => advancedFinders(g, TechniqueKind.niceLoopBasics),
        TechniqueKind.niceLoopFull => advancedFinders(g, TechniqueKind.niceLoopFull),
        TechniqueKind.uniqueRectangle => advancedFinders(g, TechniqueKind.uniqueRectangle),
        TechniqueKind.bugPlusOne => advancedFinders(g, TechniqueKind.bugPlusOne),
        TechniqueKind.finnedXWing => advancedFinders(g, TechniqueKind.finnedXWing),
        TechniqueKind.wxyzWing => advancedFinders(g, TechniqueKind.wxyzWing),
        TechniqueKind.multipleColors => masterFinders(g, TechniqueKind.multipleColors),
        TechniqueKind.groupedChain => masterFinders(g, TechniqueKind.groupedChain),
        TechniqueKind.groupedAic => masterFinders(g, TechniqueKind.groupedAic),
        TechniqueKind.deathBlossom => masterFinders(g, TechniqueKind.deathBlossom),
        TechniqueKind.krakenFish => masterFinders(g, TechniqueKind.krakenFish),
        TechniqueKind.sueDeCoq => masterFinders(g, TechniqueKind.sueDeCoq),
        TechniqueKind.mug => masterFinders(g, TechniqueKind.mug),
        TechniqueKind.gurth => masterFinders(g, TechniqueKind.gurth),
      };

  static bool _sees(int a, int b) => CandidateGrid.peers[a].contains(b);

  /// Cells outside [pattern] that see both ends and hold any of [digits].
  static Map<int, Set<int>> _seenByBoth(
          CandidateGrid g, int a, int b, List<int> pattern, Set<int> digits) =>
      _remove(
          g,
          CandidateGrid.peers[a]
              .intersection(CandidateGrid.peers[b])
              .where((i) => !pattern.contains(i)),
          digits);

  /// Units where [d] has exactly two places, in both directions.
  static List<(int, int, int)> _strongLinks(CandidateGrid g, int d) => [
        for (var u = 0; u < 27; u++)
          if (_where(g, CandidateGrid.units[u], d) case [final a, final b]) ...[
            (a, b, u),
            (b, a, u),
          ],
      ];

  /// Two strong links joined by sight: skyscraper, 2-string kite or turbot fish.
  static List<TechniqueMatch> _twoLinks(CandidateGrid g, TechniqueKind kind) {
    final found = <String, TechniqueMatch>{};
    for (var d = 1; d <= 9; d++) {
      final links = _strongLinks(g, d);
      for (final (a, b, u) in links) {
        for (final (c, e, v) in links) {
          final cells = [a, b, c, e];
          if (u == v || cells.toSet().length != 4 || !_sees(b, c)) continue;
          final lineU = u ~/ 9;
          final lineV = v ~/ 9;
          final sameBox = b ~/ 27 == c ~/ 27 && b % 9 ~/ 3 == c % 9 ~/ 3;
          final skyscraper = lineU == lineV &&
              lineU < 2 &&
              (lineU == 0 ? b % 9 == c % 9 : b ~/ 9 == c ~/ 9);
          final kite = lineU < 2 && lineV < 2 && lineU != lineV && sameBox;
          final fits = switch (kind) {
            TechniqueKind.skyscraper => skyscraper,
            TechniqueKind.stringKite => kite,
            _ => lineU == 2 || lineV == 2,
          };
          if (!fits) continue;
          final elims = _seenByBoth(g, a, e, cells, {d});
          if (elims.isEmpty) continue;
          found['${([...cells]..sort()).join('.')}/$d'] =
              TechniqueMatch(cells: cells, digits: [d], eliminations: elims);
        }
      }
    }
    return found.values.toList();
  }

  static List<TechniqueMatch> _emptyRectangle(CandidateGrid g) {
    final found = <TechniqueMatch>[];
    for (var d = 1; d <= 9; d++) {
      for (var box = 0; box < 9; box++) {
        final inBox = _where(g, CandidateGrid.units[18 + box], d);
        if (inBox.length < 3) continue;
        for (var r = box ~/ 3 * 3; r < box ~/ 3 * 3 + 3; r++) {
          for (var c = box % 3 * 3; c < box % 3 * 3 + 3; c++) {
            if (!inBox.every((i) => i ~/ 9 == r || i % 9 == c)) continue;
            if (!inBox.any((i) => i ~/ 9 == r && i % 9 != c)) continue;
            if (!inBox.any((i) => i % 9 == c && i ~/ 9 != r)) continue;
            for (final (p, q, u) in _strongLinks(g, d)) {
              if (u >= 18 || inBox.contains(p) || inBox.contains(q)) continue;
              final int target;
              if (u >= 9 && p ~/ 9 == r) {
                target = q ~/ 9 * 9 + c;
              } else if (u < 9 && p % 9 == c) {
                target = r * 9 + q % 9;
              } else {
                continue;
              }
              if (inBox.contains(target) || target == p || target == q) continue;
              if (CandidateGrid.units[18 + box].contains(target)) continue;
              if (!g.candidates[target].contains(d)) continue;
              found.add(TechniqueMatch(cells: [...inBox, p, q], digits: [d], eliminations: {
                target: {d},
              }));
            }
          }
        }
      }
    }
    return found;
  }

  static List<int> _bivalue(CandidateGrid g) =>
      [for (var i = 0; i < 81; i++) if (g.candidates[i].length == 2) i];

  static List<TechniqueMatch> _wWing(CandidateGrid g) {
    final found = <TechniqueMatch>[];
    for (final pair in _combos(_bivalue(g), 2)) {
      final [x, y] = pair;
      final digits = g.candidates[x];
      if (_sees(x, y) || !g.candidates[y].containsAll(digits)) continue;
      for (final a in digits) {
        final b = digits.firstWhere((d) => d != a);
        for (final (p, q, _) in _strongLinks(g, a)) {
          if ({x, y, p, q}.length != 4 || !_sees(p, x) || !_sees(q, y)) continue;
          final cells = [x, p, q, y];
          final elims = _seenByBoth(g, x, y, cells, {b});
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(cells: cells, digits: [b], eliminations: elims));
        }
      }
    }
    return found;
  }

  static List<TechniqueMatch> _remotePairs(CandidateGrid g) {
    final found = <TechniqueMatch>[];
    final bivalue = _bivalue(g);
    for (final start in bivalue) {
      final digits = g.candidates[start];
      final same = [
        for (final i in bivalue)
          if (g.candidates[i].containsAll(digits)) i,
      ];
      // Breadth first, so each chain is the shortest one between its ends.
      final queue = [
        [start],
      ];
      final seen = {start};
      for (var head = 0; head < queue.length; head++) {
        final path = queue[head];
        if (path.length >= 4 && path.length.isEven && start < path.last) {
          final elims = _seenByBoth(g, start, path.last, path, digits);
          if (elims.isNotEmpty) {
            found.add(TechniqueMatch(
                cells: path, digits: digits.toList()..sort(), eliminations: elims));
          }
        }
        for (final next in same) {
          if (_sees(path.last, next) && seen.add(next)) queue.add([...path, next]);
        }
      }
    }
    return found;
  }

  /// Simple colouring: [wrap] when one colour sees itself, otherwise cells that see both.
  static List<TechniqueMatch> _coloring(CandidateGrid g, {required bool wrap}) {
    final found = <TechniqueMatch>[];
    for (var d = 1; d <= 9; d++) {
      final links = _strongLinks(g, d);
      final done = <int>{};
      for (final (root, _, _) in links) {
        if (done.contains(root)) continue;
        final color = {root: 0};
        final queue = [root];
        var consistent = true;
        for (var head = 0; head < queue.length; head++) {
          final cell = queue[head];
          for (final (a, b, _) in links) {
            if (a != cell) continue;
            if (!color.containsKey(b)) {
              color[b] = 1 - color[cell]!;
              queue.add(b);
            } else if (color[b] == color[cell]) {
              consistent = false;
            }
          }
        }
        done.addAll(queue);
        if (!consistent || queue.length < 4) continue;
        List<int> of(int c) => [for (final i in queue) if (color[i] == c) i];
        if (wrap) {
          for (var c = 0; c < 2; c++) {
            final group = of(c);
            if (!_combos(group, 2).any((p) => _sees(p[0], p[1]))) continue;
            found.add(TechniqueMatch(cells: queue, digits: [d], eliminations: {
              for (final i in group) i: {d},
            }));
          }
        } else {
          final elims = _remove(
              g,
              [
                for (var i = 0; i < 81; i++)
                  if (!color.containsKey(i) &&
                      of(0).any((a) => _sees(i, a)) &&
                      of(1).any((b) => _sees(i, b)))
                    i,
              ],
              {d});
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(cells: queue, digits: [d], eliminations: elims));
        }
      }
    }
    return found;
  }

  /// Chains of two-candidate cells, four to six long (three is the XY-Wing).
  static List<TechniqueMatch> _xyChain(CandidateGrid g) {
    final found = <String, TechniqueMatch>{};
    final bivalue = _bivalue(g);
    void grow(List<int> path, int carried, int z) {
      if (path.length >= 4 && carried == z) {
        final elims = _seenByBoth(g, path.first, path.last, path, {z});
        if (elims.isNotEmpty) {
          final key = '${([path.first, path.last]..sort()).join('.')}/$z';
          final old = found[key];
          if (old == null || old.cells.length > path.length) {
            found[key] = TechniqueMatch(cells: [...path], digits: [z], eliminations: elims);
          }
        }
      }
      if (path.length == 6) return;
      for (final next in bivalue) {
        final c = g.candidates[next];
        if (path.contains(next) || !c.contains(carried) || !_sees(path.last, next)) continue;
        grow([...path, next], c.firstWhere((d) => d != carried), z);
      }
    }

    for (final start in bivalue) {
      for (final z in g.candidates[start]) {
        grow([start], g.candidates[start].firstWhere((d) => d != z), z);
      }
    }
    return found.values.toList();
  }

  /// Single digit chain of three strong links (six cells).
  static List<TechniqueMatch> _xCycle(CandidateGrid g) {
    final found = <String, TechniqueMatch>{};
    for (var d = 1; d <= 9; d++) {
      final links = _strongLinks(g, d);
      void grow(List<int> path) {
        if (path.length == 6) {
          final elims = _seenByBoth(g, path.first, path.last, path, {d});
          if (elims.isEmpty) return;
          found['${([...path]..sort()).join('.')}/$d'] =
              TechniqueMatch(cells: path, digits: [d], eliminations: elims);
          return;
        }
        for (final (a, b, _) in links) {
          if (path.contains(a) || path.contains(b) || !_sees(path.last, a)) continue;
          grow([...path, a, b]);
        }
      }

      for (final (a, b, _) in links) {
        grow([a, b]);
      }
    }
    return found.values.toList();
  }

  static List<int> _where(CandidateGrid g, List<int> cells, int digit) =>
      [for (final i in cells) if (g.candidates[i].contains(digit)) i];

  static Map<int, Set<int>> _remove(CandidateGrid g, Iterable<int> cells, Set<int> digits) => {
        for (final i in cells)
          if (g.candidates[i].any(digits.contains))
            i: g.candidates[i].intersection(digits),
      };

  static List<TechniqueMatch> _fullHouse(CandidateGrid g) => [
        for (var u = 0; u < 27; u++)
          if (CandidateGrid.units[u].where((i) => g.values[i] == 0).toList()
              case [final cell] when g.candidates[cell].length == 1)
            TechniqueMatch(
                cells: [cell], digits: [...g.candidates[cell]], unit: u, placement: cell),
      ];

  static List<TechniqueMatch> _nakedSingle(CandidateGrid g) => [
        for (var i = 0; i < 81; i++)
          if (g.candidates[i].length == 1)
            TechniqueMatch(cells: [i], digits: [...g.candidates[i]], placement: i),
      ];

  static List<TechniqueMatch> _hiddenSingle(CandidateGrid g) => [
        for (var u = 0; u < 27; u++)
          for (var d = 1; d <= 9; d++)
            if (_where(g, CandidateGrid.units[u], d)
                case [final cell] when g.candidates[cell].length > 1)
              TechniqueMatch(cells: [cell], digits: [d], unit: u, placement: cell),
      ];

  /// Pointing ([fromBox]) and box-line reduction.
  static List<TechniqueMatch> _locked(CandidateGrid g, {required bool fromBox}) {
    final found = <TechniqueMatch>[];
    final sources = fromBox ? [for (var u = 18; u < 27; u++) u] : [for (var u = 0; u < 18; u++) u];
    final targets = fromBox ? [for (var u = 0; u < 18; u++) u] : [for (var u = 18; u < 27; u++) u];
    for (final source in sources) {
      for (var d = 1; d <= 9; d++) {
        final cells = _where(g, CandidateGrid.units[source], d);
        if (cells.length < 2) continue;
        for (final target in targets) {
          final unit = CandidateGrid.units[target];
          if (!cells.every(unit.contains)) continue;
          final elims = _remove(g, unit.where((i) => !cells.contains(i)), {d});
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(
              cells: cells, digits: [d], eliminations: elims, unit: source, target: target));
        }
      }
    }
    return found;
  }

  static List<TechniqueMatch> _nakedSubset(CandidateGrid g, int size) {
    final found = <TechniqueMatch>[];
    for (var u = 0; u < 27; u++) {
      final empty = [for (final i in CandidateGrid.units[u]) if (g.values[i] == 0) i];
      final usable = [
        for (final i in empty)
          if (g.candidates[i].length >= 2 && g.candidates[i].length <= size) i,
      ];
      for (final cells in _combos(usable, size)) {
        final digits = {for (final i in cells) ...g.candidates[i]};
        if (digits.length != size) continue;
        final elims = _remove(g, empty.where((i) => !cells.contains(i)), digits);
        if (elims.isEmpty) continue;
        found.add(TechniqueMatch(
            cells: cells, digits: digits.toList()..sort(), eliminations: elims, unit: u));
      }
    }
    return found;
  }

  static List<TechniqueMatch> _hiddenSubset(CandidateGrid g, int size) {
    final found = <TechniqueMatch>[];
    for (var u = 0; u < 27; u++) {
      final unit = CandidateGrid.units[u];
      final digits = [
        for (var d = 1; d <= 9; d++)
          if (_where(g, unit, d).length case final n when n >= 2 && n <= size) d,
      ];
      for (final combo in _combos(digits, size)) {
        final cells = [for (final i in unit) if (g.candidates[i].any(combo.contains)) i];
        if (cells.length != size) continue;
        final others = {for (var d = 1; d <= 9; d++) if (!combo.contains(d)) d};
        final elims = _remove(g, cells, others);
        if (elims.isEmpty) continue;
        found.add(TechniqueMatch(cells: cells, digits: combo, eliminations: elims, unit: u));
      }
    }
    return found;
  }

  static List<TechniqueMatch> _fish(CandidateGrid g, int size) {
    final found = <TechniqueMatch>[];
    for (var d = 1; d <= 9; d++) {
      // Base rows covered by columns, then the other way round.
      for (final (base, cover) in const [(0, 9), (9, 0)]) {
        final lines = [
          for (var u = base; u < base + 9; u++)
            if (_where(g, CandidateGrid.units[u], d).length case final n when n >= 2 && n <= size)
              u,
        ];
        for (final combo in _combos(lines, size)) {
          final cells = [for (final u in combo) ..._where(g, CandidateGrid.units[u], d)];
          final covers = {for (final i in cells) cover == 9 ? 9 + i % 9 : i ~/ 9};
          if (covers.length != size) continue;
          final elims = _remove(
              g,
              [for (final u in covers) ...CandidateGrid.units[u]].where((i) => !cells.contains(i)),
              {d});
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(
              cells: cells..sort(), digits: [d], eliminations: elims, unit: combo.first));
        }
      }
    }
    return found;
  }

  /// XY-Wing, or XYZ-Wing when the pivot also holds the removed digit.
  static List<TechniqueMatch> _wing(CandidateGrid g, {required bool xyz}) {
    final found = <TechniqueMatch>[];
    final bivalue = [for (var i = 0; i < 81; i++) if (g.candidates[i].length == 2) i];
    for (var pivot = 0; pivot < 81; pivot++) {
      final p = g.candidates[pivot];
      if (p.length != (xyz ? 3 : 2)) continue;
      final wings = bivalue.where(CandidateGrid.peers[pivot].contains).toList();
      for (final pair in _combos(wings, 2)) {
        final a = g.candidates[pair[0]];
        final b = g.candidates[pair[1]];
        final common = a.intersection(b);
        if (common.length != 1) continue;
        final z = common.single;
        final union = {...a, ...b};
        final fits = xyz
            ? union.length == 3 && union.containsAll(p)
            : !p.contains(z) && union.length == 3 && union.difference({z}).containsAll(p);
        if (!fits) continue;
        final seen = [
          for (var i = 0; i < 81; i++)
            if (i != pivot &&
                !pair.contains(i) &&
                pair.every(CandidateGrid.peers[i].contains) &&
                (!xyz || CandidateGrid.peers[i].contains(pivot)))
              i,
        ];
        final elims = _remove(g, seen, {z});
        if (elims.isEmpty) continue;
        found.add(TechniqueMatch(cells: [pivot, ...pair], digits: [z], eliminations: elims));
      }
    }
    return found;
  }
}
