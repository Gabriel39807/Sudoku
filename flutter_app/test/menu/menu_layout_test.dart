import 'package:flutter/material.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/features/menu/presentation/widgets/sunburst.dart';
import 'package:flutter_app/features/menu/presentation/widgets/wheel_menu_button.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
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
      final title = tester.getCenter(find.text('SUDOKU'));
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
