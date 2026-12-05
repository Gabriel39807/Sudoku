// Draws the board backgrounds and writes them as PNG into build/backgrounds.
//
//   flutter test tool/bake_backgrounds_test.dart
//   python tool/pack_backgrounds.py
//
// They are baked once so the game only shows a picture: no cost per frame.
import 'package:flutter_app/features/cosmetics/domain/collection_backgrounds.dart';
import 'package:flutter_app/features/cosmetics/domain/collection_themes.dart';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

const side = 720.0;
const tau = math.pi * 2;

void main() {
  testWidgets('bake', (tester) async {
    await tester.runAsync(() async {
      for (final background in [...BackgroundCatalog.all, ...BackgroundCatalog.specials]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, side, side));
        final art = Art(canvas, background.id.hashCode);
        final set = collectionBackgrounds.where((c) => c.id == background.id).firstOrNull;
        if (set == null) {
          art.draw(background.id);
        } else {
          art.pattern(set.pattern, collectionThemes.firstWhere((t) => background.id.startsWith('col_g_${t.id}_')));
        }
        final image = await recorder.endRecording().toImage(side.toInt(), side.toInt());
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/backgrounds/${background.rarity.name}/${background.id}.png')
          ..createSync(recursive: true);
        file.writeAsBytesSync(bytes!.buffer.asUint8List());
      }
    });
  });
}

class Art {
  final Canvas c;
  final math.Random random;

  Art(this.c, int seed) : random = math.Random(seed);

  double next([double max = 1]) => random.nextDouble() * max;
  Offset anywhere() => Offset(next(side), next(side));

  static Color hex(int rgb, [double alpha = 1]) => Color(0xFF000000 | rgb).withValues(alpha: alpha);
  Paint fill(Color color) => Paint()..color = color;
  Paint line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  void sky(List<int> colors, {Alignment from = Alignment.topLeft, Alignment to = Alignment.bottomRight}) {
    const area = Rect.fromLTWH(0, 0, side, side);
    c.drawRect(area, Paint()..shader = LinearGradient(begin: from, end: to, colors: [for (final x in colors) hex(x)]).createShader(area));
  }

  /// A soft round light.
  void glow(Offset at, double r, int color, [double alpha = 0.4]) {
    c.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(colors: [hex(color, alpha), hex(color, 0)])
              .createShader(Rect.fromCircle(center: at, radius: r)));
  }

  void mist(List<int> colors, {int count = 14, double alpha = 0.3}) {
    for (var i = 0; i < count; i++) {
      glow(anywhere(), 90 + next(220), colors[i % colors.length], alpha);
    }
  }

  void stars(int count, [int color = 0xFFFFFF]) {
    for (var i = 0; i < count; i++) {
      final at = anywhere();
      final r = 0.6 + next(1.8);
      c.drawCircle(at, r, fill(hex(color, 0.25 + next(0.6))));
      if (i % 17 == 0) {
        glow(at, 14, color, 0.5);
        c.drawLine(at - const Offset(8, 0), at + const Offset(8, 0), line(hex(color, 0.6), 1));
        c.drawLine(at - const Offset(0, 8), at + const Offset(0, 8), line(hex(color, 0.6), 1));
      }
    }
  }

  void polygon(List<Offset> points, Color color) => c.drawPath(Path()..addPolygon(points, true), fill(color));

  Offset polar(Offset at, double angle, double r) => at + Offset(math.cos(angle), math.sin(angle)) * r;

  void petals(Offset at, double r, Color color, double turn, {int count = 5}) {
    for (var k = 0; k < count; k++) {
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(turn + k * tau / count);
      c.drawOval(Rect.fromLTWH(r * 0.15, -r * 0.34, r * 0.95, r * 0.68), fill(color));
      c.restore();
    }
    c.drawCircle(at, r * 0.22, fill(color));
  }

  void leaf(Offset at, double length, double angle, Color color) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.drawPath(
        Path()
          ..quadraticBezierTo(length * 0.5, -length * 0.42, length, 0)
          ..quadraticBezierTo(length * 0.5, length * 0.42, 0, 0),
        fill(color));
    c.drawLine(Offset.zero, Offset(length * 0.82, 0), line(color, 2));
    c.restore();
  }

  void ridge(double base, double height, Color color, {int peaks = 6}) {
    final path = Path()
      ..moveTo(0, side)
      ..lineTo(0, base);
    for (var i = 1; i <= peaks * 2; i++) {
      path.lineTo(side * i / (peaks * 2), base - (i.isOdd ? height * (0.5 + next(0.5)) : next(height * 0.2)));
    }
    c.drawPath(path..lineTo(side, side)..close(), fill(color));
  }

  void grid(double step, void Function(Offset at, int x, int y) body, {bool stagger = true}) {
    var y = 0;
    for (var dy = 0.0; dy < side + step; dy += step) {
      var x = 0;
      for (var dx = stagger && y.isOdd ? step / 2 : 0.0; dx < side + step; dx += step) {
        body(Offset(dx, dy), x++, y);
      }
      y++;
    }
  }

  /// Soft clouds of colour with a few floating lights.
  void haze(List<int> base, List<int> lights, int spark) {
    sky(base);
    mist(lights);
    for (var i = 0; i < 40; i++) {
      final at = anywhere();
      final r = 4 + next(16);
      c.drawCircle(at, r, fill(hex(spark, 0.05 + next(0.1))));
      c.drawCircle(at, r, line(hex(spark, 0.12), 1.5));
    }
  }

  void moon(Offset at, double r, int color) {
    glow(at, r * 3, color, 0.35);
    c.drawCircle(at, r, fill(hex(color, 0.7)));
  }

  void hill(double base, double wave, double phase, int color) {
    final path = Path()..moveTo(0, side);
    for (var x = 0.0; x <= side + 12; x += 12) {
      path.lineTo(x, base + wave * math.sin(x / 120 + phase));
    }
    c.drawPath(path..lineTo(side, side)..close(), fill(hex(color)));
  }

  void clouds(double y, int color) {
    for (var x = -20.0; x < side + 40; x += 54) {
      c.drawCircle(Offset(x + next(20), y + next(22)), 42 + next(26), fill(hex(color)));
    }
    c.drawRect(Rect.fromLTWH(0, y + 34, side, side), fill(hex(color)));
  }

  void grass(int color) {
    for (var i = 0; i < 240; i++) {
      final x = next(side);
      c.drawPath(
          Path()
            ..moveTo(x, side)
            ..quadraticBezierTo(x + next(30) - 15, side - 50, x + next(70) - 35, side - 40 - next(90)),
          line(hex(color, 0.6), 3));
    }
  }

  /// A forking plant: coral, bare tree.
  void branch(Offset from, double length, double angle, Color color, int depth) {
    final to = polar(from, angle, length);
    c.drawLine(from, to, line(color, depth * 3.0));
    if (depth <= 1) return;
    branch(to, length * 0.68, angle - 0.35 - next(0.35), color, depth - 1);
    branch(to, length * 0.68, angle + 0.35 + next(0.35), color, depth - 1);
  }

  void shards(int count, List<int> colors) {
    for (var i = 0; i < count; i++) {
      final fromTop = i.isOdd;
      final x = next(side);
      final h = 70 + next(200);
      final w = 18 + next(36);
      final base = fromTop ? 0.0 : side;
      final tip = Offset(x + next(50) - 25, fromTop ? h : side - h);
      polygon([Offset(x - w, base), tip, Offset(x, base)], hex(colors[i % colors.length], 0.45));
      polygon([Offset(x, base), tip, Offset(x + w, base)], hex(colors[i % colors.length], 0.24));
      c.drawLine(Offset(x, base), tip, line(hex(0xFFFFFF, 0.25), 1.5));
    }
  }

  void house(Offset at, double w) {
    c.drawRect(Rect.fromLTWH(at.dx - w / 2, at.dy - w * 0.6, w, w * 0.8), fill(hex(0x1E2A52)));
    polygon([at + Offset(-w * 0.68, -w * 0.6), at + Offset(0, -w * 1.15), at + Offset(w * 0.68, -w * 0.6)], hex(0xDCE8FF, 0.85));
    for (final dx in [-0.22, 0.18]) {
      final window = Rect.fromLTWH(at.dx + dx * w - 6, at.dy - w * 0.38, 12, 14);
      glow(window.center, 20, 0xFFD86B, 0.7);
      c.drawRect(window, fill(hex(0xFFE27A, 0.85)));
    }
  }

  void pine(Offset foot, double h, Color color) {
    for (var k = 0; k < 4; k++) {
      final y = foot.dy - h * k * 0.2;
      final w = h * (0.25 - k * 0.045);
      polygon([Offset(foot.dx - w, y), Offset(foot.dx, y - h * 0.4), Offset(foot.dx + w, y)], color);
    }
    c.drawRect(Rect.fromLTWH(foot.dx - 6, foot.dy, 12, side - foot.dy), fill(color));
  }

  void mushroom(Offset at, double r, int color) {
    glow(at, r * 2.6, color, 0.35);
    c.drawRect(Rect.fromCenter(center: at + Offset(0, r * 0.5), width: r * 0.45, height: r), fill(hex(0xE8F0FF, 0.45)));
    c.drawArc(Rect.fromCircle(center: at, radius: r), math.pi, math.pi, true, fill(hex(color, 0.7)));
  }

  /// A collection background: its deep colour and a quiet pattern.
  void pattern(String kind, CollectionTheme t) {
    int rgb(Color c) => c.toARGB32() & 0xFFFFFF;
    final main = rgb(t.main), accent = rgb(t.accent);
    sky([rgb(Color.lerp(t.dark, Colors.black, 0.25)!), rgb(Color.lerp(t.dark, t.main, 0.12)!)]);
    switch (kind) {
      case 'orbs':
        mist([main, accent], count: 16, alpha: 0.24);
      case 'waves':
        for (var k = 0; k < 11; k++) {
          final path = Path()..moveTo(0, k * 72.0);
          for (var x = 0.0; x <= side; x += 12) {
            path.lineTo(x, k * 72 + math.sin(x / 70 + k) * 26);
          }
          c.drawPath(path, line(hex(k.isEven ? main : accent, 0.24), 9));
        }
      case 'diamonds':
        for (var y = 0; y <= 8; y++) {
          for (var x = 0; x <= 8; x++) {
            c.save();
            c.translate(x * 90.0, y * 90.0);
            c.rotate(math.pi / 4);
            c.drawRect(const Rect.fromLTWH(-22, -22, 44, 44), fill(hex((x + y).isEven ? main : accent, 0.14)));
            c.restore();
          }
        }
      case 'sparkle':
        mist([main], count: 8, alpha: 0.2);
        stars(220, accent);
      case 'rings':
        for (var i = 0; i < 6; i++) {
          final at = anywhere();
          for (var r = 24.0; r < 190; r += 34) {
            c.drawCircle(at, r, line(hex(i.isEven ? main : accent, 0.12), 5));
          }
        }
      case 'scales':
        for (var y = 0; y <= 16; y++) {
          for (var x = 0; x <= 9; x++) {
            c.drawArc(Rect.fromCircle(center: Offset(x * 80.0 + (y.isEven ? 0 : 40), y * 45.0), radius: 40), 0, math.pi,
                false, line(hex(y % 3 == 0 ? accent : main, 0.2), 5));
          }
        }
      case 'rays':
        for (var i = 0; i < 18; i++) {
          final a = i * tau / 18;
          c.drawPath(
              Path()
                ..moveTo(360, 360)
                ..lineTo(360 + math.cos(a - 0.08) * 600, 360 + math.sin(a - 0.08) * 600)
                ..lineTo(360 + math.cos(a + 0.08) * 600, 360 + math.sin(a + 0.08) * 600),
              fill(hex(i.isEven ? main : accent, 0.12)));
        }
        glow(const Offset(360, 360), 240, accent, 0.14);
      default:
        for (var i = 0; i < 150; i++) {
          final at = anywhere();
          c.save();
          c.translate(at.dx, at.dy);
          c.rotate(next(tau));
          c.drawRRect(RRect.fromLTRBR(-12, -4, 12, 4, const Radius.circular(4)), fill(hex(i % 3 == 0 ? accent : main, 0.35)));
          c.restore();
        }
    }
  }

  void draw(String id) {
    switch (id) {
      // ── Free: calm ones that go with any frame ────────────────────
      case 'ember_forge':
        sky([0x1B1016, 0x3A1710], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 780), 520, 0xFF6A1F, 0.55);
        for (var i = 0; i < 160; i++) {
          final at = Offset(next(side), side - math.pow(next(), 1.6) * side);
          glow(at, 3 + next(7), 0xFFB347, 0.8);
        }
      case 'lava_core':
        sky([0x1A0B0B, 0x2B0E08]);
        for (var i = 0; i < 9; i++) {
          var at = anywhere();
          final path = Path()..moveTo(at.dx, at.dy);
          for (var k = 0; k < 7; k++) {
            at += Offset(next(150) - 75, next(150) - 75);
            path.lineTo(at.dx, at.dy);
          }
          c.drawPath(path, line(hex(0xFF4A12, 0.22), 18));
          c.drawPath(path, line(hex(0xFF8A1F, 0.65), 5));
          c.drawPath(path, line(hex(0xFFE27A, 0.8), 1.5));
        }
      case 'mist_blue':
        haze([0x0B1E4A, 0x123A66], [0x2F7BFF, 0x35C8FF, 0x5B4BD6], 0xBFE6FF);
      case 'mist_rose':
        haze([0x3A0F2C, 0x4D1745], [0xFF5DA2, 0xC04CFD, 0xFF8A8A], 0xFFD1E8);
      case 'mist_mint':
        haze([0x062C2A, 0x0E4636], [0x1EC9A8, 0x4CD137, 0x35C8FF], 0xD4FFE9);
      case 'mist_violet':
        haze([0x1A0F45, 0x2E1766], [0x8B5CF6, 0xC04CFD, 0x4F6BFF], 0xE7D6FF);
      case 'mist_amber':
        haze([0x3A1B06, 0x4A2A08], [0xFF9F1C, 0xFFD23F, 0xFF6A3D], 0xFFE9B0);
      case 'dots_night':
        sky([0x12173A, 0x1C2456]);
        grid(48, (at, x, y) => c.drawCircle(at, 5 + 3 * math.sin(x * 0.6 + y * 0.5), fill(hex(0x8FA6FF, 0.28))));
      case 'silk_waves':
        sky([0x08213D, 0x0D3B5E], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var k = 0; k < 14; k++) {
          final y = k * 58.0;
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x <= side; x += 12) {
            path.lineTo(x, y + 28 * math.sin(x / 95 + k * 0.8));
          }
          c.drawPath(path, line(hex(k.isEven ? 0x35C8FF : 0x1EC9A8, 0.3), 9));
        }
      case 'hive':
        sky([0x2B1B04, 0x432A06]);
        grid(62, (at, x, y) {
          final cell = Path()..addPolygon([for (var k = 0; k < 6; k++) polar(at, k * tau / 6 + tau / 12, 34)], true);
          if (random.nextInt(7) == 0) c.drawPath(cell, fill(hex(0xFFB81F, 0.2)));
          c.drawPath(cell, line(hex(0xFFC23D, 0.35), 3));
        });
      case 'leaves':
        sky([0x07210F, 0x123A1C]);
        for (var i = 0; i < 110; i++) {
          leaf(anywhere(), 40 + next(80), next(tau), hex([0x2E7D32, 0x4CAF50, 0x1B5E20][i % 3], 0.38));
        }
        mist([0xB7E778], count: 4, alpha: 0.12);
      case 'sakura_night':
        sky([0x1E0F33, 0x3C1847]);
        glow(const Offset(560, 150), 190, 0xFFD1E8, 0.3);
        for (var i = 0; i < 70; i++) {
          petals(anywhere(), 7 + next(24), hex(i % 3 == 0 ? 0xFFFFFF : 0xFF8FC0, 0.16 + next(0.28)), next(tau));
        }
      case 'snowfall':
        sky([0x0C1C38, 0x24476B], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 55; i++) {
          final at = anywhere();
          final r = 6 + next(18);
          for (var k = 0; k < 6; k++) {
            final tip = polar(at, k * tau / 6, r);
            c.drawLine(at, tip, line(hex(0xFFFFFF, 0.3), 2));
            c.drawLine(polar(at, k * tau / 6, r * 0.6), polar(tip, k * tau / 6 + 0.9, r * 0.28), line(hex(0xFFFFFF, 0.25), 1.5));
          }
        }
        stars(220);
      case 'starfield':
        sky([0x03041A, 0x0C1136]);
        mist([0x2A3A9F, 0x4B2F8F], count: 6, alpha: 0.22);
        stars(520);
      case 'dark_wood':
        sky([0x2A160B, 0x3B2010]);
        for (var plank = 0; plank < 6; plank++) {
          final x = plank * 120.0;
          c.drawRect(Rect.fromLTWH(x, 0, 120, side), fill(hex(plank.isEven ? 0x5A3418 : 0x482812, 0.5)));
          for (var i = 0; i < 12; i++) {
            final path = Path()..moveTo(x + 8 + next(104), 0);
            var dx = x + 8 + next(104);
            path.moveTo(dx, 0);
            for (var y = 60.0; y <= side + 60; y += 60) {
              path.lineTo(dx + next(14) - 7, y);
            }
            c.drawPath(path, line(hex(i.isEven ? 0x1E0E05 : 0x8A5A30, 0.32), 1 + next(2)));
          }
          c.drawLine(Offset(x, 0), Offset(x, side), line(hex(0x140903, 0.8), 4));
        }
      case 'black_marble':
        sky([0x101218, 0x1E222C]);
        for (var i = 0; i < 26; i++) {
          var at = anywhere();
          final path = Path()..moveTo(at.dx, at.dy);
          for (var k = 0; k < 5; k++) {
            final mid = at + Offset(next(160) - 40, next(120) - 60);
            at = mid + Offset(next(120) - 30, next(100) - 50);
            path.quadraticBezierTo(mid.dx, mid.dy, at.dx, at.dy);
          }
          c.drawPath(path, line(hex(0xC9CDDA, 0.05), 14));
          c.drawPath(path, line(hex(i % 5 == 0 ? 0xFFD86B : 0xE9ECF5, 0.22), 0.8 + next(1.6)));
        }
      case 'circuit_board':
        sky([0x03201E, 0x07302E]);
        grid(60, (at, x, y) {
          if (random.nextBool()) return;
          final turn = at + Offset(random.nextBool() ? 60 : 0, 0);
          final end = turn + Offset(0, random.nextBool() ? 60 : 30);
          final trace = Path()
            ..moveTo(at.dx, at.dy)
            ..lineTo(turn.dx, turn.dy)
            ..lineTo(end.dx, end.dy);
          c.drawPath(trace, line(hex(0x1EC9A8, 0.4), 3));
          c.drawCircle(end, 5, line(hex(0x6FFFE0, 0.55), 2.5));
        }, stagger: false);
      case 'mandala':
        sky([0x1B0E3A, 0x2A1250]);
        const centre = Offset(360, 360);
        glow(centre, 420, 0x8B5CF6, 0.3);
        for (var ring = 1; ring <= 7; ring++) {
          final r = ring * 52.0;
          final count = 6 + ring * 4;
          c.drawCircle(centre, r, line(hex(0xE7C2FF, 0.18), 2));
          for (var k = 0; k < count; k++) {
            leaf(polar(centre, k * tau / count, r - 30), 44, k * tau / count, hex(ring.isEven ? 0xC04CFD : 0x7C6BFF, 0.22));
            c.drawCircle(polar(centre, (k + 0.5) * tau / count, r), 3.5, fill(hex(0xFFE9A0, 0.35)));
          }
        }
      case 'sweet_hearts':
        sky([0x3A0A22, 0x551238]);
        grid(92, (at, x, y) {
          final r = (x + y).isEven ? 20.0 : 11.0;
          c.drawPath(
              Path()
                ..moveTo(at.dx, at.dy + r)
                ..cubicTo(at.dx - r * 1.7, at.dy - r * 0.2, at.dx - r * 0.7, at.dy - r * 1.4, at.dx, at.dy - r * 0.45)
                ..cubicTo(at.dx + r * 0.7, at.dy - r * 1.4, at.dx + r * 1.7, at.dy - r * 0.2, at.dx, at.dy + r),
              fill(hex(0xFF6FA5, 0.26)));
        });
      case 'paw_trail':
        sky([0x24170F, 0x3A2617]);
        grid(118, (at, x, y) {
          c.save();
          c.translate(at.dx, at.dy);
          c.rotate(math.sin(x * 2.0 + y) * 0.7);
          final paint = fill(hex(0xF5D7A8, 0.2));
          c.drawOval(Rect.fromCenter(center: const Offset(0, 10), width: 36, height: 30), paint);
          for (final toe in const [Offset(-22, -10), Offset(-8, -22), Offset(9, -22), Offset(22, -10)]) {
            c.drawCircle(toe, 7.5, paint);
          }
          c.restore();
        });
      case 'terrazzo':
        sky([0x1F2033, 0x2A2C44]);
        const chips = [0xFF8FB1, 0x7FE3FF, 0xFFE27A, 0x9BE86B, 0xC9A6FF];
        for (var i = 0; i < 330; i++) {
          final at = anywhere();
          final r = 4 + next(15);
          final turn = next(tau);
          polygon([for (var k = 0; k < 4; k++) polar(at, turn + k * tau / 4 + next(0.7), r * (0.5 + next(0.6)))],
              hex(chips[i % 5], 0.3));
        }
      case 'sun_rays':
        sky([0x2B1056, 0x4A1A5E]);
        const centre = Offset(360, 360);
        for (var k = 0; k < 28; k += 2) {
          polygon([centre, polar(centre, k * tau / 28, 620), polar(centre, (k + 1) * tau / 28, 620)], hex(0xFF8AD0, 0.13));
        }
        glow(centre, 340, 0xFFD23F, 0.28);
      case 'city_night':
        sky([0x0A0A2E, 0x37205C], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(160);
        glow(const Offset(140, 130), 120, 0xFFF3C4, 0.5);
        c.drawCircle(const Offset(140, 130), 34, fill(hex(0xFFF3C4, 0.75)));
        for (var layer = 0; layer < 2; layer++) {
          for (var x = 0.0; x < side; x += 62 + layer * 8) {
            final h = 90 + next(190) + (1 - layer) * 90;
            final building = Rect.fromLTWH(x, side - h, 58 + layer * 6, h);
            c.drawRect(building, fill(hex(layer == 0 ? 0x1B1650 : 0x0B0920)));
            for (var wy = building.top + 14; wy < side - 10; wy += 24) {
              for (var wx = building.left + 9; wx < building.right - 10; wx += 17) {
                if (random.nextInt(3) == 0) c.drawRect(Rect.fromLTWH(wx, wy, 7, 10), fill(hex(0xFFD86B, 0.55)));
              }
            }
          }
        }

      // ── Earned by level ───────────────────────────────────────────
      case 'obsidian_flare':
        sky([0x0B0A12, 0x1A1426]);
        for (var i = 0; i < 46; i++) {
          final at = anywhere();
          polygon([for (var k = 0; k < 3; k++) polar(at, next(tau), 50 + next(150))],
              hex([0x2B2442, 0x151021, 0x3A2F5C][i % 3], 0.55));
        }
        for (var i = 0; i < 12; i++) {
          final at = anywhere();
          c.drawLine(at, polar(at, next(tau), 60 + next(120)), line(hex(0xB98AFF, 0.45), 1.5));
          glow(at, 20, 0xB98AFF, 0.6);
        }
      case 'crimson_rift':
        sky([0x2A0714, 0x7A1B2E], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 430), 260, 0xFF7A3D, 0.6);
        c.drawCircle(const Offset(360, 430), 90, fill(hex(0xFFB35C, 0.7)));
        stars(90, 0xFFD1C2);
        ridge(500, 150, hex(0x4A0D1F), peaks: 4);
        ridge(580, 120, hex(0x2E0714), peaks: 6);
        ridge(660, 80, hex(0x17030A), peaks: 8);
      case 'shadow_glass':
        sky([0x0C1630, 0x1B2A55]);
        grid(104, (at, x, y) {
          final points = [for (var k = 0; k < 4; k++) polar(at, k * tau / 4, 62)];
          for (var k = 0; k < 4; k++) {
            polygon([at, points[k], points[(k + 1) % 4]], hex([0x4F7BD6, 0x1B2F66, 0x2B4A8F, 0x7FB0FF][k], 0.28));
          }
          c.drawPath(Path()..addPolygon(points, true), line(hex(0xBFDBFF, 0.3), 1.5));
        });
        mist([0x7FB0FF], count: 4, alpha: 0.18);
      case 'void_ember':
        sky([0x07031A, 0x150833]);
        mist([0xC04CFD, 0x4F2BD6, 0xFF4D8D, 0x1EA7FD], count: 22, alpha: 0.3);
        stars(380);
        for (var k = 0; k < 260; k++) {
          final r = k * 1.2;
          final at = polar(const Offset(380, 340), k * 0.11, r);
          glow(at, 6 + next(14), k.isEven ? 0xFF8AD0 : 0x8AB8FF, 0.28);
        }
      case 'infernal_crystal':
        sky([0x14061F, 0x2A0B33]);
        glow(const Offset(360, 720), 480, 0xFF3B8D, 0.4);
        for (var i = 0; i < 26; i++) {
          final fromTop = i.isOdd;
          final x = next(side);
          final h = 80 + next(230);
          final w = 20 + next(40);
          final base = fromTop ? 0.0 : side;
          final tip = Offset(x + next(60) - 30, fromTop ? h : side - h);
          final colour = [0xE0218A, 0x9B4DFF, 0xFF5A7A][i % 3];
          polygon([Offset(x - w, base), tip, Offset(x, base)], hex(colour, 0.5));
          polygon([Offset(x, base), tip, Offset(x + w, base)], hex(colour, 0.28));
          c.drawLine(Offset(x, base), tip, line(hex(0xFFFFFF, 0.25), 1.5));
        }
        stars(80, 0xFFC2E8);
      case 'molten_depths':
        sky([0x0A4A6E, 0x021424], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 7; i++) {
          final x = 60 + i * 105.0;
          polygon([Offset(x, 0), Offset(x + 40, 0), Offset(x - 90, side), Offset(x - 220, side)], hex(0x9FF5FF, 0.06));
        }
        for (var i = 0; i < 24; i++) {
          var at = Offset(next(side), side);
          final path = Path()..moveTo(at.dx, at.dy);
          for (var k = 0; k < 4; k++) {
            at += Offset(next(50) - 25, -30 - next(25));
            path.lineTo(at.dx, at.dy);
          }
          c.drawPath(path, line(hex(i.isEven ? 0x1FAE6B : 0x0F6B52, 0.6), 9));
        }
        for (var i = 0; i < 60; i++) {
          c.drawCircle(anywhere(), 2 + next(9), line(hex(0xD4FBFF, 0.3), 1.5));
        }
      case 'abyss_core':
        sky([0x030B1E, 0x082538], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(260);
        for (var band = 0; band < 3; band++) {
          final colour = [0x3DF5A0, 0x35C8FF, 0xC77DFF][band];
          for (var x = 0.0; x <= side; x += 7) {
            final y = 150 + band * 95 + 60 * math.sin(x / 110 + band * 1.7) + next(14);
            final h = 90 + next(70);
            final area = Rect.fromLTWH(x, y - h, 9, h);
            c.drawRect(
                area,
                Paint()
                  ..shader = LinearGradient(
                          begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [hex(colour, 0.28), hex(colour, 0)])
                      .createShader(area));
          }
        }
        ridge(640, 90, hex(0x020A14), peaks: 7);
      case 'shadow_veil':
        sky([0x070A24, 0x232C66], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(320);
        glow(const Offset(520, 170), 250, 0xBFD4FF, 0.45);
        c.drawCircle(const Offset(520, 170), 84, fill(hex(0xE8EEFF, 0.72)));
        for (final crater in const [Offset(495, 145), Offset(548, 190), Offset(525, 130)]) {
          c.drawCircle(crater, 13, fill(hex(0xAEBBE0, 0.7)));
        }
        for (var i = 0; i < 12; i++) {
          final at = Offset(next(side), 130 + next(330));
          for (var k = 0; k < 4; k++) {
            glow(at + Offset(k * 46.0 - 70, next(18)), 48 + next(24), 0x6F7FC0, 0.28);
          }
        }
        ridge(610, 110, hex(0x0A0D26), peaks: 5);
      case 'pagoda':
        sky([0x1F0E3C, 0x8A2E55], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(130, 0xFFE9F0);
        glow(const Offset(200, 240), 220, 0xFFB35C, 0.45);
        c.drawCircle(const Offset(200, 240), 100, fill(hex(0xFFC98A, 0.55)));
        ridge(590, 130, hex(0x3B1640), peaks: 4);
        final dark = hex(0x15081F);
        for (var floor = 0; floor < 5; floor++) {
          final y = 640 - floor * 78.0;
          final w = 170 - floor * 22.0;
          c.drawRect(Rect.fromCenter(center: Offset(500, y - 24), width: w * 1.1, height: 52), fill(dark));
          c.drawPath(
              Path()
                ..moveTo(500 - w - 18, y - 42)
                ..quadraticBezierTo(500 - w * 0.5, y - 52, 500 - w * 0.55, y - 76)
                ..lineTo(500 + w * 0.55, y - 76)
                ..quadraticBezierTo(500 + w * 0.5, y - 52, 500 + w + 18, y - 42)
                ..close(),
              fill(dark));
          glow(Offset(500, y - 22), 22, 0xFFD86B, 0.8);
        }
        c.drawRect(const Rect.fromLTWH(496, 214, 8, 50), fill(dark));
        c.drawRect(const Rect.fromLTWH(0, 640, side, 80), fill(dark));
        for (var i = 0; i < 46; i++) {
          petals(anywhere(), 5 + next(11), hex(0xFFA6C9, 0.4), next(tau));
        }
      // ── Plain default ─────────────────────────────────────────────
      case 'classic':
        sky([0x23205A, 0x1A1744]);
        glow(const Offset(360, 360), 460, 0x5B52C0, 0.28);
      case 'firefly_meadow':
        sky([0x07162B, 0x12321F], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(90);
        ridge(560, 90, hex(0x0E2A1A), peaks: 5);
        grass(0x1F5A2E);
      case 'calm_bubbles':
        haze([0x0A2C48, 0x0C4258], [0x2ED3E6, 0x2F7BFF], 0xD4FBFF);

      // ── Rare ──────────────────────────────────────────────────────
      case 'desert_dunes':
        sky([0x2A1840, 0x8A4A3A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(70);
        moon(const Offset(560, 150), 52, 0xFFE2B0);
        for (var k = 0; k < 3; k++) {
          hill(430 + k * 90, 46, k * 2.1, [0x7A3F2A, 0x5A2C1E, 0x3A1B14][k]);
        }
      case 'bamboo_grove':
        sky([0x0B2318, 0x16402A]);
        for (var i = 0; i < 15; i++) {
          final x = i * 52.0 + next(24);
          final w = 10 + next(14);
          final shade = [0x2F6B34, 0x3F8A40, 0x24502A][i % 3];
          c.drawRect(Rect.fromLTWH(x, 0, w, side), fill(hex(shade, 0.6)));
          for (var y = next(90); y < side; y += 110) {
            c.drawRect(Rect.fromLTWH(x - 3, y, w + 6, 6), fill(hex(0x9ED36A, 0.45)));
            leaf(Offset(x + w, y), 40 + next(40), next(1.2) - 0.6, hex(0x5CAF4A, 0.4));
          }
        }
      case 'old_library':
        sky([0x24130B, 0x180C06]);
        for (var shelf = 0; shelf < 5; shelf++) {
          final y = shelf * 150.0 + 20;
          for (var x = 8.0; x < side - 20;) {
            final w = 14 + next(24);
            final h = 90 + next(36);
            final colour = [0x7A2E2E, 0x2E4F7A, 0x3F6B3A, 0x8A6A2A, 0x5A3A6B][random.nextInt(5)];
            c.drawRect(Rect.fromLTWH(x, y + 128 - h, w, h), fill(hex(colour, 0.55)));
            c.drawRect(Rect.fromLTWH(x + 3, y + 128 - h + 14, w - 6, 4), fill(hex(0xFFD86B, 0.35)));
            x += w + 4;
          }
          c.drawRect(Rect.fromLTWH(0, y + 128, side, 14), fill(hex(0x5A3418)));
        }
        glow(const Offset(360, 300), 380, 0xFFB35C, 0.16);
      case 'origami':
        sky([0x1D2146, 0x2B2F66]);
        grid(120, (at, x, y) {
          final colour = [0xFF8FB1, 0x7FE3FF, 0xFFE27A, 0xB48CFF][(x + y * 2) % 4];
          polygon([at, at + const Offset(60, 0), at + const Offset(0, 60)], hex(colour, 0.28));
          polygon([at, at + const Offset(-60, 0), at + const Offset(0, -60)], hex(colour, 0.14));
          polygon([at, at + const Offset(60, 0), at + const Offset(0, -60)], hex(colour, 0.07));
        });
      case 'coral_reef':
        sky([0x0B4A72, 0x052038], from: Alignment.topCenter, to: Alignment.bottomCenter);
        hill(620, 26, 1, 0x123049);
        for (var i = 0; i < 17; i++) {
          branch(Offset(20 + i * 43.0, side - next(30)), 70 + next(70), -math.pi / 2,
              hex([0xE8547A, 0xFF8A3D, 0xB45CD6, 0x2EC4A8][i % 4], 0.6), 4);
        }
      case 'cloud_sea':
        sky([0x1B2A63, 0x6A5A9A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(80);
        moon(const Offset(180, 160), 44, 0xFFF3D6);
        for (var k = 0; k < 4; k++) {
          clouds(450 + k * 75, [0x8A7AB8, 0x6F63A0, 0x574D88, 0x3F376B][k]);
        }

      // ── Epic ──────────────────────────────────────────────────────
      case 'rainy_window':
        sky([0x0B1226, 0x1C2C49], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 46; i++) {
          glow(Offset(next(side), 320 + next(400)), 14 + next(34), [0xFFD27A, 0xFF7AA8, 0x7ACBFF][i % 3], 0.32);
        }
        for (var i = 0; i < 130; i++) {
          c.drawCircle(anywhere(), 1.5 + next(4), fill(hex(0xCFE4FF, 0.16)));
        }
      case 'autumn_park':
        sky([0x2B1410, 0x6B3315], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 420), 340, 0xFFB347, 0.3);
        for (final x in [70.0, 250.0, 520.0, 660.0]) {
          branch(Offset(x, side), 170 + next(60), -math.pi / 2, hex(0x1E0E08), 5);
        }
        for (var i = 0; i < 190; i++) {
          leaf(Offset(next(side), next(300)), 18 + next(26), next(tau), hex([0xE8642A, 0xC9372C, 0xE8B02A][i % 3], 0.45));
        }
        hill(660, 18, 2, 0x2A120A);
      case 'lantern_sky':
        sky([0x0E0A33, 0x4A1E52], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(180);
        for (var i = 0; i < 24; i++) {
          final at = Offset(next(side), next(560));
          final w = 14 + next(24);
          glow(at, w * 2, 0xFF9A3D, 0.35);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: w, height: w * 1.25), Radius.circular(w * 0.35)),
              fill(hex(0xFFB35C, 0.65)));
        }
        ridge(640, 90, hex(0x170A24), peaks: 6);
      case 'crystal_cave':
        sky([0x071C2E, 0x1A0F3C]);
        glow(const Offset(360, 380), 380, 0x35C8FF, 0.25);
        shards(24, [0x35C8FF, 0x7C6BFF, 0x2EE6C0]);
      case 'blossom_hill':
        sky([0x2A1650, 0x9A4A78], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(540, 170), 70, 0xFFD9E8);
        hill(560, 50, 0.4, 0x4A1F52);
        hill(640, 40, 2.6, 0x2C1236);
        branch(const Offset(120, 700), 190, -1.35, hex(0x1C0A20), 5);
        for (var i = 0; i < 240; i++) {
          final at = Offset(next(360), 210 + next(220));
          petals(at, 6 + next(10), hex(i.isEven ? 0xFF9FC4 : 0xFFD1E3, 0.4), next(tau));
        }

      // ── Legendary ─────────────────────────────────────────────────
      case 'spiral_galaxy':
        sky([0x02030F, 0x0A0A28]);
        stars(420);
        glow(const Offset(360, 360), 200, 0xFFE7C2, 0.5);
        for (var arm = 0; arm < 3; arm++) {
          for (var k = 0; k < 190; k++) {
            final at = polar(const Offset(360, 360), arm * tau / 3 + k * 0.032, 20 + k * 1.7);
            glow(at + Offset(next(34) - 17, next(34) - 17), 5 + next(13), [0x7CA8FF, 0xC77DFF, 0xFF8AD0][arm], 0.3);
          }
        }
      case 'volcano':
        sky([0x120712, 0x5A1A14], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(60, 0xFFD1B0);
        glow(const Offset(360, 330), 230, 0xFF6A1F, 0.55);
        for (var i = 0; i < 12; i++) {
          glow(Offset(300 + next(120), 90 + next(230)), 50 + next(50), 0x6A4A55, 0.35);
        }
        polygon(const [Offset(0, 720), Offset(290, 340), Offset(430, 340), Offset(720, 720)], hex(0x1E0B10));
        for (final x in [320.0, 360.0, 405.0]) {
          final path = Path()
            ..moveTo(x, 342)
            ..cubicTo(x - 30, 430, x + 36, 500, x + (x - 360) * 2.4, 700);
          c.drawPath(path, line(hex(0xFF5A1F, 0.35), 16));
          c.drawPath(path, line(hex(0xFFB347, 0.7), 4));
        }
      case 'snow_village':
        sky([0x0A1440, 0x37508A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(170);
        moon(const Offset(130, 140), 46, 0xF0F6FF);
        hill(520, 50, 1.2, 0x7A96C8);
        hill(590, 34, 3.4, 0x4A6498);
        for (var i = 0; i < 7; i++) {
          house(Offset(50 + i * 104.0, 590 + (i % 3) * 22.0), 60 + next(26));
        }
        hill(680, 16, 0.5, 0x2C4272);
      case 'jellyfish':
        sky([0x0A1F55, 0x04081F], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 9; i++) {
          final at = Offset(60 + next(600), 80 + next(520));
          final r = 24 + next(44);
          final colour = [0xFF7AD0, 0x8A9BFF, 0x5CF2E0][i % 3];
          glow(at, r * 2.2, colour, 0.25);
          c.drawArc(Rect.fromCircle(center: at, radius: r), math.pi, math.pi, true, fill(hex(colour, 0.45)));
          for (var k = -3; k <= 3; k++) {
            final from = at + Offset(k * r * 0.27, 0);
            c.drawPath(
                Path()
                  ..moveTo(from.dx, from.dy)
                  ..cubicTo(from.dx + 14, from.dy + r * 0.8, from.dx - 16, from.dy + r * 1.5, from.dx + k * 3, from.dy + r * 2.3),
                line(hex(colour, 0.3), 2.5));
          }
        }
      case 'meteor_night':
        sky([0x050722, 0x2B1B5A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        mist([0x4B2F8F, 0x1B4A9A], count: 8, alpha: 0.2);
        stars(430);
        ridge(600, 120, hex(0x0B0A26), peaks: 4);
        ridge(670, 60, hex(0x05041A), peaks: 8);

      // ── Mythic ────────────────────────────────────────────────────
      case 'black_hole':
        sky([0x02020A, 0x0A0618]);
        stars(380);
        const centre = Offset(360, 330);
        glow(centre, 330, 0xFF8A2A, 0.35);
        for (var k = 0; k < 9; k++) {
          c.drawOval(Rect.fromCenter(center: centre, width: 560 - k * 40.0, height: 190 - k * 14.0),
              line(hex(k.isEven ? 0xFFB347 : 0xFF5A8A, 0.1 + k * 0.045), 9));
        }
        c.drawCircle(centre, 74, fill(hex(0x000000)));
        c.drawCircle(centre, 78, line(hex(0xFFE7B0, 0.85), 5));
      case 'dragon_temple':
        sky([0x1A0508, 0x6B1B10], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(360, 230), 150, 0xFF9A4A);
        final body = Path()..moveTo(40, 250 + 80 * math.sin(40 / 90));
        for (var x = 40.0; x <= 660; x += 10) {
          body.lineTo(x, 250 + 80 * math.sin(x / 90));
        }
        c.drawPath(body, line(hex(0x2A0A0E, 0.9), 34));
        c.drawPath(body, line(hex(0xFFC23D, 0.4), 5));
        c.drawCircle(Offset(664, 250 + 80 * math.sin(660 / 90)), 30, fill(hex(0x2A0A0E)));
        ridge(560, 110, hex(0x3A0D10), peaks: 4);
        for (final x in [90.0, 630.0]) {
          for (var k = 0; k < 4; k++) {
            c.drawRect(Rect.fromCenter(center: Offset(x, 680 - k * 60.0), width: 70 - k * 8.0, height: 44), fill(hex(0x14050A)));
            c.drawRect(Rect.fromCenter(center: Offset(x, 655 - k * 60.0), width: 120 - k * 14.0, height: 14), fill(hex(0x14050A)));
          }
        }
        c.drawRect(const Rect.fromLTWH(0, 690, side, 30), fill(hex(0x14050A)));
      case 'sky_gate':
        sky([0x1B1650, 0x7A5A8A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(200, 0xFFF3C4);
        for (var k = 0; k < 18; k += 2) {
          polygon([
            const Offset(360, 360),
            polar(const Offset(360, 360), k * tau / 18, 600),
            polar(const Offset(360, 360), (k + 0.7) * tau / 18, 600),
          ], hex(0xFFE7A0, 0.1));
        }
        glow(const Offset(360, 360), 240, 0xFFF0B3, 0.55);
        for (final r in [150.0, 120.0]) {
          c.drawArc(Rect.fromCircle(center: const Offset(360, 380), radius: r), math.pi, math.pi, false, line(hex(0xFFD86B, 0.7), 12));
          for (final x in [360 - r, 360 + r]) {
            c.drawLine(Offset(x, 380), Offset(x, 600), line(hex(0xFFD86B, 0.6), 12));
          }
        }
        for (var k = 0; k < 3; k++) {
          clouds(590 + k * 55, [0xA88AB8, 0x7A639A, 0x4F4080][k]);
        }
      case 'enchanted_forest':
        sky([0x07142A, 0x0F3A38], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 330), 300, 0x5CF2B0, 0.3);
        for (var i = 0; i < 12; i++) {
          final x = i * 66.0 + next(30);
          pine(Offset(x, 600), 240 + next(200), hex(0x0C2A2C, 0.75));
        }
        for (var i = 0; i < 9; i++) {
          mushroom(Offset(40 + i * 82.0 + next(30), 660 + next(40)), 16 + next(22), [0x7CF5FF, 0xFF7AD0, 0xC9A6FF][i % 3]);
        }
      case 'crystal_palace':
        sky([0x0C1C45, 0x2F5E8F], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(150);
        glow(const Offset(360, 420), 300, 0xBFE9FF, 0.35);
        for (var i = 0; i < 11; i++) {
          final x = 90 + i * 54.0;
          final h = 140 + 170 * math.sin((i + 0.5) / 11 * math.pi) + next(60);
          polygon([Offset(x, 640), Offset(x, 640 - h), Offset(x + 22, 640 - h - 54), Offset(x + 44, 640 - h), Offset(x + 44, 640)],
              hex(i.isEven ? 0x9FD4F5 : 0x6FA8D8, 0.45));
          c.drawLine(Offset(x + 22, 640 - h - 54), Offset(x + 22, 640), line(hex(0xFFFFFF, 0.28), 2));
        }
        hill(650, 20, 1, 0x4A78A8);
      case 'cosmic_ocean':
        sky([0x050528, 0x0B2A5A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        mist([0xC04CFD, 0x1EA7FD, 0x2EE6C0], count: 14, alpha: 0.28);
        stars(380);
        moon(const Offset(360, 250), 96, 0xD9C9FF);
        c.drawOval(Rect.fromCenter(center: const Offset(360, 250), width: 330, height: 76), line(hex(0xFFE7F5, 0.5), 7));
        for (var k = 0; k < 9; k++) {
          hill(470 + k * 30, 16, k * 1.3, k.isEven ? 0x123A72 : 0x0B2552);
          c.drawLine(Offset(300 - k * 6, 462 + k * 30), Offset(420 + k * 6, 462 + k * 30), line(hex(0xD9C9FF, 0.22), 3));
        }
      // ── Extra commons ─────────────────────────────────────────────
      case 'plain_wine':
        sky([0x3A0E22, 0x22081A]);
        glow(const Offset(360, 360), 460, 0xC0406A, 0.24);
      case 'plain_pine':
        sky([0x0C2E24, 0x071A18]);
        glow(const Offset(360, 360), 460, 0x2FA878, 0.24);
      case 'plain_slate':
        sky([0x262C3A, 0x14171F]);
        glow(const Offset(360, 360), 460, 0x8A98B8, 0.18);
      case 'polka_pink':
        sky([0x3A1238, 0x230B2C]);
        grid(90, (at, x, y) => c.drawCircle(at, 17, fill(hex(0xFF8AC0, 0.2))), stagger: true);
      case 'zigzag_teal':
        sky([0x07303A, 0x061C28]);
        for (var y = 30.0; y < side; y += 70) {
          final path = Path()..moveTo(0, y);
          for (var x = 0; x <= 12; x++) {
            path.lineTo(x * 60.0, y + (x.isEven ? 0 : 34));
          }
          c.drawPath(path, line(hex(0x3FE0D0, 0.18), 12));
        }
      case 'argyle_blue':
        sky([0x111F4A, 0x0A1230]);
        grid(120, (at, x, y) {
          polygon([at + const Offset(0, -58), at + const Offset(42, 0), at + const Offset(0, 58), at + const Offset(-42, 0)],
              hex((x + y).isEven ? 0x5A8CFF : 0x9AB8FF, 0.16));
        });
      case 'rings_violet':
        sky([0x24104A, 0x12082C]);
        for (var r = 50.0; r < 560; r += 62) {
          c.drawCircle(const Offset(0, 720), r, line(hex(0xB48CFF, 0.2), 16));
          c.drawCircle(const Offset(720, 0), r, line(hex(0x7FD0FF, 0.12), 10));
        }
      case 'confetti_night':
        sky([0x1A1240, 0x0C0A28]);
        for (var i = 0; i < 210; i++) {
          leaf(anywhere(), 10 + next(14), next(tau), hex([0xFF6FA8, 0x7FE3FF, 0xFFE27A, 0x9BFF8A][i % 4], 0.3));
        }
      case 'quiet_snow':
        sky([0x142652, 0x3A5688], from: Alignment.topCenter, to: Alignment.bottomCenter);
        hill(600, 34, 2, 0x5A78AA);
        for (var i = 0; i < 9; i++) {
          pine(Offset(30 + i * 84.0, 620 + next(30)), 120 + next(90), hex(0x142A48, 0.85));
        }
      case 'gentle_rain':
        sky([0x1A2436, 0x2C3E52], from: Alignment.topCenter, to: Alignment.bottomCenter);
        clouds(90, 0x35445E);
        sky([0x1A2436, 0x2C3E52], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var x = 60.0; x < side; x += 200) {
          clouds(40, 0x2C3A52);
        }
        hill(640, 20, 1, 0x14202E);
      case 'falling_petals':
        sky([0x3A1840, 0x6A2E5A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 60; i++) {
          petals(anywhere(), 8 + next(14), hex(0xFFB3D1, 0.25), next(tau));
        }
      case 'soft_lights':
        haze([0x1B1240, 0x2A1450], [0x7C5CFF, 0xFF6FB5, 0x35C8FF], 0xFFFFFF);

      // ── Extra earned ──────────────────────────────────────────────
      case 'lighthouse':
        sky([0x0A1640, 0x3A4A80], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(110);
        polygon(const [Offset(520, 260), Offset(0, 130), Offset(0, 330)], hex(0xFFF0B3, 0.16));
        hill(590, 24, 0.5, 0x0E2A52);
        polygon(const [Offset(495, 600), Offset(510, 270), Offset(550, 270), Offset(565, 600)], hex(0xD8E0F0, 0.7));
        glow(const Offset(530, 255), 70, 0xFFE27A, 0.8);
        hill(670, 18, 3, 0x07162E);
      case 'lavender_field':
        sky([0x241650, 0x8A5A90], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(360, 330), 80, 0xFFD0B0);
        hill(430, 30, 1, 0x3C2A68);
        for (var i = 0; i < 620; i++) {
          final at = Offset(next(side), 450 + next(270));
          c.drawLine(at, at + const Offset(0, 26), line(hex(0x4A6A4A, 0.5), 2));
          c.drawOval(Rect.fromCenter(center: at, width: 7, height: 18), fill(hex(0xB48CFF, 0.55)));
        }
      case 'red_canyon':
        sky([0x2A1038, 0x9A4A3A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(60);
        moon(const Offset(170, 170), 40, 0xFFE0B0);
        ridge(470, 130, hex(0x7A3A2A), peaks: 3);
        ridge(570, 110, hex(0x55251C), peaks: 4);
        ridge(660, 70, hex(0x32140F), peaks: 6);
      case 'penguin_ice':
        sky([0x0A2050, 0x4A80A8], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(90);
        shards(9, [0xBFE9FF, 0x8FC8F0]);
        hill(600, 20, 2, 0x5A90C0);
        hill(660, 14, 4, 0x2C5888);
      case 'paper_city':
        sky([0x2A1A5A, 0xA8607A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(550, 150), 56, 0xFFF0D0);
        for (var layer = 0; layer < 3; layer++) {
          for (var x = -20.0; x < side; x += 62) {
            final h = 90 + next(150) - layer * 20;
            c.drawRect(Rect.fromLTWH(x + layer * 18, 480 + layer * 80 - h, 54, h + 260), fill(hex([0x6A4A80, 0x4A3068, 0x2C1C48][layer])));
          }
        }
      case 'mushroom_glade':
        sky([0x0A1230, 0x24385A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(80);
        hill(600, 26, 1.4, 0x14302E);
        for (var i = 0; i < 5; i++) {
          mushroom(Offset(70 + i * 145.0, 560 - (i % 2) * 70.0), 44 + next(30), [0xFF6F8A, 0xC9A6FF, 0x7CF5FF][i % 3]);
        }
        grass(0x2F6A4A);
      case 'deep_trench':
        sky([0x07305A, 0x010812], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var k = 0; k < 5; k++) {
          polygon([Offset(90 + k * 150.0, 0), Offset(140 + k * 150.0, 0), Offset(60 + k * 150.0, 500)], hex(0x7FD0FF, 0.07));
        }
        ridge(600, 150, hex(0x04101E), peaks: 3);
        for (var i = 0; i < 40; i++) {
          glow(Offset(next(side), 300 + next(380)), 6 + next(8), 0x5CF2E0, 0.7);
        }
      case 'twin_moons':
        sky([0x140A36, 0x4A2468], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(240);
        moon(const Offset(230, 200), 90, 0xC9D8FF);
        moon(const Offset(500, 310), 40, 0xFFB0A0);
        ridge(590, 100, hex(0x1E0E36), peaks: 5);
        ridge(670, 60, hex(0x0E061E), peaks: 7);
      case 'sunken_ruins':
        sky([0x0A4868, 0x04182C], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 6; i++) {
          final x = 50 + i * 125.0;
          final h = 130 + next(200);
          c.drawRect(Rect.fromLTWH(x, 640 - h, 46, h), fill(hex(0x2A6A78, 0.7)));
          c.drawRect(Rect.fromLTWH(x - 10, 626 - h, 66, 18), fill(hex(0x3F8A90, 0.7)));
        }
        hill(630, 22, 2, 0x0C2A38);
        for (var i = 0; i < 12; i++) {
          branch(Offset(next(side), side), 40 + next(30), -math.pi / 2, hex(0x2FA878, 0.5), 3);
        }
      case 'ember_castle':
        sky([0x180610, 0x7A2418], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 520), 300, 0xFF7A2A, 0.4);
        for (final (x, w, h) in [(150.0, 80.0, 250.0), (250.0, 220.0, 170.0), (490.0, 80.0, 290.0)]) {
          c.drawRect(Rect.fromLTWH(x, 600 - h, w, h), fill(hex(0x14050A)));
          for (var k = 0.0; k < w; k += 26) {
            c.drawRect(Rect.fromLTWH(x + k, 582 - h, 16, 20), fill(hex(0x14050A)));
          }
          glow(Offset(x + w / 2, 600 - h * 0.6), 26, 0xFFC23D, 0.8);
        }
        hill(600, 30, 1, 0x14050A);
      case 'ringed_world':
        sky([0x03041A, 0x1A1448], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(380);
        moon(const Offset(360, 330), 130, 0xFFB880);
        for (var k = 0; k < 4; k++) {
          c.drawOval(Rect.fromCenter(center: const Offset(360, 330), width: 480 - k * 38.0, height: 120 - k * 11.0),
              line(hex(0xE8D8FF, 0.22 + k * 0.08), 6));
        }
        ridge(650, 80, hex(0x0A0824), peaks: 5);
      case 'world_tree':
        sky([0x0A1A3A, 0x1E5A4A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        stars(130);
        glow(const Offset(360, 260), 300, 0x9BFFB0, 0.3);
        branch(const Offset(360, 720), 220, -math.pi / 2, hex(0x14241C), 7);
        for (var i = 0; i < 420; i++) {
          final at = polar(const Offset(360, 240), next(tau), next(220));
          leaf(at, 10 + next(16), next(tau), hex([0x5AD66F, 0x2FA878, 0xC5E86C][i % 3], 0.32));
        }
        hill(670, 20, 2, 0x0C1E16);

      // ── Specials ──────────────────────────────────────────────────
      case 'sp_g_streak7':
        sky([0x2A0800, 0x7A2400], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 17; i++) {
          final x = i * 45.0;
          final h = 90 + next(190);
          polygon([Offset(x - 46, side), Offset(x + next(40) - 20, side - h), Offset(x + 46, side)], hex([0xFF6A1F, 0xFFA51F, 0xC7330F][i % 3], 0.45));
        }
        glow(const Offset(360, 720), 420, 0xFF8A2A, 0.45);
      case 'sp_g_streak30':
        sky([0x3D0A36, 0x7A1E5A], from: Alignment.topCenter, to: Alignment.bottomCenter);
        glow(const Offset(360, 330), 300, 0xFF6FB5, 0.4);
        for (var i = 0; i < 30; i++) {
          final at = anywhere();
          final r = 10 + next(22);
          final paint = fill(hex(0xFF8AC0, 0.35));
          c.drawCircle(at + Offset(-r * 0.5, 0), r * 0.6, paint);
          c.drawCircle(at + Offset(r * 0.5, 0), r * 0.6, paint);
          polygon([at + Offset(-r * 1.08, r * 0.2), at + Offset(r * 1.08, r * 0.2), at + Offset(0, r * 1.35)], hex(0xFF8AC0, 0.35));
        }
      case 'sp_g_streak14':
        pattern('sparkle', const CollectionTheme('gold', '', Color(0xFFFFC93C), Color(0xFF3A2600), Color(0xFFFFF3B8)));
      case 'sp_g_streak60':
        pattern('rays', const CollectionTheme('gold', '', Color(0xFFFFB200), Color(0xFF3D1F00), Color(0xFFFFEFA0)));
      case 'sp_g_streak180':
        pattern('scales', const CollectionTheme('gold', '', Color(0xFFFFD700), Color(0xFF2A1B00), Color(0xFFFFFBE0)));
      case 'sp_g_streak500':
        pattern('rings', const CollectionTheme('gold', '', Color(0xFFFFE066), Color(0xFF1F1400), Color(0xFFFFFFFF)));
      case 'sp_g_streak100':
        sky([0x3A2400, 0x8A5A00], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var k = 0; k < 24; k += 2) {
          polygon([const Offset(360, 360), polar(const Offset(360, 360), k * tau / 24, 600),
              polar(const Offset(360, 360), (k + 1) * tau / 24, 600)], hex(0xFFD86B, 0.16));
        }
        moon(const Offset(360, 360), 90, 0xFFE27A);
      case 'sp_g_streak365':
        sky([0x06143A, 0x1E4A80]);
        stars(260);
        for (final r in [120.0, 210.0, 300.0]) {
          c.drawCircle(const Offset(360, 360), r, line(hex(0x9FE8FF, 0.28), 4));
        }
        for (var k = 0; k < 12; k++) {
          c.drawLine(polar(const Offset(360, 360), k * tau / 12, 260), polar(const Offset(360, 360), k * tau / 12, 300), line(hex(0xE9FDFF, 0.5), 8));
        }
        c.drawLine(const Offset(360, 360), const Offset(360, 190), line(hex(0xE9FDFF, 0.4), 8));
        c.drawLine(const Offset(360, 360), const Offset(470, 420), line(hex(0xE9FDFF, 0.4), 11));
      case 'sp_g_easy100':
        sky([0x0A2A1C, 0x2A6A48], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(360, 250), 70, 0xD6FFD0);
        hill(480, 40, 1, 0x1B5A38);
        hill(570, 34, 3, 0x12422A);
        grass(0x3FA860);
      case 'sp_g_inter100':
        sky([0x071440, 0x14307A]);
        stars(150);
        for (var i = 0; i < 7; i++) {
          var at = Offset(60 + i * 105.0, 0);
          final path = Path()..moveTo(at.dx, at.dy);
          while (at.dy < side) {
            at += Offset(next(90) - 45, 60 + next(60));
            path.lineTo(at.dx, at.dy);
          }
          c.drawPath(path, line(hex(0x3E8BFF, 0.2), 10));
          c.drawPath(path, line(hex(0xCDE4FF, 0.35), 2));
        }
      case 'sp_g_hard50':
        sky([0x2A3040, 0x10131C]);
        grid(96, (at, x, y) {
          c.drawRect(Rect.fromCenter(center: at, width: 88, height: 88), fill(hex(0x8F9BB8, (x + y).isEven ? 0.16 : 0.08)));
          for (final d in [const Offset(-32, -32), const Offset(32, -32), const Offset(-32, 32), const Offset(32, 32)]) {
            c.drawCircle(at + d, 5, fill(hex(0xE6EBF5, 0.3)));
          }
        });
      case 'sp_g_expert50':
        sky([0x1B0A38, 0x3E1285]);
        stars(200);
        for (final r in [140.0, 230.0, 310.0]) {
          c.drawCircle(const Offset(360, 360), r, line(hex(0xB07CFF, 0.35), 3));
        }
        for (var k = 0; k < 6; k++) {
          c.drawLine(polar(const Offset(360, 360), k * tau / 6, 230), polar(const Offset(360, 360), (k + 2) * tau / 6, 230), line(hex(0xE8CCFF, 0.35), 3));
        }
        glow(const Offset(360, 360), 170, 0x9B4DFF, 0.4);
      case 'sp_g_evil25':
        sky([0x14020A, 0x5E0614], from: Alignment.topCenter, to: Alignment.bottomCenter);
        moon(const Offset(360, 230), 110, 0xE5384F);
        shards(20, [0x7A0A1C, 0x3A040E]);
        ridge(630, 90, hex(0x12020A), peaks: 7);
      case 'sp_g_mythic10':
        sky([0x0A0220, 0x2A0A58]);
        mist([0xD457FF, 0x3E8BFF, 0xFF6FB5], count: 14, alpha: 0.28);
        stars(420);
        for (var k = 0; k < 10; k++) {
          polygon([polar(const Offset(360, 360), k * tau / 10 - 0.12, 90), polar(const Offset(360, 360), k * tau / 10, 300),
              polar(const Offset(360, 360), k * tau / 10 + 0.12, 90)], hex(0xE8A8FF, 0.18));
        }
        glow(const Offset(360, 360), 180, 0xFFE6FA, 0.45);
      case 'sp_g_wins500':
        sky([0x032A2A, 0x0A5A52], from: Alignment.topCenter, to: Alignment.bottomCenter);
        for (var i = 0; i < 90; i++) {
          leaf(anywhere(), 10 + next(16), next(tau), hex([0xFFD86B, 0x7FFFE0, 0xFFFFFF][i % 3], 0.28));
        }
        polygon(const [Offset(270, 300), Offset(450, 300), Offset(410, 470), Offset(310, 470)], hex(0xFFD86B, 0.4));
        c.drawRect(const Rect.fromLTWH(335, 466, 50, 80), fill(hex(0xFFD86B, 0.4)));
        c.drawRect(const Rect.fromLTWH(290, 540, 140, 34), fill(hex(0xFFD86B, 0.45)));
        for (final x in [262.0, 458.0]) {
          c.drawCircle(Offset(x, 350), 42, line(hex(0xFFD86B, 0.38), 12));
        }
      case 'sp_g_perfect100':
        sky([0x1A1440, 0x4A3A78]);
        stars(160);
        glow(const Offset(360, 360), 330, 0xFFF0C0, 0.3);
        polygon(const [Offset(230, 270), Offset(490, 270), Offset(580, 360), Offset(360, 600), Offset(140, 360)], hex(0xBFE9FF, 0.28));
        for (final x in [230.0, 300.0, 420.0, 490.0]) {
          c.drawLine(Offset(x, 270), const Offset(360, 600), line(hex(0xFFFFFF, 0.3), 3));
        }
        c.drawLine(const Offset(140, 360), const Offset(580, 360), line(hex(0xFFFFFF, 0.3), 3));
      default:
        throw StateError('No drawing for $id');
    }
    // A gentle shade towards the edges keeps the middle calm.
    const area = Rect.fromLTWH(0, 0, side, side);
    c.drawRect(area, Paint()..shader = RadialGradient(radius: 0.85, colors: [hex(0, 0), hex(0, 0.34)]).createShader(area));
  }
}
