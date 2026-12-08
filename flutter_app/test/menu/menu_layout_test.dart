import 'package:flutter/material.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/features/menu/presentation/widgets/sunburst.dart';
import 'package:flutter_app/features/menu/presentation/widgets/wheel_menu_button.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWheel extends WheelNotifier {
  _FakeWheel(this.free);
  final bool free;

  @override
  WheelState build() => WheelState(status: WheelStatus.ready, hasFreeSpin: free);
}

Future<void> _open(WidgetTester tester, Size size, {bool free = false}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_progress': '{"hasSeenIntro":true,"tutorialCompleted":true}',
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [wheelProvider.overrideWith(() => _FakeWheel(free))],
    child: const MaterialApp(home: MenuScreen()),
  ));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  for (final size in [
    const Size(1138, 711),
    const Size(711, 1138),
    const Size(360, 740),
    const Size(740, 360),
  ]) {
    testWidgets('shortcuts are spread: a top arc and two sides on ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      await _open(tester, size);
      Offset at(String label) => tester.getCenter(find.text(label));
      final title = tester.getCenter(find.text('SUGARDOKU'));
      for (final label in ['Misiones', 'Logros', 'Mundos', 'Academia', 'Datos']) {
        expect(at(label).dy, lessThan(title.dy), reason: label);
      }
      for (final label in ['TIENDA', 'Estilo']) {
        expect(at(label).dx, lessThan(size.width * 0.3), reason: label);
      }
      expect(at('Perfil').dx, greaterThan(size.width * 0.7));
      final wheel = tester.getCenter(find.byType(WheelMenuButton));
      expect(wheel.dx, greaterThan(size.width * 0.7));
      // Shop and roulette are the stars of the screen.
      expect(find.byType(Sunburst), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  testWidgets('the whole name fits a narrow phone, with the genre under it', (tester) async {
    await _open(tester, const Size(360, 740));
    final name = tester.getRect(find.text('SUGARDOKU'));
    expect(name.left, greaterThanOrEqualTo(0));
    expect(name.right, lessThanOrEqualTo(360));
    expect(tester.getCenter(find.text('SUDOKU DULCE')).dy, greaterThan(name.center.dy));
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  // The arc sits a little under the header, neither glued to it nor pushing the name down.
  for (final (name, size, arcTop, titleY) in [
    ('sideways', const Size(1138, 711), (82.0, 96.0), 225.0),
    ('upright', const Size(711, 1138), (102.0, 115.0), 320.0),
  ]) {
    testWidgets('$name: the top buttons and the name use the space', (tester) async {
      await _open(tester, size);
      final top = tester.getRect(find.byTooltip('Misiones')).top;
      expect(top, greaterThan(arcTop.$1));
      expect(top, lessThan(arcTop.$2));
      expect(tester.getCenter(find.text('SUGARDOKU')).dy, lessThan(titleY));
      // The name keeps its distance from the lowest button of the arc.
      final lowest = tester.getRect(find.text('Mundos')).bottom;
      expect(tester.getCenter(find.text('SUGARDOKU')).dy - lowest, greaterThan(24));
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  testWidgets('upright: the buttons spread down the spare room', (tester) async {
    await _open(tester, const Size(711, 1138));
    expect(tester.getCenter(find.text('TROFEOS')).dy, greaterThan(840));
    final name = tester.getCenter(find.text('SUDOKU DULCE')).dy;
    expect(tester.getTopLeft(find.text('CONTINUAR')).dy - name, greaterThan(75));
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  for (final size in [
    const Size(1138, 711),
    const Size(711, 1138),
    const Size(360, 740),
    const Size(740, 360),
  ]) {
    testWidgets('Gomi rests by the name and covers no shortcut on ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      await _open(tester, size);
      expect(tester.widget<CandyKitty>(find.byType(CandyKitty)).mood, KittyMood.idle);
      final kitty = tester.getRect(find.byType(CandyKitty));
      expect(kitty.left, greaterThanOrEqualTo(0));
      expect(kitty.right, lessThanOrEqualTo(size.width));
      expect(kitty.bottom, lessThanOrEqualTo(size.height));
      for (final tip in ['Misiones', 'Logros', 'Mundos', 'Academia', 'Datos', 'Estilo', 'Perfil', 'TIENDA']) {
        expect(kitty.overlaps(tester.getRect(find.text(tip))), isFalse, reason: tip);
      }
      expect(kitty.overlaps(tester.getRect(find.byType(WheelMenuButton))), isFalse);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  testWidgets('sideways: the last card keeps away from the bottom edge', (tester) async {
    await _open(tester, const Size(1138, 711));
    expect(tester.getRect(find.text('0 / 31')).bottom, lessThan(711 - 30));
    await _close(tester);
  });

  testWidgets('with a free spin the wheel button jumps and says so', (tester) async {
    await _open(tester, const Size(1138, 711), free: true);
    expect(find.text('¡GRATIS!'), findsOneWidget);

    final seen = <double>{};
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 110));
      seen.add(tester.getCenter(find.byKey(const ValueKey('wheel-disc'))).dy);
    }
    expect(seen.length, greaterThan(2));
    await _close(tester);
  });

  testWidgets('without a free spin it stays still', (tester) async {
    await _open(tester, const Size(1138, 711));
    expect(find.text('¡GRATIS!'), findsNothing);
    final disc = find.byKey(const ValueKey('wheel-disc'));
    final before = tester.getCenter(disc);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getCenter(disc), before);
    await _close(tester);
  });
}
