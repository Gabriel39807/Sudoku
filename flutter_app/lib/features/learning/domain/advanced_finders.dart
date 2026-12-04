part of 'technique_finder.dart';

/// Chains, almost locked sets, trials, templates and uniqueness patterns.
List<TechniqueMatch> advancedFinders(CandidateGrid g, TechniqueKind kind) => switch (kind) {
      TechniqueKind.nishio => _trial(g, oneDigit: true),
      TechniqueKind.bowmanBingo => _trial(g, oneDigit: false),
      TechniqueKind.trialAndError => _trialPlacement(g),
      TechniqueKind.forcingChain => _forcing(g),
      TechniqueKind.dynamicForcing => _dynamicForcing(g),
      TechniqueKind.template => _templates(g, place: false),
      TechniqueKind.patternOverlay => _templates(g, place: true),
      TechniqueKind.alsBasics => _alsXz(g, small: true),
      TechniqueKind.alsXz => _alsXz(g, small: false),
      TechniqueKind.aicBasics => _aic(g, _Chain.sameDigit),
      TechniqueKind.aicFull => _aic(g, _Chain.twoDigits),
      TechniqueKind.niceLoopBasics => _aic(g, _Chain.shortLoop),
      TechniqueKind.niceLoopFull => _aic(g, _Chain.longLoop),
      TechniqueKind.uniqueRectangle => _uniqueRectangle(g),
      TechniqueKind.bugPlusOne => _bugPlusOne(g),
      TechniqueKind.finnedXWing => _finnedXWing(g),
      TechniqueKind.wxyzWing => _wxyzWing(g),
      _ => const [],
    };

bool _peer(int a, int b) => CandidateGrid.peers[a].contains(b);

// ── Trials ────────────────────────────────────────────────────────

/// A copy of the grid being filled with forced moves.
class _Sim {
  final List<int> values;
  final List<Set<int>> cands;
  bool broken = false;

  _Sim(CandidateGrid g)
      : values = [...g.values],
        cands = [for (final c in g.candidates) {...c}];

  void place(int cell, int d) {
    if (values[cell] != 0) {
      broken = broken || values[cell] != d;
      return;
    }
    if (!cands[cell].contains(d)) {
      broken = true;
      return;
    }
    values[cell] = d;
    cands[cell].clear();
    for (final p in CandidateGrid.peers[cell]) {
      cands[p].remove(d);
    }
  }

  /// Applies singles (and locked candidates) until nothing moves.
  void run({int? only, bool locked = false}) {
    var moved = true;
    while (moved && !broken) {
      moved = false;
      if (only == null) {
        for (var i = 0; i < 81 && !broken; i++) {
          if (values[i] != 0) continue;
          if (cands[i].isEmpty) {
            broken = true;
          } else if (cands[i].length == 1) {
            place(i, cands[i].single);
            moved = true;
          }
        }
      }
      for (var u = 0; u < 27 && !broken; u++) {
        for (var d = only ?? 1; d <= (only ?? 9) && !broken; d++) {
          final unit = CandidateGrid.units[u];
          if (unit.any((i) => values[i] == d)) continue;
          final spots = [for (final i in unit) if (cands[i].contains(d)) i];
          if (spots.isEmpty) {
            broken = true;
          } else if (spots.length == 1) {
            place(spots.single, d);
            moved = true;
          }
        }
      }
      if (locked && !moved && !broken) {
        final grid = CandidateGrid(values, cands);
        for (final kind in const [TechniqueKind.pointing, TechniqueKind.claiming]) {
          for (final m in TechniqueFinder.find(grid, kind)) {
            m.eliminations.forEach((cell, digits) {
              for (final d in digits) {
                if (cands[cell].remove(d)) moved = true;
              }
            });
          }
        }
      }
    }
  }
}

_Sim _assume(CandidateGrid g, int cell, int d, {int? only, bool locked = false}) =>
    _Sim(g)
      ..place(cell, d)
      ..run(only: only, locked: locked);

List<TechniqueMatch> _trial(CandidateGrid g, {required bool oneDigit}) => [
      for (var i = 0; i < 81; i++)
        for (final d in g.candidates[i])
          if (g.candidates[i].length > 1 &&
              _assume(g, i, d, only: oneDigit ? d : null).broken &&
              (oneDigit || !_assume(g, i, d, only: d).broken))
            TechniqueMatch(cells: [i], digits: [d], eliminations: {
              i: {d},
            }),
    ];

List<TechniqueMatch> _trialPlacement(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (var i = 0; i < 81; i++) {
    if (g.candidates[i].length != 2) continue;
    final [a, b] = g.candidates[i].toList();
    for (final (wrong, right) in [(a, b), (b, a)]) {
      if (_assume(g, i, wrong).broken) {
        found.add(TechniqueMatch(cells: [i], digits: [right], placement: i));
      }
    }
  }
  return found;
}

/// Every candidate of a cell forces the same value somewhere else.
List<TechniqueMatch> _forcing(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (var i = 0; i < 81; i++) {
    final options = g.candidates[i];
    if (options.length < 2 || options.length > 3) continue;
    final sims = [for (final d in options) _assume(g, i, d)];
    if (sims.any((s) => s.broken)) continue;
    for (var j = 0; j < 81; j++) {
      final v = sims.first.values[j];
      if (j == i || v == 0 || g.values[j] != 0 || g.candidates[j].length == 1) continue;
      if (sims.every((s) => s.values[j] == v)) {
        found.add(TechniqueMatch(cells: [i], digits: [v], placement: j));
      }
    }
  }
  return found;
}

/// Same, but needing locked candidates, and ending in an elimination.
List<TechniqueMatch> _dynamicForcing(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (var i = 0; i < 81; i++) {
    final options = g.candidates[i];
    if (options.length < 2 || options.length > 3) continue;
    final sims = [for (final d in options) _assume(g, i, d, locked: true)];
    if (sims.any((s) => s.broken)) continue;
    final simple = [for (final d in options) _assume(g, i, d)];
    for (var j = 0; j < 81; j++) {
      if (j == i) continue;
      for (final d in g.candidates[j]) {
        bool gone(_Sim s) => !s.cands[j].contains(d) && s.values[j] != d;
        if (sims.every(gone) && !simple.every(gone)) {
          found.add(TechniqueMatch(cells: [i], digits: [d], eliminations: {
            j: {d},
          }));
        }
      }
    }
  }
  return found;
}

// ── Templates ─────────────────────────────────────────────────────

/// Every way of placing the nine copies of [d].
List<List<int>> _placements(CandidateGrid g, int d) {
  final found = <List<int>>[];
  final chosen = <int>[];
  void row(int r) {
    if (r == 9) {
      found.add([...chosen]);
      return;
    }
    for (var i = r * 9; i < r * 9 + 9; i++) {
      if (g.values[i] != d && !g.candidates[i].contains(d)) continue;
      if (chosen.any((c) => _peer(c, i))) continue;
      chosen.add(i);
      row(r + 1);
      chosen.removeLast();
    }
  }

  row(0);
  return found;
}

List<TechniqueMatch> _templates(CandidateGrid g, {required bool place}) {
  final found = <TechniqueMatch>[];
  for (var d = 1; d <= 9; d++) {
    final all = _placements(g, d);
    if (all.isEmpty) continue;
    final count = List<int>.filled(81, 0);
    for (final t in all) {
      for (final i in t) {
        count[i]++;
      }
    }
    final open = [for (var i = 0; i < 81; i++) if (g.candidates[i].contains(d)) i];
    if (place) {
      for (final i in open) {
        if (count[i] != all.length || g.candidates[i].length == 1) continue;
        final obvious = CandidateGrid.units.any((u) =>
            u.contains(i) && u.where((c) => g.candidates[c].contains(d)).length == 1);
        if (!obvious) found.add(TechniqueMatch(cells: [i], digits: [d], placement: i));
      }
    } else {
      final dead = [for (final i in open) if (count[i] == 0) i];
      if (dead.isEmpty) continue;
      found.add(TechniqueMatch(
          cells: [for (final i in open) if (count[i] > 0) i],
          digits: [d],
          eliminations: {for (final i in dead) i: {d}}));
    }
  }
  return found;
}

// ── Almost locked sets ────────────────────────────────────────────

List<(List<int>, Set<int>)> _almostLocked(CandidateGrid g) {
  final seen = <String>{};
  final found = <(List<int>, Set<int>)>[];
  for (final unit in CandidateGrid.units) {
    final empty = [for (final i in unit) if (g.values[i] == 0) i];
    for (var size = 1; size <= 3; size++) {
      for (final cells in _combos(empty, size)) {
        final digits = {for (final i in cells) ...g.candidates[i]};
        if (digits.length == size + 1 && seen.add(cells.join('.'))) {
          found.add((cells, digits));
        }
      }
    }
  }
  return found;
}

/// [small]: one of the two sets is a single two-candidate cell.
List<TechniqueMatch> _alsXz(CandidateGrid g, {required bool small}) {
  final sets = _almostLocked(g);
  final found = <TechniqueMatch>[];
  List<int> holding(List<int> cells, int d) =>
      [for (final i in cells) if (g.candidates[i].contains(d)) i];

  for (var a = 0; a < sets.length && found.length < 40; a++) {
    final (cellsA, digitsA) = sets[a];
    for (var b = a + 1; b < sets.length; b++) {
      final (cellsB, digitsB) = sets[b];
      final smallest = cellsA.length < cellsB.length ? cellsA.length : cellsB.length;
      final largest = cellsA.length + cellsB.length - smallest;
      if (small ? (smallest != 1 || largest < 3) : smallest < 2) continue;
      if (cellsA.any(cellsB.contains)) continue;
      final common = digitsA.intersection(digitsB);
      if (common.length < 2) continue;
      for (final x in common) {
        final xa = holding(cellsA, x);
        final xb = holding(cellsB, x);
        if (!xa.every((i) => xb.every((j) => _peer(i, j)))) continue;
        for (final z in common) {
          if (z == x) continue;
          final zs = [...holding(cellsA, z), ...holding(cellsB, z)];
          final elims = <int, Set<int>>{
            for (var i = 0; i < 81; i++)
              if (g.candidates[i].contains(z) &&
                  !cellsA.contains(i) &&
                  !cellsB.contains(i) &&
                  zs.every((j) => _peer(i, j)))
                i: {z},
          };
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(
              cells: [...cellsA, ...cellsB], digits: [z], eliminations: elims));
        }
      }
    }
  }
  return found;
}

// ── Alternating inference chains ──────────────────────────────────

enum _Chain { sameDigit, twoDigits, shortLoop, longLoop }

/// A node is a candidate: cell * 10 + digit.
List<TechniqueMatch> _aic(CandidateGrid g, _Chain kind) {
  final nodes = [
    for (var i = 0; i < 81; i++)
      for (final d in g.candidates[i]) i * 10 + d,
  ];
  final strong = {for (final n in nodes) n: <int>{}};
  final weak = {for (final n in nodes) n: <int>{}};
  void link(Map<int, Set<int>> into, int a, int b) {
    into[a]!.add(b);
    into[b]!.add(a);
  }

  for (var i = 0; i < 81; i++) {
    final c = g.candidates[i].toList();
    for (final pair in _combos(c, 2)) {
      link(weak, i * 10 + pair[0], i * 10 + pair[1]);
      if (c.length == 2) link(strong, i * 10 + pair[0], i * 10 + pair[1]);
    }
  }
  for (final unit in CandidateGrid.units) {
    for (var d = 1; d <= 9; d++) {
      final spots = [for (final i in unit) if (g.candidates[i].contains(d)) i * 10 + d];
      for (final pair in _combos(spots, 2)) {
        link(weak, pair[0], pair[1]);
        if (spots.length == 2) link(strong, pair[0], pair[1]);
      }
    }
  }

  bool linked(int a, int b) => weak[a]!.contains(b);
  final found = <String, TechniqueMatch>{};

  /// Candidates that cannot survive if [a] or [b] must be true.
  Map<int, Set<int>> either(int a, int b, List<int> path) {
    final elims = <int, Set<int>>{};
    for (final n in nodes) {
      if (path.contains(n) || !linked(n, a) || !linked(n, b)) continue;
      (elims[n ~/ 10] ??= {}).add(n % 10);
    }
    return elims;
  }

  void check(List<int> path) {
    final first = path.first;
    final last = path.last;
    final digits = {for (final n in path) n % 10};
    if (digits.length < 2) return;
    final loop = kind == _Chain.shortLoop || kind == _Chain.longLoop;
    final elims = <int, Set<int>>{};
    if (loop) {
      if (!linked(last, first)) return;
      if (kind == _Chain.shortLoop ? path.length > 6 : path.length < 8) return;
      for (var i = 1; i < path.length; i += 2) {
        either(path[i], path[(i + 1) % path.length], path)
            .forEach((cell, set) => (elims[cell] ??= {}).addAll(set));
      }
    } else {
      if (path.length < 6) return;
      final same = first % 10 == last % 10;
      if (same != (kind == _Chain.sameDigit)) return;
      if (!same && !_peer(first ~/ 10, last ~/ 10)) return;
      elims.addAll(either(first, last, path));
    }
    if (elims.isEmpty) return;
    final removed = {for (final s in elims.values) ...s}.toList()..sort();
    final cells = [for (final n in path) n ~/ 10];
    final key = '${elims.keys.toList()..sort()}/$removed';
    found.putIfAbsent(
        key,
        () => TechniqueMatch(
            cells: [
              for (var i = 0; i < cells.length; i++)
                if (i == 0 || cells[i] != cells[i - 1]) cells[i],
            ],
            digits: [removed.first],
            eliminations: {
              for (final e in elims.entries)
                if (e.value.contains(removed.first)) e.key: {removed.first},
            }));
  }

  final longest = kind == _Chain.shortLoop ? 6 : 10;
  for (final start in nodes) {
    // Breadth first over (node, parity), keeping one shortest path each.
    final queue = [
      [start],
    ];
    final seen = <int>{};
    for (var head = 0; head < queue.length; head++) {
      final path = queue[head];
      final wantStrong = path.length.isOdd;
      if (path.length.isEven && path.length >= 4) check(path);
      if (path.length == longest) continue;
      for (final next in (wantStrong ? strong : weak)[path.last]!) {
        if (path.contains(next)) continue;
        if (seen.add(next * 2 + (wantStrong ? 1 : 0))) queue.add([...path, next]);
      }
    }
    if (found.length >= 30) break;
  }
  return found.values.toList();
}

// ── Uniqueness ────────────────────────────────────────────────────

List<TechniqueMatch> _uniqueRectangle(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (final rows in _combos(List.generate(9, (i) => i), 2)) {
    for (final cols in _combos(List.generate(9, (i) => i), 2)) {
      if ((rows[0] ~/ 3 == rows[1] ~/ 3) == (cols[0] ~/ 3 == cols[1] ~/ 3)) continue;
      final corners = [for (final r in rows) for (final c in cols) r * 9 + c];
      if (corners.any((i) => g.values[i] != 0)) continue;
      for (final extra in corners) {
        final others = [for (final i in corners) if (i != extra) i];
        final pair = g.candidates[others.first];
        if (pair.length != 2) continue;
        if (!others.every((i) =>
            g.candidates[i].length == 2 && g.candidates[i].containsAll(pair))) {
          continue;
        }
        if (g.candidates[extra].length <= 2 || !g.candidates[extra].containsAll(pair)) {
          continue;
        }
        found.add(TechniqueMatch(
            cells: corners,
            digits: pair.toList()..sort(),
            eliminations: {extra: {...pair}}));
      }
    }
  }
  return found;
}

List<TechniqueMatch> _bugPlusOne(CandidateGrid g) {
  final empty = [for (var i = 0; i < 81; i++) if (g.values[i] == 0) i];
  final odd = [for (final i in empty) if (g.candidates[i].length != 2) i];
  if (odd.length != 1 || g.candidates[odd.single].length != 3) return const [];
  final cell = odd.single;
  int count(int u, int d) =>
      CandidateGrid.units[u].where((i) => g.candidates[i].contains(d)).length;

  // A true BUG: every other candidate appears exactly twice in its units.
  for (final d in g.candidates[cell]) {
    var clean = true;
    for (var u = 0; u < 27; u++) {
      for (var v = 1; v <= 9; v++) {
        final expected = v == d && CandidateGrid.units[u].contains(cell) ? 3 : 2;
        final n = count(u, v);
        if (n != 0 && n != expected) clean = false;
      }
    }
    if (clean) {
      return [TechniqueMatch(cells: [cell], digits: [d], placement: cell)];
    }
  }
  return const [];
}

// ── Finned fish and big wings ─────────────────────────────────────

List<TechniqueMatch> _finnedXWing(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  int box(int i) => i ~/ 27 * 3 + i % 9 ~/ 3;
  for (var d = 1; d <= 9; d++) {
    for (final byRow in const [true, false]) {
      int line(int i) => byRow ? i ~/ 9 : i % 9;
      int cross(int i) => byRow ? i % 9 : i ~/ 9;
      List<int> spots(int l) => [
            for (final i in CandidateGrid.units[byRow ? l : 9 + l])
              if (g.candidates[i].contains(d)) i,
          ];
      for (var clean = 0; clean < 9; clean++) {
        final base = spots(clean);
        if (base.length != 2) continue;
        final covers = {for (final i in base) cross(i)};
        for (var other = 0; other < 9; other++) {
          if (other == clean) continue;
          final cells = spots(other);
          final fins = [for (final i in cells) if (!covers.contains(cross(i))) i];
          final body = [for (final i in cells) if (covers.contains(cross(i))) i];
          if (fins.isEmpty || body.isEmpty || fins.map(box).toSet().length != 1) continue;
          final elims = <int, Set<int>>{
            for (var i = 0; i < 81; i++)
              if (g.candidates[i].contains(d) &&
                  box(i) == box(fins.first) &&
                  covers.contains(cross(i)) &&
                  line(i) != clean &&
                  line(i) != other)
                i: {d},
          };
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(
              cells: [...base, ...cells], digits: [d], eliminations: elims));
        }
      }
    }
  }
  return found;
}

List<TechniqueMatch> _wxyzWing(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  final bivalue = [for (var i = 0; i < 81; i++) if (g.candidates[i].length == 2) i];
  for (var pivot = 0; pivot < 81; pivot++) {
    final p = g.candidates[pivot];
    if (p.length < 3 || p.length > 4) continue;
    final wings = bivalue.where((i) => _peer(i, pivot)).toList();
    for (final three in _combos(wings, 3)) {
      var common = {...g.candidates[three[0]]};
      for (final w in three) {
        common = common.intersection(g.candidates[w]);
      }
      if (common.length != 1) continue;
      final z = common.single;
      final others = {for (final w in three) ...g.candidates[w]}..remove(z);
      if (others.length != 3) continue;
      if (!others.containsAll(p.difference({z})) || p.difference({z}).length != 3) continue;
      final holders = [...three, if (p.contains(z)) pivot];
      final elims = <int, Set<int>>{
        for (var i = 0; i < 81; i++)
          if (i != pivot &&
              !three.contains(i) &&
              g.candidates[i].contains(z) &&
              holders.every((h) => _peer(i, h)))
            i: {z},
      };
      if (elims.isEmpty) continue;
      found.add(TechniqueMatch(cells: [pivot, ...three], digits: [z], eliminations: elims));
    }
  }
  return found;
}
