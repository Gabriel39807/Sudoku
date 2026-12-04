part of 'technique_finder.dart';

/// Multi colouring, grouped chains, death blossom, kraken fish, Sue de Coq,
/// MUG and symmetry.
List<TechniqueMatch> masterFinders(CandidateGrid g, TechniqueKind kind) => switch (kind) {
      TechniqueKind.multipleColors => _multipleColors(g),
      TechniqueKind.groupedChain => _grouped(g, mixed: false),
      TechniqueKind.groupedAic => _grouped(g, mixed: true),
      TechniqueKind.deathBlossom => _deathBlossom(g),
      TechniqueKind.krakenFish => _krakenFish(g),
      TechniqueKind.sueDeCoq => _sueDeCoq(g),
      TechniqueKind.mug => _mug(g),
      TechniqueKind.gurth => _gurth(g),
      _ => const [],
    };

List<int> _spots(CandidateGrid g, List<int> cells, int d) =>
    [for (final i in cells) if (g.candidates[i].contains(d)) i];

/// Two colour clusters of one digit.
List<TechniqueMatch> _multipleColors(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (var d = 1; d <= 9; d++) {
    final next = <int, Set<int>>{};
    for (final unit in CandidateGrid.units) {
      if (_spots(g, unit, d) case [final a, final b]) {
        (next[a] ??= {}).add(b);
        (next[b] ??= {}).add(a);
      }
    }
    final clusters = <List<List<int>>>[];
    final color = <int, int>{};
    for (final root in next.keys) {
      if (color.containsKey(root)) continue;
      color[root] = 0;
      final queue = [root];
      var consistent = true;
      for (var head = 0; head < queue.length; head++) {
        for (final other in next[queue[head]]!) {
          if (!color.containsKey(other)) {
            color[other] = 1 - color[queue[head]]!;
            queue.add(other);
          } else if (color[other] == color[queue[head]]) {
            consistent = false;
          }
        }
      }
      if (consistent) {
        clusters.add([
          for (var c = 0; c < 2; c++) [for (final i in queue) if (color[i] == c) i],
        ]);
      }
    }
    for (final pair in _combos(clusters, 2)) {
      for (var a = 0; a < 2; a++) {
        for (var b = 0; b < 2; b++) {
          final [one, two] = pair;
          if (!one[a].any((i) => two[b].any((j) => _peer(i, j)))) continue;
          final cells = [...one[0], ...one[1], ...two[0], ...two[1]];
          final elims = <int, Set<int>>{
            for (var i = 0; i < 81; i++)
              if (g.candidates[i].contains(d) &&
                  !cells.contains(i) &&
                  one[1 - a].any((c) => _peer(i, c)) &&
                  two[1 - b].any((c) => _peer(i, c)))
                i: {d},
          };
          if (elims.isEmpty) continue;
          found.add(TechniqueMatch(cells: cells, digits: [d], eliminations: elims));
        }
      }
    }
  }
  return found;
}

/// A candidate, or a group of the same digit inside a box and a line.
class _Node {
  final List<int> cells;
  final int digit;
  const _Node(this.cells, this.digit);

  bool conflicts(_Node o) => digit == o.digit
      ? cells.every((a) => o.cells.every((b) => _peer(a, b)))
      : cells.length == 1 && o.cells.length == 1 && cells.single == o.cells.single;
}

List<TechniqueMatch> _grouped(CandidateGrid g, {required bool mixed}) {
  final nodes = <String, _Node>{};
  _Node node(List<int> cells, int d) =>
      nodes.putIfAbsent('${cells.join('.')}/$d', () => _Node(cells, d));

  final byDigit = List.generate(10, (_) => <_Node>{});
  for (var d = 1; d <= 9; d++) {
    for (var i = 0; i < 81; i++) {
      if (g.candidates[i].contains(d)) byDigit[d].add(node([i], d));
    }
    for (var b = 18; b < 27; b++) {
      for (var line = 0; line < 18; line++) {
        final cells = _spots(g, CandidateGrid.units[b], d)
            .where(CandidateGrid.units[line].contains)
            .toList();
        if (cells.length > 1) byDigit[d].add(node(cells, d));
      }
    }
  }

  final strong = <_Node, Set<_Node>>{};
  void link(_Node a, _Node b) {
    (strong[a] ??= {}).add(b);
    (strong[b] ??= {}).add(a);
  }

  for (var d = 1; d <= 9; d++) {
    for (final unit in CandidateGrid.units) {
      final spots = _spots(g, unit, d).toSet();
      final inside = [for (final n in byDigit[d]) if (n.cells.every(spots.contains)) n];
      for (final pair in _combos(inside, 2)) {
        final [a, b] = pair;
        if (a.cells.any(b.cells.contains)) continue;
        if (a.cells.length + b.cells.length == spots.length) link(a, b);
      }
    }
  }
  if (mixed) {
    for (var i = 0; i < 81; i++) {
      final c = g.candidates[i].toList();
      if (c.length == 2) link(node([i], c[0]), node([i], c[1]));
    }
  }

  final weak = <_Node, List<_Node>>{};
  List<_Node> weakOf(_Node a) => weak[a] ??= [
        for (final b in nodes.values)
          if (b != a && (mixed || b.digit == a.digit) && a.conflicts(b)) b,
      ];

  final found = <String, TechniqueMatch>{};
  void check(List<_Node> path) {
    if (!path.any((n) => n.cells.length > 1)) return;
    if (mixed && {for (final n in path) n.digit}.length < 2) return;
    final first = path.first;
    final last = path.last;
    final used = {for (final n in path) for (final c in n.cells) c * 10 + n.digit};
    final elims = <int, Set<int>>{};
    final d = first.digit;
    if (last.digit != d) return;
    for (var i = 0; i < 81; i++) {
      if (!g.candidates[i].contains(d) || used.contains(i * 10 + d)) continue;
      final here = _Node([i], d);
      if (here.conflicts(first) && here.conflicts(last)) elims[i] = {d};
    }
    if (elims.isEmpty) return;
    found.putIfAbsent(
        '${elims.keys.join('.')}/$d',
        () => TechniqueMatch(
            cells: {for (final n in path) ...n.cells}.toList(),
            digits: [d],
            eliminations: elims));
  }

  final longest = mixed ? 8 : 6;
  final shortest = mixed ? 6 : 4;
  for (final start in strong.keys.toList()) {
    final queue = [
      [start],
    ];
    final seen = <(_Node, bool)>{};
    for (var head = 0; head < queue.length; head++) {
      final path = queue[head];
      final wantStrong = path.length.isOdd;
      if (path.length.isEven && path.length >= shortest) check(path);
      if (path.length == longest) continue;
      final options = wantStrong ? (strong[path.last] ?? const <_Node>{}) : weakOf(path.last);
      for (final next in options) {
        if (path.any((n) => n.digit == next.digit && n.cells.any(next.cells.contains))) continue;
        if (seen.add((next, wantStrong))) queue.add([...path, next]);
      }
    }
    if (found.length >= 20) break;
  }
  return found.values.toList();
}

/// A three-candidate stem; each candidate points to its own almost locked set.
List<TechniqueMatch> _deathBlossom(CandidateGrid g) {
  final sets = _almostLocked(g);
  final found = <TechniqueMatch>[];
  for (var stem = 0; stem < 81 && found.length < 10; stem++) {
    if (g.candidates[stem].length != 3) continue;
    final [x, y, w] = g.candidates[stem].toList();
    List<(List<int>, Set<int>)> petals(int c) => [
          for (final s in sets)
            if (!s.$1.contains(stem) &&
                s.$2.contains(c) &&
                _spots(g, s.$1, c).every((i) => _peer(i, stem)))
              s,
        ];
    final px = petals(x);
    final py = petals(y);
    final pw = petals(w);
    search:
    for (var z = 1; z <= 9; z++) {
      if (g.candidates[stem].contains(z)) continue;
      for (final a in px.where((s) => s.$2.contains(z))) {
        for (final b in py.where((s) => s.$2.contains(z) && !s.$1.any(a.$1.contains))) {
          for (final c in pw.where((s) => s.$2.contains(z))) {
            if (c.$1.any(a.$1.contains) || c.$1.any(b.$1.contains)) continue;
            final cells = [...a.$1, ...b.$1, ...c.$1];
            final holders = _spots(g, cells, z);
            final elims = <int, Set<int>>{
              for (var i = 0; i < 81; i++)
                if (i != stem &&
                    !cells.contains(i) &&
                    g.candidates[i].contains(z) &&
                    holders.every((h) => _peer(i, h)))
                  i: {z},
            };
            if (elims.isEmpty) continue;
            found.add(TechniqueMatch(
                cells: [stem, ...cells], digits: [z], eliminations: elims));
            break search;
          }
        }
      }
    }
  }
  return found;
}

/// A finned X-Wing whose fins reach further through forced moves.
List<TechniqueMatch> _krakenFish(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  int box(int i) => i ~/ 27 * 3 + i % 9 ~/ 3;
  for (var d = 1; d <= 9; d++) {
    for (var clean = 0; clean < 9; clean++) {
      final base = _spots(g, CandidateGrid.units[clean], d);
      if (base.length != 2) continue;
      final covers = {for (final i in base) i % 9};
      for (var other = 0; other < 9; other++) {
        if (other == clean) continue;
        final cells = _spots(g, CandidateGrid.units[other], d);
        final fins = [for (final i in cells) if (!covers.contains(i % 9)) i];
        if (fins.isEmpty || fins.length > 2 || fins.length == cells.length) continue;
        final sims = [for (final f in fins) _assume(g, f, d)];
        if (sims.any((s) => s.broken)) continue;
        for (var i = 0; i < 81; i++) {
          if (!g.candidates[i].contains(d) || !covers.contains(i % 9)) continue;
          if (i ~/ 9 == clean || i ~/ 9 == other) continue;
          // Inside the fin box it is a plain finned fish.
          if (fins.every((f) => box(f) == box(i))) continue;
          if (sims.every((s) => s.values[i] != d && !s.cands[i].contains(d))) {
            found.add(TechniqueMatch(cells: [...base, ...cells], digits: [d], eliminations: {
              i: {d},
            }));
          }
        }
      }
    }
  }
  return found;
}

/// Two cells of a box and a line, with one two-candidate partner in each.
List<TechniqueMatch> _sueDeCoq(CandidateGrid g) {
  final found = <TechniqueMatch>[];
  for (var b = 18; b < 27; b++) {
    for (var l = 0; l < 18; l++) {
      final box = CandidateGrid.units[b];
      final line = CandidateGrid.units[l];
      final shared = [for (final i in box) if (line.contains(i) && g.values[i] == 0) i];
      for (final two in _combos(shared, 2)) {
        final digits = {for (final i in two) ...g.candidates[i]};
        if (digits.length != 4) continue;
        bool partner(int i) =>
            g.candidates[i].length == 2 && digits.containsAll(g.candidates[i]);
        for (final p in line.where((i) => !box.contains(i) && partner(i))) {
          for (final q in box.where((i) => !line.contains(i) && partner(i))) {
            final inLine = g.candidates[p];
            final inBox = g.candidates[q];
            if (inLine.any(inBox.contains)) continue;
            final elims = <int, Set<int>>{};
            for (final (unit, mine, partnerCell) in [(line, inLine, p), (box, inBox, q)]) {
              for (final i in unit) {
                if (two.contains(i) || i == partnerCell) continue;
                final gone = g.candidates[i].intersection(mine);
                if (gone.isNotEmpty) (elims[i] ??= {}).addAll(gone);
              }
            }
            if (elims.isEmpty) continue;
            found.add(TechniqueMatch(
                cells: [...two, p, q],
                digits: {for (final s in elims.values) ...s}.toList()..sort(),
                eliminations: elims));
          }
        }
      }
    }
  }
  return found;
}

/// Like BUG+1 with several cells holding an extra candidate.
List<TechniqueMatch> _mug(CandidateGrid g) {
  final empty = [for (var i = 0; i < 81; i++) if (g.values[i] == 0) i];
  final odd = [for (final i in empty) if (g.candidates[i].length != 2) i];
  if (odd.length < 2 || odd.length > 3) return const [];
  if (odd.any((i) => g.candidates[i].length != 3)) return const [];

  final counts = [
    for (var u = 0; u < 27; u++)
      [for (var d = 0; d <= 9; d++) _spots(g, CandidateGrid.units[u], d).length],
  ];
  final unitsOf = [
    for (var i = 0; i < 81; i++)
      [for (var u = 0; u < 27; u++) if (CandidateGrid.units[u].contains(i)) u],
  ];
  // Choose one extra per cell so that what is left is a perfect grave.
  List<int>? choose(int k, List<int> picked) {
    if (k == odd.length) {
      for (var u = 0; u < 27; u++) {
        for (var d = 1; d <= 9; d++) {
          var n = counts[u][d];
          for (var j = 0; j < odd.length; j++) {
            if (picked[j] == d && unitsOf[odd[j]].contains(u)) n--;
          }
          if (n != 0 && n != 2) return null;
        }
      }
      return picked;
    }
    for (final d in g.candidates[odd[k]]) {
      final result = choose(k + 1, [...picked, d]);
      if (result != null) return result;
    }
    return null;
  }

  final extras = choose(0, []);
  if (extras == null) return const [];
  final truths = [for (var j = 0; j < odd.length; j++) _Node([odd[j]], extras[j])];
  final elims = <int, Set<int>>{};
  for (final i in empty) {
    for (final d in g.candidates[i]) {
      final here = _Node([i], d);
      final isExtra = odd.contains(i) && extras[odd.indexOf(i)] == d;
      if (!isExtra && truths.every(here.conflicts)) (elims[i] ??= {}).add(d);
    }
  }
  if (elims.isEmpty) return const [];
  return [
    TechniqueMatch(
        cells: odd,
        digits: {for (final s in elims.values) ...s}.toList()..sort(),
        eliminations: elims),
  ];
}

/// Givens with half-turn symmetry: the centre takes the self-paired digit.
List<TechniqueMatch> _gurth(CandidateGrid g) {
  if (g.values[40] != 0) return const [];
  final pairs = <int, int>{};
  for (var i = 0; i < 81; i++) {
    final a = g.values[i];
    final b = g.values[80 - i];
    if ((a == 0) != (b == 0)) return const [];
    if (a != 0 && pairs.putIfAbsent(a, () => b) != b) return const [];
  }
  final fixed = [for (var d = 1; d <= 9; d++) if (!pairs.containsKey(d) || pairs[d] == d) d];
  final swapped = pairs.entries.where((e) => e.key != e.value).length;
  if (swapped != 8 || fixed.length != 1 || g.candidates[40].length < 2) return const [];
  return [TechniqueMatch(cells: const [40], digits: fixed, placement: 40)];
}
