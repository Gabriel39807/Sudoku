import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated little worlds that run around a frame. Each one is drawn once, over
/// any closed path, so the square board and the round avatar share it.
enum SceneKind {
  fire,
  storm,
  candyland,
  soccer,
  race,
  panda,
  kittens,
  beehive,
  xmas,
  aquarium,
  train,
  lanterns,
  halloween,
  steampunk,
  slime,
  castle,
  solar,
  serpent,
  pharaoh,
  fireworks,
}

const _tau = math.pi * 2;
const _ink = Color(0xFF1B1030);

class SceneArt {
  final Canvas c;
  final Path path;

  /// Size of a decoration, about half the width of the band.
  final double u;

  /// 0..1 clock; every motion closes its loop.
  final double t;

  /// Flame colours, from the deepest to the hottest.
  final (Color, Color, Color) heat;

  SceneArt(this.c, this.path, this.u, this.t,
      {this.heat = const (Color(0xFFD7261E), Color(0xFFFF8A1F), Color(0xFFFFE45C))});

  late final _metric = path.computeMetrics().first;

  double get _length => _metric.length;

  /// How many pieces fit when each takes [spacing] decorations.
  int _fit(double spacing, {int min = 3, int even = 1}) =>
      math.max(min, (_length / (u * spacing)).round()) ~/ even * even;

  double _wave([double phase = 0]) => math.sin((t + phase) * _tau);

  double _frac(double v) => v - v.floorToDouble();

  /// Runs [body] standing on the path at fraction [f], "up" pointing outwards.
  void _at(double f, void Function() body, {double lift = 0}) {
    final tangent = _metric.getTangentForOffset(_frac(f) * _length)!;
    c.save();
    c.translate(tangent.position.dx, tangent.position.dy);
    c.rotate(math.atan2(tangent.vector.dy, tangent.vector.dx));
    if (lift != 0) c.translate(0, -lift);
    body();
    c.restore();
  }

  /// [count] pieces evenly spread, moved [shift] of a lap.
  void _along(int count, void Function(int i) body, {double shift = 0}) {
    for (var i = 0; i < count; i++) {
      _at((i + 0.5) / count + shift, () => body(i));
    }
  }

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  void _band(Color color, double width) => c.drawPath(path, _line(color, u * width));

  void _solid(Path shape, Color color) {
    c.drawPath(shape, _fill(color));
    c.drawPath(shape, _line(_ink, u * 0.08));
  }

  void _circle(Offset p, double r, Color color) {
    c.drawCircle(p, r, _fill(color));
    c.drawCircle(p, r, _line(_ink, u * 0.08));
  }

  void _oval(Offset p, double w, double h, Color color) =>
      _solid(Path()..addOval(Rect.fromCenter(center: p, width: w, height: h)), color);

  void _poly(List<(double, double)> points, Color color) =>
      _solid(Path()..addPolygon([for (final (x, y) in points) Offset(x * u, y * u)], true), color);

  void _glow(Offset p, double r, Color color) {
    for (var i = 3; i >= 1; i--) {
      c.drawCircle(p, r * i / 3, _fill(color.withValues(alpha: 0.16)));
    }
  }

  void _star(Offset p, double r, Color color) {
    final points = [
      for (var i = 0; i < 8; i++) p + Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * (i.isEven ? r : r * 0.28)
    ];
    c.drawPath(Path()..addPolygon(points, true), _fill(color));
  }

  void _eyes(double x, double y, double r, {bool blink = false}) {
    for (final side in [-1.0, 1.0]) {
      final p = Offset(side * x, y);
      if (blink) {
        c.drawLine(p - Offset(r, 0), p + Offset(r, 0), _line(_ink, r * 0.6));
      } else {
        c.drawCircle(p, r, _fill(_ink));
        c.drawCircle(p + Offset(-r * 0.3, -r * 0.35), r * 0.38, _fill(Colors.white));
      }
    }
  }

  void draw(SceneKind kind) => switch (kind) {
        SceneKind.fire => _fire(),
        SceneKind.storm => _storm(),
        SceneKind.candyland => _candyland(),
        SceneKind.soccer => _soccer(),
        SceneKind.race => _race(),
        SceneKind.panda => _panda(),
        SceneKind.kittens => _kittens(),
        SceneKind.beehive => _beehive(),
        SceneKind.xmas => _xmas(),
        SceneKind.aquarium => _aquarium(),
        SceneKind.train => _train(),
        SceneKind.lanterns => _lanterns(),
        SceneKind.halloween => _halloween(),
        SceneKind.steampunk => _steampunk(),
        SceneKind.slime => _slime(),
        SceneKind.castle => _castle(),
        SceneKind.solar => _solar(),
        SceneKind.serpent => _serpent(),
        SceneKind.pharaoh => _pharaoh(),
        SceneKind.fireworks => _fireworks(),
      };

  // ── Fire and storm ──────────────────────────────────────────────────
  /// One tongue of fire: it sways, stretches and ends in a curl.
  void _tongue(double width, double height, double sway, Color color) {
    c.drawPath(
      Path()
        ..moveTo(-width, u * 0.35)
        ..cubicTo(-width * 1.2, -height * 0.3, width * 0.1 + sway * 0.3, -height * 0.45, sway, -height)
        ..cubicTo(sway * 0.4 + width * 0.15, -height * 0.55, width * 1.3, -height * 0.35, width, u * 0.35)
        ..close(),
      _fill(color),
    );
  }

  void _fire() {
    final (deep, mid, hot) = heat;
    for (var i = 3; i >= 1; i--) {
      c.drawPath(path, _line(mid.withValues(alpha: 0.12 + 0.03 * _wave(i / 3)), u * (1.2 + i * 0.7)));
    }
    _band(deep, 1.0);
    // Flicker is a sum of whole harmonics, so it never repeats visibly yet loops.
    double flicker(int i, int layer) =>
        0.5 * math.sin((t * 3 + i * 0.37 + layer) * _tau) +
        0.3 * math.sin((t * 5 + i * 0.71) * _tau) +
        0.2 * math.sin((t * 8 + i * 0.13 + layer) * _tau);
    final layers = [
      (deep, 2.5, 0.62, 1.05),
      (mid, 1.9, 0.52, 0.9),
      (hot, 1.2, 0.38, 0.75),
      (const Color(0xFFFFFBE0), 0.62, 0.24, 0.75),
    ];
    for (var layer = 0; layer < layers.length; layer++) {
      final (color, height, width, spacing) = layers[layer];
      _along(_fit(spacing), (i) {
        final f = flicker(i, layer);
        _tongue(u * width, u * height * (0.85 + 0.45 * f + (i % 3) * 0.12),
            u * (0.45 * math.sin((t * 2 + i * 0.23) * _tau)), color);
      }, shift: (layer.isOdd ? 0.004 : 0));
    }
    // Torn-off licks that rise and vanish.
    _along(_fit(3), (i) {
      final p = _frac(t * 2 + i * 0.381);
      final r = u * 0.28 * (1 - p);
      c.save();
      c.translate(u * 0.5 * math.sin((p + i * 0.2) * _tau), -u * (1.4 + p * 1.8));
      _tongue(r, r * 3, r * math.sin((p * 2 + i) * _tau), mid.withValues(alpha: 1 - p));
      c.restore();
    });
    // Sparks spiralling away.
    _along(_fit(1.5), (i) {
      final p = _frac(t * (i % 3 + 1) + i * 0.618);
      final at = Offset(u * 0.8 * math.sin((p * 1.5 + i * 0.1) * _tau), -u * p * 3.4);
      c.drawCircle(at, u * 0.2 * (1 - p), _fill(hot.withValues(alpha: 0.35)));
      c.drawCircle(at, u * 0.09 * (1 - p), _fill(Colors.white));
    });
  }

  void _storm() {
    _band(const Color(0xFF1A2350), 1.2);
    _along(_fit(1.1), (i) {
      final puff = u * (0.5 + (i % 3) * 0.14 + 0.06 * _wave(i * 0.17));
      c.drawCircle(Offset(0, -u * (i % 2) * 0.25), puff, _fill(Color(i.isEven ? 0xFF56659C : 0xFF3A4678)));
    });
    final beat = (t * 20).floor();
    final strikes = _fit(7, min: 4);
    _along(strikes, (i) {
      final rng = math.Random(beat * 53 + i * 7);
      if (rng.nextDouble() < 0.3) return;
      final bolt = Path()..moveTo(-u * 2.6, 0);
      var y = 0.0;
      for (var k = 1; k <= 8; k++) {
        y = k == 8 ? 0 : (rng.nextDouble() - 0.5) * u * 1.4;
        final x = -u * 2.6 + k * u * 0.65;
        bolt.lineTo(x, y);
        if (k == 3 || k == 5) {
          final fork = Offset(x + u * (0.3 + rng.nextDouble() * 0.5), y - u * (0.7 + rng.nextDouble()));
          bolt.lineTo((x + fork.dx) / 2 - u * 0.2, (y + fork.dy) / 2);
          bolt.lineTo(fork.dx, fork.dy);
          bolt.moveTo(x, y);
        }
      }
      _glow(Offset.zero, u * 2.2, const Color(0xFF7FA8FF));
      c.drawPath(bolt, _line(const Color(0x887FA8FF), u * 0.55));
      c.drawPath(bolt, _line(const Color(0xFFBFE0FF), u * 0.22));
      c.drawPath(bolt, _line(Colors.white, u * 0.09));
    });
    _along(_fit(1.6), (i) {
      final p = _frac(t * 5 + i * 0.37);
      final from = Offset(-u * 0.5 * p, u * 0.6 - u * 1.2 * p);
      c.drawLine(from, from + Offset(-u * 0.12, u * 0.34), _line(const Color(0xB39FD4FF), u * 0.09));
    });
  }

  // ── Playful ─────────────────────────────────────────────────────────
  void _candyland() {
    _band(const Color(0xFFFF7FB6), 1.15);
    for (var i = 0; i < _fit(0.9); i += 2) {
      _at(i / _fit(0.9) + t / _fit(0.9) * 4, () {
        c.drawLine(Offset(-u * 0.25, u * 0.55), Offset(u * 0.25, -u * 0.55), _line(Colors.white, u * 0.3));
      });
    }
    const flavours = [Color(0xFFFF3B6B), Color(0xFF35C8FF), Color(0xFF8BE000), Color(0xFFFFB02E)];
    _along(_fit(2.8, even: 2), (i) {
      final color = flavours[i % 4];
      c.translate(0, -u * 0.15 * _wave(i * 0.2));
      if (i.isEven) {
        // A lollipop that spins.
        c.drawLine(Offset.zero, Offset(0, u * 0.95), _line(Colors.white, u * 0.18));
        c.translate(0, -u * 0.35);
        c.rotate(t * _tau * 2);
        _circle(Offset.zero, u * 0.82, Colors.white);
        for (var k = 0; k < 3; k++) {
          c.drawArc(Rect.fromCircle(center: Offset.zero, radius: u * (0.66 - k * 0.2)), k * 2.1, 3.9, false,
              _line(color, u * 0.17));
        }
      } else {
        // A wrapped sweet.
        c.rotate(0.35 * _wave(i * 0.13));
        for (final side in [-1.0, 1.0]) {
          _poly([(side * 0.5, 0), (side * 1.1, -0.5), (side * 1.1, 0.5)], color);
        }
        _oval(Offset.zero, u * 1.3, u * 0.95, color);
        c.drawLine(Offset(-u * 0.2, -u * 0.4), Offset(u * 0.2, u * 0.4), _line(Colors.white, u * 0.2));
      }
    });
  }

  void _soccer() {
    _band(const Color(0xFF2E9E45), 1.3);
    _along(_fit(1.4), (i) {
      if (i.isEven) c.drawRect(Rect.fromCenter(center: Offset.zero, width: u * 1.4, height: u * 1.25), _fill(const Color(0xFF43B85A)));
    });
    _band(Colors.white70, 0.08);
    _along(_fit(7, min: 4), (i) {
      final hop = math.sin(_frac(t * 3 + i * 0.25) * math.pi);
      c.drawOval(Rect.fromCenter(center: Offset(0, u * 0.5), width: u * (1.2 - hop * 0.5), height: u * 0.25),
          _fill(Colors.black26));
      c.translate(0, -u * hop * 0.9);
      c.rotate(t * _tau * 3 + i);
      _circle(Offset.zero, u * 0.7, Colors.white);
      Path pentagon(Offset o, double r) => Path()
        ..addPolygon([for (var k = 0; k < 5; k++) o + Offset(math.cos(k * _tau / 5), math.sin(k * _tau / 5)) * r], true);
      c.drawPath(pentagon(Offset.zero, u * 0.26), _fill(_ink));
      for (var k = 0; k < 5; k++) {
        c.drawPath(pentagon(Offset(math.cos(k * _tau / 5), math.sin(k * _tau / 5)) * u * 0.58, u * 0.12), _fill(_ink));
      }
    });
  }

  void _race() {
    _band(const Color(0xFF3B3E4A), 1.4);
    _along(_fit(1.2), (i) {
      c.drawLine(Offset(-u * 0.25, 0), Offset(u * 0.25, 0), _line(Colors.white70, u * 0.1));
      for (final side in [-1.0, 1.0]) {
        c.drawRect(Rect.fromLTWH(-u * 0.6, side * u * 0.72 - u * 0.1, u * 1.2, u * 0.2),
            _fill(i.isEven ? const Color(0xFFFF3B4E) : Colors.white));
      }
    });
    const paints = [Color(0xFFFF3B4E), Color(0xFF1EA7FD), Color(0xFFFFD23F)];
    for (var i = 0; i < 3; i++) {
      // Each car overtakes the others once in a while.
      _at(i / 3 + t + 0.04 * _wave(i / 3), () {
        c.translate(0, (i - 1) * u * 0.3);
        for (var k = 1; k <= 4; k++) {
          c.drawCircle(Offset(-u * (1.1 + k * 0.45), 0), u * 0.3 * (1 - k / 5), _fill(Colors.white.withValues(alpha: 0.35)));
        }
        for (final (x, y) in [(-0.55, -0.45), (0.5, -0.45), (-0.55, 0.45), (0.5, 0.45)]) {
          _oval(Offset(x * u, y * u), u * 0.45, u * 0.25, _ink);
        }
        _solid(
            Path()
              ..addRRect(RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: u * 1.8, height: u * 0.8), Radius.circular(u * 0.35))),
            paints[i]);
        _oval(Offset(u * 0.15, 0), u * 0.55, u * 0.5, const Color(0xFFBFF0FF));
        c.drawLine(Offset(-u * 0.8, 0), Offset(-u * 0.2, 0), _line(Colors.white, u * 0.14));
      });
    }
  }

  void _panda() {
    _band(const Color(0xFF6FAF3A), 0.5);
    _along(_fit(1.5), (i) {
      c.drawLine(Offset(-u * 0.7, 0), Offset(u * 0.62, 0), _line(const Color(0xFF8CCB4A), u * 0.42));
      c.drawLine(Offset(u * 0.7, -u * 0.28), Offset(u * 0.7, u * 0.28), _line(const Color(0xFF3F7A22), u * 0.14));
      c.save();
      c.rotate(-0.7 + 0.25 * _wave(i * 0.19));
      _oval(Offset(u * 0.65, 0), u * 1.1, u * 0.35, const Color(0xFF4E9E3F));
      c.restore();
    });
    _along(_fit(8, min: 4), (i) {
      c.rotate(0.18 * _wave(i * 0.25));
      c.translate(0, -u * 0.2);
      for (final side in [-1.0, 1.0]) {
        _circle(Offset(side * u * 0.7, -u * 0.65), u * 0.36, _ink);
      }
      _oval(Offset.zero, u * 1.9, u * 1.6, Colors.white);
      for (final side in [-1.0, 1.0]) {
        _oval(Offset(side * u * 0.4, -u * 0.08), u * 0.55, u * 0.68, _ink);
        c.drawCircle(Offset(side * u * 0.38, -u * 0.12), u * 0.13, _fill(Colors.white));
        c.drawCircle(Offset(side * u * 0.62, u * 0.35), u * 0.17, _fill(const Color(0x99FF8FB0)));
      }
      _oval(Offset(0, u * 0.28), u * 0.34, u * 0.22, _ink);
    });
  }

  void _kittens() {
    _band(const Color(0xFFB98AF0), 0.9);
    // Yarn running along the band.
    final yarn = _fit(0.5);
    _along(yarn, (i) {
      c.drawCircle(Offset(0, u * 0.28 * math.sin(i * 0.9 + t * _tau * 2)), u * 0.1, _fill(const Color(0xFFFF5DA2)));
    });
    const furs = [Color(0xFFFFB35C), Color(0xFFE9E9F2), Color(0xFF7A7F95)];
    _along(_fit(6, min: 4), (i) {
      final peek = 0.5 + 0.5 * _wave(i * 0.27);
      final fur = furs[i % 3];
      c.translate(0, u * 0.35 - u * 0.55 * peek);
      for (final side in [-1.0, 1.0]) {
        _poly([(side * 0.8, -0.2), (side * 0.78, -1.15), (side * 0.15, -0.7)], fur);
        _poly([(side * 0.66, -0.42), (side * 0.66, -0.9), (side * 0.3, -0.66)], const Color(0xFFFF9FC0));
      }
      _oval(Offset.zero, u * 1.8, u * 1.5, fur);
      _eyes(u * 0.37, -u * 0.12, u * 0.18, blink: _frac(t * 2 + i * 0.3) > 0.9);
      _poly([(-0.14, 0.14), (0.14, 0.14), (0, 0.3)], const Color(0xFFFF6FA5));
      for (final side in [-1.0, 1.0]) {
        for (final dy in [0.18, 0.4]) {
          c.drawLine(Offset(side * u * 0.45, u * 0.28), Offset(side * u * 1.2, u * dy), _line(Colors.white, u * 0.06));
        }
        _oval(Offset(side * u * 0.55, u * 0.68), u * 0.5, u * 0.34, fur);
      }
    });
  }

  void _beehive() {
    _band(const Color(0xFFC9780A), 1.3);
    _along(_fit(1.05, even: 2), (i) {
      final cell = Path()
        ..addPolygon([
          for (var k = 0; k < 6; k++) Offset(math.cos(k * math.pi / 3), math.sin(k * math.pi / 3)) * u * 0.6
        ], true);
      c.translate(0, (i.isEven ? -1 : 1) * u * 0.2);
      c.drawPath(cell, _fill(Color(i % 3 == 0 ? 0xFFFFE27A : 0xFFFFB81F)));
      c.drawPath(cell, _line(const Color(0xFF8A4B00), u * 0.1));
    });
    _along(_fit(8, min: 3), (i) {
      c.translate(u * 0.8 * _wave(i * 0.31), -u * (0.35 + 0.3 * math.sin((t * 2 + i * 0.4) * _tau)));
      final flap = math.sin(t * _tau * 24 + i).abs();
      for (final x in [-0.2, 0.25]) {
        _oval(Offset(x * u, -u * (0.45 + 0.12 * flap)), u * 0.5, u * (0.35 + 0.4 * flap), const Color(0xDDE8F8FF));
      }
      _oval(Offset.zero, u * 1.15, u * 0.82, const Color(0xFFFFD23F));
      for (final x in [-0.2, 0.15]) {
        c.drawLine(Offset(x * u, -u * 0.36), Offset(x * u, u * 0.36), _line(_ink, u * 0.17));
      }
      c.drawCircle(Offset(u * 0.38, -u * 0.08), u * 0.11, _fill(_ink));
    }, shift: t / _fit(8, min: 3));
  }

  void _xmas() {
    _band(const Color(0xFF1F6B3A), 1.1);
    _along(_fit(0.45), (i) {
      c.drawLine(Offset.zero, Offset(u * 0.3, (i.isEven ? -1 : 1) * u * 0.7), _line(const Color(0xFF2F9455), u * 0.13));
    });
    const bulbs = [Color(0xFFFF4D5E), Color(0xFFFFD23F), Color(0xFF35C8FF), Color(0xFF7CFF6B)];
    final count = _fit(1.7, even: 4);
    final step = (t * 8).floor();
    _along(count, (i) {
      c.drawArc(Rect.fromCenter(center: Offset(u * 0.8, -u * 0.1), width: u * 1.7, height: u * 0.8), 0, math.pi, false,
          _line(_ink, u * 0.09));
      final color = bulbs[i % 4];
      final lit = (i + step) % 4 < 2;
      if (lit) _glow(Offset(0, u * 0.1), u * 1.2, color);
      c.drawRect(Rect.fromCenter(center: Offset(0, -u * 0.3), width: u * 0.34, height: u * 0.3), _fill(const Color(0xFFB8C2D6)));
      _oval(Offset(0, u * 0.18), u * 0.55, u * 0.8, lit ? color : Color.lerp(color, _ink, 0.5)!);
      c.drawCircle(Offset(-u * 0.1, u * 0.05), u * 0.09, _fill(Colors.white70));
    });
    _along(_fit(2), (i) {
      final p = _frac(t + i * 0.41);
      _star(Offset(u * 0.6 * math.sin((p + i * 0.3) * _tau), -u * 1.4 + u * 2 * p), u * 0.24 * math.sin(p * math.pi),
          Colors.white);
    });
  }

  void _aquarium() {
    _band(const Color(0xFF0E6FB5), 1.5);
    _along(_fit(2.2), (i) {
      final sway = u * 0.5 * _wave(i * 0.21);
      c.drawPath(
          Path()
            ..moveTo(0, u * 0.65)
            ..quadraticBezierTo(-sway, -u * 0.2, sway, -u * (0.9 + (i % 3) * 0.3)),
          _line(Color(i.isEven ? 0xFF3DDC84 : 0xFF1FAE6B), u * 0.24));
    });
    const scales = [Color(0xFFFF8A1F), Color(0xFFFFE23D), Color(0xFFFF5DA2), Color(0xFF7CF5FF)];
    final fish = _fit(6, min: 4, even: 4);
    _along(fish, (i) {
      final back = i % 4 == 3;
      c.translate(0, u * 0.35 * math.sin((t * 2 + i * 0.3) * _tau));
      if (back) c.scale(-1, 1);
      final tail = 0.3 * math.sin((t * 8 + i * 0.2) * _tau);
      _poly([(-0.55, 0), (-1.2, -0.5 + tail), (-1.2, 0.5 + tail)], scales[i % 4]);
      _oval(Offset.zero, u * 1.35, u * 0.9, scales[i % 4]);
      c.drawArc(Rect.fromCenter(center: Offset(-u * 0.05, 0), width: u * 0.4, height: u * 0.75), -1.2, 2.4, false,
          _line(Colors.white70, u * 0.1));
      c.drawCircle(Offset(u * 0.34, -u * 0.1), u * 0.17, _fill(Colors.white));
      c.drawCircle(Offset(u * 0.38, -u * 0.1), u * 0.09, _fill(_ink));
    }, shift: t * 4 / fish);
    _along(_fit(1.4), (i) {
      final p = _frac(t * 2 + i * 0.27);
      c.drawCircle(Offset(u * 0.25 * math.sin((p * 2 + i) * _tau), u * 0.6 - u * 2 * p), u * (0.08 + 0.14 * p),
          _line(Colors.white.withValues(alpha: 1 - p), u * 0.07));
    });
  }

  void _train() {
    _band(const Color(0xFF5E3A22), 0.9);
    _along(_fit(0.75), (i) => c.drawLine(Offset(0, -u * 0.55), Offset(0, u * 0.55), _line(const Color(0xFFB5763F), u * 0.22)));
    _along(_fit(0.5), (i) {
      for (final side in [-0.3, 0.3]) {
        c.drawLine(Offset(-u * 0.3, side * u), Offset(u * 0.3, side * u), _line(const Color(0xFFD9DCE8), u * 0.11));
      }
    });
    final gap = u * 2.0 / _length;
    void wheels() {
      for (final x in [-0.5, 0.45]) {
        _circle(Offset(x * u, u * 0.32), u * 0.28, _ink);
        final a = t * _tau * 12;
        c.drawLine(Offset(x * u, u * 0.32), Offset(x * u + math.cos(a) * u * 0.22, u * 0.32 + math.sin(a) * u * 0.22),
            _line(Colors.white, u * 0.07));
      }
    }

    const cargo = [Color(0xFF1EA7FD), Color(0xFFFFD23F), Color(0xFF4CD137), Color(0xFFC04CFD)];
    for (var k = 4; k >= 1; k--) {
      _at(t - k * gap, () {
        _poly([(-0.85, -0.7), (0.85, -0.7), (0.85, 0.2), (-0.85, 0.2)], cargo[k - 1]);
        for (final x in [-0.4, 0.4]) {
          c.drawRect(Rect.fromCenter(center: Offset(x * u, -u * 0.3), width: u * 0.45, height: u * 0.42), _fill(const Color(0xFFFFF7C4)));
        }
        wheels();
      });
    }
    _at(t, () {
      _poly([(-0.85, -1.15), (-0.15, -1.15), (-0.15, -0.55), (0.7, -0.55), (0.7, 0.2), (-0.85, 0.2)], const Color(0xFFE8333F));
      _poly([(0.3, -1.05), (0.68, -1.05), (0.58, -0.55), (0.4, -0.55)], _ink);
      _poly([(0.7, -0.2), (1.15, 0.3), (0.7, 0.3)], const Color(0xFFD9DCE8));
      c.drawRect(Rect.fromCenter(center: Offset(-u * 0.5, -u * 0.75), width: u * 0.4, height: u * 0.4), _fill(const Color(0xFFBFF0FF)));
      wheels();
    });
    for (var k = 0; k < 6; k++) {
      final p = _frac(t * 6 + k / 6);
      _at(t - p * gap * 3, () {
        c.drawCircle(Offset(u * 0.45, -u * (1.2 + p * 1.4)), u * (0.18 + 0.4 * p), _fill(Colors.white.withValues(alpha: 0.85 * (1 - p))));
      });
    }
  }

  void _lanterns() {
    _band(const Color(0xFF7A0E1C), 0.9);
    _band(const Color(0xFFFFC23D), 0.14);
    _along(_fit(1.6), (i) => _star(Offset.zero, u * 0.3, const Color(0x99FFD86B)));
    _along(_fit(5, min: 4), (i) {
      c.rotate(0.22 * _wave(i * 0.23));
      final glow = 0.5 + 0.5 * _wave(i * 0.37);
      _glow(Offset(0, u * 0.1), u * (1.4 + glow * 0.5), const Color(0xFFFFB02E));
      _oval(Offset.zero, u * 1.5, u * 1.35, const Color(0xFFE8333F));
      for (final w in [0.9, 0.35]) {
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: u * w, height: u * 1.3), _line(const Color(0xFFFFC23D), u * 0.08));
      }
      c.drawCircle(Offset.zero, u * 0.28, _fill(const Color(0xFFFFE9A0).withValues(alpha: 0.4 + 0.5 * glow)));
      for (final y in [-0.7, 0.7]) {
        _poly([(-0.4, y - 0.14), (0.4, y - 0.14), (0.4, y + 0.14), (-0.4, y + 0.14)], const Color(0xFFFFC23D));
      }
      for (final x in [-0.18, 0.0, 0.18]) {
        c.drawLine(Offset(0, u * 0.84), Offset(x * u + u * 0.2 * _wave(i * 0.23 - 0.1), u * 1.4), _line(const Color(0xFFFFC23D), u * 0.07));
      }
    });
  }

  void _halloween() {
    _band(const Color(0xFF2B1248), 1.1);
    _along(_fit(0.9), (i) {
      c.drawLine(Offset(0, u * 0.55), Offset(u * 0.2, -u * 0.45), _line(const Color(0xFF6B3FA0), u * 0.09));
    });
    final count = _fit(4.4, min: 4, even: 2);
    _along(count, (i) {
      if (i.isEven) {
        c.translate(0, -u * 0.12 * _wave(i * 0.2).abs());
        final candle = 0.6 + 0.4 * math.sin((t * 6 + i * 0.3) * _tau);
        _glow(Offset.zero, u * 1.5, const Color(0xFFFF9A1F));
        c.drawLine(Offset(0, -u * 0.7), Offset(u * 0.2, -u * 1.05), _line(const Color(0xFF3F7A22), u * 0.2));
        for (final x in [-0.4, 0.4, 0.0]) {
          _oval(Offset(x * u, 0), u * 1.0, u * 1.4, const Color(0xFFFF7A14));
        }
        final light = Color.lerp(const Color(0xFFFF9A1F), const Color(0xFFFFF27A), candle)!;
        for (final side in [-1.0, 1.0]) {
          _poly([(side * 0.62, -0.05), (side * 0.35, -0.42), (side * 0.12, -0.05)], light);
        }
        _poly([(-0.6, 0.18), (-0.3, 0.3), (-0.1, 0.16), (0.15, 0.32), (0.6, 0.18), (0.25, 0.55), (-0.25, 0.55)], light);
      } else {
        c.translate(0, -u * (0.35 + 0.35 * _wave(i * 0.3)));
        final ghost = Path()
          ..moveTo(-u * 0.7, u * 0.7)
          ..lineTo(-u * 0.7, -u * 0.15)
          ..arcToPoint(Offset(u * 0.7, -u * 0.15), radius: Radius.circular(u * 0.7))
          ..lineTo(u * 0.7, u * 0.7);
        for (var k = 0; k < 4; k++) {
          ghost.quadraticBezierTo(u * (0.52 - k * 0.35), u * (0.35 + 0.15 * _wave(k * 0.25)), u * (0.35 - k * 0.35), u * 0.7);
        }
        _solid(ghost..close(), const Color(0xFFF4F0FF));
        _eyes(u * 0.25, -u * 0.12, u * 0.15);
        _oval(Offset(0, u * 0.25), u * 0.25, u * 0.32, _ink);
      }
    });
  }

  void _gear(Offset at, double r, int teeth, double turn, Color color) {
    final points = <Offset>[];
    for (var k = 0; k < teeth * 4; k++) {
      final a = turn + k * _tau / (teeth * 4);
      points.add(at + Offset(math.cos(a), math.sin(a)) * (k % 4 < 2 ? r : r * 0.74));
    }
    _solid(Path()..addPolygon(points, true), color);
    _circle(at, r * 0.42, Color.lerp(color, _ink, 0.45)!);
    for (var k = 0; k < 3; k++) {
      final a = turn + k * _tau / 3;
      c.drawLine(at, at + Offset(math.cos(a), math.sin(a)) * r * 0.4, _line(color, r * 0.12));
    }
  }

  void _steampunk() {
    _band(const Color(0xFF4A2E18), 1.2);
    _band(const Color(0xFFB87333), 0.45);
    _band(const Color(0xFFE8B173), 0.12);
    _along(_fit(1), (i) => _circle(Offset(0, u * 0.48), u * 0.12, const Color(0xFFD9A55A)));
    _along(_fit(5.5, min: 4), (i) {
      final spin = t * _tau;
      _gear(Offset(-u * 0.55, -u * 0.15), u * 1.05, 9, spin * 2, const Color(0xFFD9A55A));
      _gear(Offset(u * 0.8, u * 0.2), u * 0.66, 6, -spin * 3 + 0.3, const Color(0xFF9FB0C4));
      // Steam puffing out of a valve.
      final p = _frac(t * 2 + i * 0.4);
      c.drawCircle(Offset(u * 1.5, -u * (0.4 + p * 1.8)), u * (0.15 + 0.45 * p), _fill(Colors.white.withValues(alpha: 0.7 * (1 - p))));
    });
  }

  void _slime() {
    const goo = Color(0xFF7CE02B);
    _band(const Color(0xFF3E8E0E), 1.25);
    _band(goo, 0.85);
    _along(_fit(1.15), (i) {
      final p = _frac(t + i * 0.43);
      final drop = u * (0.3 + 1.25 * math.sin(p * math.pi));
      // Goo drips outwards, away from the cells.
      c.drawLine(Offset(0, -u * 0.2), Offset(0, -drop), _line(goo, u * (0.5 - 0.2 * math.sin(p * math.pi))));
      c.drawCircle(Offset(0, -drop), u * 0.32, _fill(goo));
      c.drawCircle(Offset(-u * 0.1, -drop - u * 0.1), u * 0.09, _fill(Colors.white70));
      c.drawCircle(Offset(u * 0.5, u * 0.1), u * (0.12 + 0.12 * math.sin(p * math.pi)), _fill(const Color(0xFFC6FF7A)));
    });
    _along(_fit(6, min: 4), (i) {
      c.translate(0, -u * 0.25);
      final squash = 0.12 * math.sin((t * 3 + i * 0.3) * _tau);
      c.scale(1 + squash, 1 - squash);
      _oval(Offset.zero, u * 1.8, u * 1.35, goo);
      final blink = _frac(t * 2 + i * 0.37) > 0.9;
      for (final side in [-1.0, 1.0]) {
        _circle(Offset(side * u * 0.38, -u * 0.25), u * 0.32, Colors.white);
      }
      _eyes(u * 0.38, -u * 0.22, u * 0.15, blink: blink);
      c.drawArc(Rect.fromCircle(center: Offset(0, u * 0.08), radius: u * 0.3), 0.2, math.pi - 0.4, false, _line(_ink, u * 0.12));
    });
  }

  void _castle() {
    _band(const Color(0xFF3C4254), 1.35);
    _along(_fit(1.25, even: 2), (i) {
      for (final (dx, dy) in [(0.0, -0.32), (0.62, 0.32)]) {
        final brick = Rect.fromCenter(center: Offset(dx * u, dy * u), width: u * 1.1, height: u * 0.56);
        c.drawRect(brick, _fill(Color(i.isEven ? 0xFF8C93A8 : 0xFF777E94)));
        c.drawRect(brick, _line(const Color(0xFF2A2F3F), u * 0.09));
      }
      // Battlements.
      if (i.isEven) _poly([(-0.45, -0.6), (0.45, -0.6), (0.45, -1.05), (-0.45, -1.05)], const Color(0xFF8C93A8));
    });
    _along(_fit(7, min: 4), (i) {
      _poly([(-0.16, -0.2), (0.16, -0.2), (0.08, 0.65), (-0.08, 0.65)], const Color(0xFF8A5A2B));
      _poly([(-0.36, -0.45), (0.36, -0.45), (0.22, -0.15), (-0.22, -0.15)], const Color(0xFF2A2F3F));
      c.translate(0, -u * 0.5);
      _glow(Offset(0, -u * 0.5), u * 2, const Color(0xFFFF9A1F));
      final f = math.sin((t * 5 + i * 0.3) * _tau);
      _tongue(u * 0.45, u * (1.5 + 0.3 * f), u * 0.3 * f, heat.$2);
      _tongue(u * 0.26, u * (0.95 - 0.2 * f), -u * 0.18 * f, heat.$3);
    });
  }

  // ── Mythic ──────────────────────────────────────────────────────────
  void _solar() {
    _band(const Color(0xFF0B0F2E), 1.5);
    _band(const Color(0x667F8FE0), 0.07);
    _along(_fit(0.9), (i) {
      final twinkle = math.sin((t * 2 + i * 0.37) * _tau).abs();
      _star(Offset(0, u * 1.1 * math.sin(i * 12.9)), u * (0.08 + 0.2 * twinkle), Colors.white);
    });
    // A comet and four worlds, each at its own pace.
    for (var k = 12; k >= 0; k--) {
      _at(-t * 2 - k * u * 0.22 / _length * -1, () {
        c.drawCircle(Offset(0, -u * 0.5), u * 0.4 * (1 - k / 13), _fill(const Color(0xFF9FE8FF).withValues(alpha: 1 - k / 13)));
      });
    }
    _at(t, () {
      _glow(Offset.zero, u * 2.4, const Color(0xFFFFB02E));
      for (var k = 0; k < 10; k++) {
        final a = k * _tau / 10 + t * _tau * 2;
        c.drawLine(Offset(math.cos(a), math.sin(a)) * u * 0.9, Offset(math.cos(a), math.sin(a)) * u * 1.35,
            _line(const Color(0xFFFFD23F), u * 0.14));
      }
      _circle(Offset.zero, u * 0.85, const Color(0xFFFFC21F));
      _eyes(u * 0.28, -u * 0.08, u * 0.12);
      c.drawArc(Rect.fromCircle(center: Offset(0, u * 0.12), radius: u * 0.3), 0.3, math.pi - 0.6, false, _line(_ink, u * 0.1));
    });
    _at(t + 0.27, () {
      _circle(Offset.zero, u * 0.7, const Color(0xFF2F8FE8));
      _oval(Offset(-u * 0.15, -u * 0.15), u * 0.5, u * 0.35, const Color(0xFF5FD068));
      _oval(Offset(u * 0.25, u * 0.25), u * 0.35, u * 0.25, const Color(0xFF5FD068));
      c.drawCircle(Offset(math.cos(t * _tau * 4), math.sin(t * _tau * 4)) * u * 1.05, u * 0.2, _fill(const Color(0xFFD9DCE8)));
    });
    _at(t + 0.52, () {
      _circle(Offset.zero, u * 0.62, const Color(0xFFE8A35A));
      c.save();
      c.rotate(-0.4);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: u * 2.1, height: u * 0.55), _line(const Color(0xFFFFE7B0), u * 0.15));
      c.restore();
    });
    _at(t + 0.76, () {
      _circle(Offset.zero, u * 0.5, const Color(0xFFE8543F));
      c.drawCircle(Offset(-u * 0.14, -u * 0.1), u * 0.14, _fill(const Color(0xFFA8301F)));
    });
  }

  void _serpent() {
    _band(const Color(0x55FFD23F), 0.35);
    const body = Color(0xFF14A866);
    const belly = Color(0xFFFFD866);
    final gap = u * 0.55 / _length;
    final segments = math.min(46, (_length * 0.7 / (u * 0.55)).floor());
    double weave(int k) => u * 0.5 * math.sin(t * _tau * 4 - k * 0.45);
    for (var k = segments; k >= 1; k--) {
      final size = u * (0.78 - 0.5 * k / segments);
      _at(t - k * gap, () {
        c.translate(0, weave(k));
        if (k % 3 == 0) _poly([(-0.3, -size / u * 0.7), (0.05, -size / u * 1.7), (0.3, -size / u * 0.7)], const Color(0xFFFF4D5E));
        _circle(Offset.zero, size, body);
        c.drawArc(Rect.fromCircle(center: Offset.zero, radius: size * 0.65), 0.4, 2.3, false, _line(belly, size * 0.35));
      });
    }
    _at(t, () {
      c.translate(0, weave(0));
      for (final side in [-1.0, 1.0]) {
        _poly([(-0.2, side * 0.55), (-1.3, side * 1.25), (0.2, side * 0.75)], belly);
        c.drawPath(
            Path()
              ..moveTo(u * 1.1, side * u * 0.25)
              ..quadraticBezierTo(u * 1.5, side * u * (1.1 + 0.2 * _wave(0.2)), u * 0.7, side * u * 1.4),
            _line(belly, u * 0.12));
      }
      _oval(Offset(u * 0.35, 0), u * 1.9, u * 1.35, body);
      _oval(Offset(u * 1.05, 0), u * 0.85, u * 0.85, const Color(0xFF1FCB7C));
      for (final side in [-1.0, 1.0]) {
        _circle(Offset(u * 0.45, side * u * 0.38), u * 0.26, Colors.white);
        c.drawCircle(Offset(u * 0.52, side * u * 0.38), u * 0.13, _fill(const Color(0xFFD7261E)));
      }
      // Fire breath.
      final breath = math.max(0.0, math.sin(t * _tau * 3));
      c.save();
      c.translate(u * 1.35, 0);
      c.rotate(math.pi / 2);
      _tongue(u * 0.55 * breath, u * 2.2 * breath, u * 0.3 * _wave(0.1) * breath, heat.$2);
      _tongue(u * 0.3 * breath, u * 1.4 * breath, 0, heat.$3);
      c.restore();
    });
    // The pearl it is chasing.
    _at(t + 0.14, () {
      final pulse = 1 + 0.15 * math.sin(t * _tau * 8);
      _glow(Offset.zero, u * 1.6 * pulse, const Color(0xFF9FF5FF));
      _circle(Offset.zero, u * 0.55 * pulse, const Color(0xFFE8FDFF));
    });
  }

  void _pharaoh() {
    const gold = Color(0xFFFFC23D);
    const lapis = Color(0xFF1B49B5);
    _band(const Color(0xFF8A5A0A), 1.35);
    _band(gold, 1.05);
    _along(_fit(0.8, even: 2), (i) {
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: u * 0.36, height: u * 0.85),
          _fill(i.isEven ? lapis : const Color(0xFF17A8A0)));
    });
    // A band of light sweeping the gold.
    for (var k = -4; k <= 4; k++) {
      _at(t + k * u * 0.25 / _length, () {
        c.drawLine(Offset(0, -u * 0.5), Offset(0, u * 0.5), _line(Colors.white.withValues(alpha: 0.5 * (1 - k.abs() / 5)), u * 0.3));
      });
    }
    _along(_fit(7, min: 4), (i) {
      if (i.isEven) {
        // A winged scarab.
        final flap = 0.18 * math.sin((t * 4 + i * 0.2) * _tau);
        for (final side in [-1.0, 1.0]) {
          c.save();
          c.scale(side, 1);
          c.rotate(-flap);
          for (var k = 0; k < 3; k++) {
            _poly([(0.3, -0.3 + k * 0.28), (1.9 - k * 0.3, -0.85 + k * 0.28), (1.5 - k * 0.3, -0.35 + k * 0.3), (0.35, k * 0.3)],
                k == 1 ? const Color(0xFF17A8A0) : lapis);
          }
          c.restore();
        }
        _circle(Offset(0, -u * 0.75), u * 0.36, const Color(0xFFE8543F));
        _oval(Offset(0, u * 0.1), u * 0.85, u * 1.15, const Color(0xFF17A8A0));
        c.drawLine(Offset(0, -u * 0.3), Offset(0, u * 0.62), _line(gold, u * 0.12));
      } else {
        // The watching eye.
        _oval(Offset.zero, u * 1.9, u * 1.05, const Color(0xFFFFF3CF));
        final look = u * 0.25 * _wave(i * 0.2);
        _circle(Offset(look, 0), u * 0.38, lapis);
        c.drawCircle(Offset(look, 0), u * 0.16, _fill(_ink));
        c.drawArc(Rect.fromCenter(center: Offset(0, -u * 0.2), width: u * 2.2, height: u * 1.3), math.pi, math.pi, false, _line(_ink, u * 0.18));
        c.drawLine(Offset(u * 0.2, u * 0.5), Offset(u * 0.55, u * 1.05), _line(_ink, u * 0.16));
      }
    });
  }

  void _fireworks() {
    _band(const Color(0xFF120A38), 1.25);
    _along(_fit(0.7), (i) {
      c.drawCircle(Offset(0, u * 0.4 * math.sin(i * 7.7)), u * 0.07, _fill(Colors.white54));
    });
    const colors = [Color(0xFFFF4D8D), Color(0xFFFFD23F), Color(0xFF4DF0FF), Color(0xFF8CFF5C), Color(0xFFC77DFF)];
    _along(_fit(3.4, min: 5), (i) {
      final p = _frac(t * 2 + i * 0.381);
      final color = colors[i % 5];
      if (p < 0.25) {
        // The rocket climbing.
        final y = u * 0.5 - u * 1.9 * p * 4;
        c.drawLine(Offset(0, y + u * 0.8), Offset(0, y), _line(color.withValues(alpha: 0.7), u * 0.13));
        c.drawCircle(Offset(0, y), u * 0.17, _fill(Colors.white));
        return;
      }
      final q = (p - 0.25) / 0.75;
      final spread = u * 2.1 * Curves.easeOutCubic.transform(q);
      final fade = 1 - q * q;
      c.translate(0, -u * 1.4);
      if (q < 0.25) _glow(Offset.zero, u * 1.8, color);
      for (var k = 0; k < 12; k++) {
        final a = k * _tau / 12 + i;
        final dir = Offset(math.cos(a), math.sin(a));
        final fall = Offset(0, u * 0.7 * q * q);
        c.drawLine(dir * spread * 0.6 + fall, dir * spread + fall, _line(color.withValues(alpha: fade), u * 0.13));
        c.drawCircle(dir * spread * 1.08 + fall, u * 0.11 * fade, _fill(Colors.white.withValues(alpha: fade)));
      }
    });
  }
}
