part of 'gem_frame.dart';

const _tau = math.pi * 2;

/// The decorations of a board frame. They live on its band, so no cell is ever
/// covered. [t] is the 0..1 clock; every motion closes its loop.
class _Motifs {
  final Canvas c;
  final Size size;
  final double band;
  final GemFrameStyle s;
  final double t;

  _Motifs(this.c, this.size, this.band, this.s, this.t);

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  /// Size of a decoration: about half the band, so neighbours do not pile up.
  double get u => band * 0.52;

  /// The crystal series and the scenes draw their own corners.
  bool get stones => s.group != BoardFrameGroup.crystal && s.motif.scene == null;

  double wave([double phase = 0]) => math.sin((t + phase) * _tau);

  /// Runs [body] [count] times along the middle of the band, with "up"
  /// pointing outwards. [shift] moves them all along the frame.
  void along(int count, void Function(int i) body, {double shift = 0}) {
    final m = band * 0.52;
    final w = size.width - m * 2;
    final h = size.height - m * 2;
    final length = 2 * (w + h);
    for (var i = 0; i < count; i++) {
      var d = ((i + 0.5) / count + shift) % 1 * length;
      Offset p;
      double angle;
      if (d < w) {
        p = Offset(m + d, m);
        angle = 0;
      } else if (d < w + h) {
        p = Offset(m + w, m + d - w);
        angle = math.pi / 2;
      } else if (d < 2 * w + h) {
        p = Offset(m + w - (d - w - h), m + h);
        angle = math.pi;
      } else {
        p = Offset(m, m + h - (d - 2 * w - h));
        angle = -math.pi / 2;
      }
      final side = d < w ? d : d < w + h ? d - w : d < 2 * w + h ? d - w - h : d - 2 * w - h;
      final length0 = angle == 0 || angle == math.pi ? w : h;
      final fade = stones ? GemFramePainter.cornerFade(math.min(side, length0 - side), band) : 1.0;
      if (fade == 0) continue;
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(angle);
      c.scale(fade);
      body(i);
      c.restore();
    }
  }

  RRect ring(double depth) =>
      RRect.fromRectAndRadius((Offset.zero & size).deflate(band * depth), Radius.circular(band * (1.1 - depth * 0.6)));

  /// Hands the band over to a whole animated scene.
  void _scene(SceneKind kind) {
    final track = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(band * 0.52), Radius.circular(band)));
    final heat = (s.dark, s.base, Color.lerp(s.light, const Color(0xFFFFF27A), 0.5)!);
    SceneArt(c, track, u, t, heat: heat).draw(kind);
  }

  void draw() => s.motif.scene != null
      ? _scene(s.motif.scene!)
      : switch (s.motif) {
        BoardMotif.plain => null,
        BoardMotif.forged => _forged(false),
        BoardMotif.bastion => _forged(true),
        BoardMotif.stripes => _stripes(),
        BoardMotif.pearls => _pearls(),
        BoardMotif.scallop => _scallop(),
        BoardMotif.rainbow => _rainbow(),
        BoardMotif.flowers => _flowers(),
        BoardMotif.vines => _vines(),
        BoardMotif.laurel => _laurel(),
        BoardMotif.clover => _clover(),
        BoardMotif.paws => _paws(),
        BoardMotif.butterflies => _butterflies(),
        BoardMotif.sakura => _sakura(),
        BoardMotif.snow => _snow(),
        BoardMotif.waves => _waves(),
        BoardMotif.bubbles => _bubbles(),
        BoardMotif.ice => _ice(),
        BoardMotif.aurora => _aurora(),
        BoardMotif.comet => _comet(),
        BoardMotif.stars => _stars(),
        BoardMotif.scales => _scales(),
        BoardMotif.runes => _runes(),
        BoardMotif.crown => _crown(),
        BoardMotif.hearts => _hearts(),
        BoardMotif.pixel => _pixel(),
        BoardMotif.notes => _notes(),
        BoardMotif.confetti => _confetti(),
        BoardMotif.circuit => _circuit(),
        _ => null,
      };

  // ── Shapes ──────────────────────────────────────────────────────────
  void solid(Path path, Color color) {
    c.drawPath(path, _fill(color));
    c.drawPath(path, _line(s.dark, band * 0.04));
  }

  void dot(Offset p, double r, Color color) {
    c.drawCircle(p, r, _fill(color));
    c.drawCircle(p, r, _line(s.dark, band * 0.04));
    c.drawCircle(p + Offset(-r * 0.3, -r * 0.35), r * 0.28, _fill(Colors.white));
  }

  void star(Offset p, double r, Color color, {int points = 5}) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final a = -math.pi / 2 + i * math.pi / points;
      final q = p + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * 0.42);
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    c.drawPath(path..close(), _fill(color));
  }

  void leaf(Offset p, double length, double angle, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(angle);
    solid(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.5, -length * 0.48, length, 0)
        ..quadraticBezierTo(length * 0.5, length * 0.48, 0, 0)
        ..close(),
      color,
    );
    c.restore();
  }

  void flower(double r, Color petal, double turn) {
    for (var k = 0; k < 5; k++) {
      final a = turn + k * _tau / 5;
      c.drawCircle(Offset(math.cos(a), math.sin(a)) * (r * 0.6), r * 0.52, _fill(petal));
    }
    c.drawCircle(Offset.zero, r * 0.42, _fill(const Color(0xFFFFD23F)));
  }

  Path heart(double r) => Path()
    ..moveTo(0, r)
    ..cubicTo(-r * 1.7, -r * 0.2, -r * 0.7, -r * 1.4, 0, -r * 0.45)
    ..cubicTo(r * 0.7, -r * 1.4, r * 1.7, -r * 0.2, 0, r)
    ..close();

  // ── Crystal ─────────────────────────────────────────────────────────
  static const _iron = Color(0xFF2B2734);
  static const _steel = Color(0xFFD9DCE8);

  /// A cut stone: four facets lit from the upper left.
  void crystal(double w, double h) {
    final points = [Offset(0, -h), Offset(w, 0), Offset(0, h), Offset(-w, 0)];
    final facets = [s.base, s.dark, s.base, s.light];
    for (var k = 0; k < 4; k++) {
      c.drawPath(Path()..addPolygon([points[k], points[(k + 1) % 4], Offset.zero], true), _fill(facets[k]));
    }
    c.drawPath(Path()..addPolygon(points, true), _line(const Color(0xFF14111B), band * 0.05));
    c.drawLine(Offset(-w * 0.55, -h * 0.12), Offset(-w * 0.08, -h * 0.7), _line(Colors.white, band * 0.05));
  }

  /// A chip of iron or steel pointing along [angle].
  void spike(double length, double width, double angle, Color color) {
    c.save();
    c.rotate(angle);
    solid(
      Path()..addPolygon([Offset(0, -width), Offset(length, 0), Offset(0, width)], true),
      color,
    );
    c.drawLine(Offset(length * 0.15, -width * 0.25), Offset(length * 0.75, 0), _line(Colors.white70, band * 0.03));
    c.restore();
  }

  /// Dark forged iron, a chain, shards of crystal and spiked corners. [royal]
  /// adds a great stone in the middle of every side.
  void _forged(bool royal) {
    c.drawRRect(ring(0.48), _line(_iron, band * 0.78));
    c.drawRRect(ring(0.14), _line(s.base.withValues(alpha: 0.7), band * 0.05));
    c.drawRRect(ring(0.84), _line(s.base.withValues(alpha: 0.7), band * 0.05));
    along(60, (i) {
      final link = Rect.fromCenter(
          center: Offset(0, u * 0.2), width: u * 0.62, height: i.isEven ? u * 0.34 : u * 0.12);
      c.drawOval(link, _line(const Color(0xFF8C879C), band * 0.07));
    });

    along(12, (i) {
      c.translate(0, u * 0.05);
      c.rotate(i % 2 == 0 ? math.pi / 2 - 0.35 : math.pi / 2 + 0.35);
      final glint = s.moving ? math.max(0.0, math.sin((t * 2 - i / 16) * _tau)) : 0.0;
      // Set in an iron claw.
      c.drawPath(
          Path()..addPolygon([Offset(0, -u * 1.65), Offset(u * 0.8, 0), Offset(0, u * 1.65), Offset(-u * 0.8, 0)], true),
          _fill(_iron));
      crystal(u * 0.56, u * 1.3);
      if (glint > 0.6) star(Offset(0, -u * 0.5), u * 0.7 * glint, Colors.white, points: 4);
    });

    if (royal) {
      along(4, (i) {
        for (final side in [-1.0, 1.0]) {
          for (final (x, length, tilt) in [(0.7, 1.7, 0.35), (1.5, 1.3, 0.2), (2.2, 0.9, 0.1)]) {
            c.save();
            c.translate(side * u * x, u * 0.1);
            spike(u * length * 0.8, u * 0.3, -math.pi / 2 + side * (tilt + 0.35), _iron);
            c.restore();
          }
          c.save();
          c.translate(side * u * 1.45, u * 0.05);
          c.rotate(math.pi / 2);
          crystal(u * 0.34, u * 0.7);
          c.restore();
        }
        final pulse = s.moving ? 1 + wave(i / 4) * 0.08 : 1.0;
        c.scale(pulse);
        crystal(u * 1.15, u * 1.7);
        star(Offset.zero, u * 0.62 * (s.moving ? 0.6 + wave(i / 4).abs() * 0.5 : 0.7), Colors.white, points: 4);
      });
    }

    final m = band * 0.62;
    for (final (at, angle) in [
      (Offset(m, m), -math.pi * 0.75),
      (Offset(size.width - m, m), -math.pi * 0.25),
      (Offset(size.width - m, size.height - m), math.pi * 0.25),
      (Offset(m, size.height - m), math.pi * 0.75),
    ]) {
      c.save();
      c.translate(at.dx, at.dy);
      if (royal) {
        spike(band * 0.95, band * 0.2, angle - 0.75, _iron);
        spike(band * 0.95, band * 0.2, angle + 0.75, _iron);
      }
      spike(band * 1.25, band * 0.46, angle, _steel);
      c.rotate(angle + math.pi / 2);
      crystal(band * 0.6, band * 0.88);
      c.restore();
    }
  }

  // ── Colours ─────────────────────────────────────────────────────────
  void _stripes() => along(32, (i) {
        if (i.isOdd) return;
        solid(
          Path()
            ..moveTo(-u * 0.5, -u * 0.7)
            ..lineTo(u * 0.4, -u * 0.7)
            ..lineTo(u * 0.1, u * 0.7)
            ..lineTo(-u * 0.8, u * 0.7)
            ..close(),
          Colors.white,
        );
      }, shift: s.moving ? t / 20 : 0);

  void _pearls() => along(34, (i) => dot(Offset.zero, u * (i.isEven ? 0.62 : 0.42), i.isEven ? s.light : Colors.white));

  void _scallop() => along(28, (i) {
        c.drawArc(Rect.fromCircle(center: Offset(0, -u * 0.1), radius: u * 0.72), 0, math.pi, true, _fill(s.light));
        c.drawCircle(Offset(0, u * 0.2), u * 0.16, _fill(s.dark));
      });

  void _rainbow() {
    const colors = [
      Color(0xFFFF4D5E), Color(0xFFFF9F1C), Color(0xFFFFE23D), Color(0xFF4CD137), Color(0xFF1EA7FD), //
      Color(0xFFA855F7), Color(0xFFFF4D5E),
    ];
    c.drawRRect(
      ring(0.48),
      _line(Colors.white, band * 0.62)
        ..shader = SweepGradient(colors: colors, transform: GradientRotation(t * _tau)).createShader(Offset.zero & size),
    );
    along(18, (i) => star(Offset.zero, u * 0.45 * (1 + wave(i / 6) * 0.25), Colors.white, points: 4));
  }

  // ── Nature ──────────────────────────────────────────────────────────
  void _flowers() => along(18, (i) {
        final sway = s.moving ? wave(i / 8) : 0.0;
        for (final side in [-1.0, 1.0]) {
          leaf(Offset.zero, u * 1.25, (side < 0 ? math.pi : 0) + side * sway * 0.35 - 0.3, const Color(0xFF5CC265));
        }
        if (i.isEven) {
          flower(u * 0.82 * (1 + sway * 0.12), i % 4 == 0 ? s.light : Colors.white, i + (s.moving ? t * _tau / 5 : 0));
        }
      });

  void _vines() {
    c.drawRRect(ring(0.5), _line(const Color(0xFF3B7A2E), band * 0.1));
    along(38, (i) => leaf(Offset.zero, u * 1.05, i.isEven ? -0.8 : 0.8, i % 3 == 0 ? s.light : s.base));
  }

  void _laurel() => along(40, (i) {
        for (final side in [-1.0, 1.0]) {
          leaf(Offset.zero, u * 0.95, side * 0.6, i.isEven ? s.light : s.base);
        }
      });

  void _clover() => along(14, (i) {
        c.scale(1 + (s.moving ? wave(i / 6) * 0.14 : 0));
        for (var k = 0; k < 4; k++) {
          c.save();
          c.rotate(k * math.pi / 2 + math.pi / 4);
          c.translate(0, -u * 0.4);
          solid(heart(u * 0.38), s.light);
          c.restore();
        }
        c.drawCircle(Offset.zero, u * 0.14, _fill(s.dark));
      });

  void _paws() => along(14, (i) {
        c.rotate(i.isEven ? math.pi / 2 - 0.2 : math.pi / 2 + 0.2);
        c.translate(i.isEven ? -u * 0.2 : u * 0.2, 0);
        dot(Offset(0, u * 0.25), u * 0.42, s.light);
        for (final (x, y) in [(-0.62, -0.2), (-0.22, -0.55), (0.22, -0.55), (0.62, -0.2)]) {
          c.drawCircle(Offset(x * u, y * u), u * 0.19, _fill(s.light));
        }
      });

  void _butterflies() => along(10, (i) {
        final flap = 0.45 + 0.55 * math.sin((t * 6 + i * 0.3) * _tau).abs();
        c.translate(0, wave(i / 7) * u * 0.25);
        c.scale(1.2);
        for (final side in [-1.0, 1.0]) {
          c.save();
          c.scale(side * flap, 1);
          solid(Path()..addOval(Rect.fromLTWH(u * 0.04, -u * 0.8, u * 0.95, u * 0.9)), i.isEven ? const Color(0xFFFFB02E) : Colors.white);
          solid(Path()..addOval(Rect.fromLTWH(u * 0.04, 0, u * 0.7, u * 0.7)),
              i.isEven ? const Color(0xFFFFE45C) : const Color(0xFF7FE3FF));
          c.restore();
        }
        c.drawLine(Offset(0, -u * 0.55), Offset(0, u * 0.5), _line(s.dark, u * 0.2));
      });

  void _sakura() {
    along(12, (i) => flower(u * (i.isEven ? 0.85 : 0.6), s.light, i + t * _tau / 5));
    along(24, (i) {
      final p = (t * 2 + i / 7) % 1;
      leaf(Offset(0, wave(i / 5) * u * 0.5), u * 0.55, p * _tau, i.isEven ? Colors.white : s.light);
    }, shift: t / 4);
  }

  // ── Elements ────────────────────────────────────────────────────────
  void _snow() => along(18, (i) {
        c.rotate(s.moving ? t * _tau / 6 : 0);
        final r = u * (i.isEven ? 0.85 : 0.55);
        for (var k = 0; k < 3; k++) {
          final a = k * math.pi / 3;
          final tip = Offset(math.cos(a), math.sin(a)) * r;
          c.drawLine(-tip, tip, _line(Colors.white, u * 0.13));
        }
        c.drawCircle(Offset.zero, u * 0.16, _fill(s.base));
      });

  void _waves() {
    for (final (depth, color, count, dir) in [(0.36, s.light, 34.0, 1.0), (0.64, Colors.white, 42.0, -1.0)]) {
      final metrics = (Path()..addRRect(ring(depth))).computeMetrics().first;
      final path = Path();
      for (var i = 0; i <= 260; i++) {
        final tangent = metrics.getTangentForOffset(metrics.length * (i % 260) / 260)!;
        final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
        final p = tangent.position + normal * math.sin(i / 260 * count * _tau + dir * t * _tau * 3) * u * 0.32;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path, _line(color, u * 0.24));
    }
  }

  void _bubbles() => along(32, (i) {
        final p = (t + i * 0.137) % 1;
        final r = u * (0.2 + i % 4 * 0.16) * math.sin(p * math.pi);
        final at = Offset(wave(i / 9) * u * 0.3, u * 0.5 - p * u);
        c.drawCircle(at, r, _fill(s.light.withValues(alpha: 0.45)));
        c.drawCircle(at, r, _line(Colors.white, u * 0.09));
      });

  void _ice() {
    along(36, (i) {
      final h = u * (0.7 + (i * 7 % 5) * 0.16);
      solid(
        Path()
          ..moveTo(-u * 0.35, u * 0.85)
          ..lineTo(0, u * 0.85 - h * 1.5)
          ..lineTo(u * 0.35, u * 0.85)
          ..close(),
        i.isEven ? Colors.white : s.light,
      );
    });
    along(8, (i) => star(Offset.zero, u * 0.8 * math.sin(((t + i / 8) % 1) * math.pi), Colors.white, points: 4));
  }

  void _aurora() {
    final colors = [const Color(0xFF5CF2B0), s.light, const Color(0xFFC77DFF)];
    for (var k = 0; k < 3; k++) {
      c.drawRRect(
        ring(0.3 + k * 0.2),
        _line(Colors.white, band * 0.28)
          ..shader = SweepGradient(
            colors: [colors[k].withValues(alpha: 0), colors[k], colors[k].withValues(alpha: 0), colors[k], colors[k].withValues(alpha: 0)],
            transform: GradientRotation((k.isEven ? t : -t) * _tau + k),
          ).createShader(Offset.zero & size),
      );
    }
    along(18, (i) => star(Offset(0, wave(i / 4) * u * 0.4), u * 0.45 * math.sin(((t + i / 9) % 1) * math.pi), Colors.white,
        points: 4));
  }

  void _comet() {
    along(24, (i) => c.drawCircle(Offset(0, (i % 3 - 1) * u * 0.35), u * 0.09, _fill(Colors.white70)));
    for (var k = 0; k < 4; k++) {
      for (var tail = 14; tail >= 0; tail--) {
        final fade = 1 - tail / 15;
        along(1, (_) => c.drawCircle(Offset.zero, u * 0.62 * fade, _fill(s.light.withValues(alpha: fade * 0.9))),
            shift: t + k / 4 - tail * 0.006);
      }
      along(1, (_) => star(Offset.zero, u * 0.95, Colors.white, points: 4), shift: t + k / 4);
    }
  }

  // ── Fantasy ─────────────────────────────────────────────────────────
  void _stars() => along(22, (i) {
        final twinkle = s.moving ? 1 + wave(i / 5) * 0.35 : 1.0;
        star(Offset(0, i % 3 == 0 ? -u * 0.2 : u * 0.15), u * (i.isEven ? 0.7 : 0.42) * twinkle,
            i.isEven ? const Color(0xFFFFE45C) : Colors.white);
      });

  void _scales() {
    for (final (dy, shift) in [(u * 0.28, 0.0), (-u * 0.28, 0.5)]) {
      along(26, (i) {
        c.translate(shift * u, dy);
        final r = Rect.fromCircle(center: Offset.zero, radius: u * 0.62);
        c.drawArc(r, 0, math.pi, true, _fill(i.isEven ? s.base : s.light));
        c.drawArc(r, 0, math.pi, true, _line(s.dark, band * 0.05));
      });
    }
  }

  void _runes() {
    along(18, (i) {
      final rng = math.Random(i + 4);
      final glow = s.moving ? 0.5 + 0.5 * wave(i / 8) : 1.0;
      final path = Path()..moveTo((rng.nextDouble() - 0.5) * u, -u * 0.65);
      for (var k = 1; k <= 3; k++) {
        path.lineTo((rng.nextDouble() - 0.5) * u * 1.2, -u * 0.65 + k * u * 0.43);
      }
      c.drawPath(path, _line(s.light.withValues(alpha: 0.35 + glow * 0.5), u * 0.3));
      c.drawPath(path, _line(Colors.white.withValues(alpha: glow), u * 0.1));
    });
  }

  void _crown() {
    along(24, (i) => dot(Offset.zero, u * 0.34, i.isEven ? const Color(0xFFFF3B6B) : const Color(0xFF35C8FF)),
        shift: t / 16);
    along(4, (i) {
      solid(
        Path()
          ..moveTo(-u * 2.2, u * 0.7)
          ..lineTo(-u * 2.6, -u * 1.0)
          ..lineTo(-u * 1.1, -u * 0.2)
          ..lineTo(0, -u * 1.4 - wave(i / 4) * u * 0.15)
          ..lineTo(u * 1.1, -u * 0.2)
          ..lineTo(u * 2.6, -u * 1.0)
          ..lineTo(u * 2.2, u * 0.7)
          ..close(),
        const Color(0xFFFFD23F),
      );
      dot(Offset(0, u * 0.05), u * 0.42, s.base);
    });
    along(14, (i) => star(Offset.zero, u * 0.65 * math.sin(((t * 2 + i / 7) % 1) * math.pi), Colors.white, points: 4));
  }

  // ── Fun ─────────────────────────────────────────────────────────────
  void _hearts() => along(18, (i) {
        c.scale(1 + (s.moving ? math.max(0, wave(i / 12)) * 0.3 : 0));
        solid(heart(u * (i.isEven ? 0.68 : 0.46)), i.isEven ? s.light : Colors.white);
      });

  void _pixel() {
    final shift = (t * 8).floor();
    along(40, (i) {
      final square = Rect.fromCenter(center: Offset.zero, width: u * 0.9, height: u * 0.9);
      c.drawRect(square.inflate(band * 0.04), _fill(s.dark));
      c.drawRect(square, _fill((i + shift) % 4 < 2 ? s.light : s.base));
      c.drawRect(Rect.fromLTWH(square.left + u * 0.1, square.top + u * 0.1, u * 0.24, u * 0.24), _fill(Colors.white70));
    });
  }

  void _notes() => along(18, (i) {
        c.translate(0, s.moving ? wave(i / 5) * u * 0.28 : (i.isEven ? -u * 0.1 : u * 0.1));
        final color = i.isEven ? s.light : Colors.white;
        c.drawLine(Offset(u * 0.24, u * 0.3), Offset(u * 0.24, -u * 0.75), _line(color, u * 0.17));
        c.drawLine(Offset(u * 0.24, -u * 0.75), Offset(u * 0.68, -u * 0.42), _line(color, u * 0.17));
        solid(Path()..addOval(Rect.fromCenter(center: Offset(-u * 0.05, u * 0.38), width: u * 0.68, height: u * 0.52)), color);
      });

  void _confetti() => along(54, (i) {
        const mix = [Color(0xFFFF5DA2), Color(0xFFFFE23D), Color(0xFF5CF2C0), Color(0xFF5CB8FF), Colors.white];
        final p = (t + i * 0.073) % 1;
        c.translate(0, (i * 7 % 5 - 2) * u * 0.28 + (s.moving ? wave(p) * u * 0.2 : 0));
        c.rotate(i + (s.moving ? p * _tau : 0));
        if (i % 3 == 0) {
          c.drawCircle(Offset.zero, u * 0.22, _fill(mix[i % 5]));
        } else {
          c.drawRect(Rect.fromCenter(center: Offset.zero, width: u * 0.62, height: u * 0.28), _fill(mix[i % 5]));
        }
      });

  void _circuit() {
    c.drawRRect(ring(0.5), _line(s.light.withValues(alpha: 0.6), band * 0.07));
    along(20, (i) {
      final dir = i.isEven ? -1.0 : 1.0;
      c.drawLine(Offset.zero, Offset(u * 0.4, dir * u * 0.6), _line(s.light, band * 0.07));
      final lit = !s.moving || ((t * 3 + i / 9) % 1) < 0.5;
      dot(Offset(u * 0.4, dir * u * 0.6), u * 0.22, lit ? Colors.white : s.base);
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: u * 0.45, height: u * 0.45), _fill(s.base));
    });
  }
}
