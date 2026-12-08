import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<(Rect, Rect)> open(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: CustomizationScreen())));
    await tester.pump(const Duration(seconds: 1));
    final preview = tester.getRect(find.byKey(const ValueKey('avatar-preview')));
    final tabs = tester.getRect(find.text('Tablero'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    return (preview, tabs);
  }

  testWidgets('upright tablet: preview on top, the pieces use the whole width', (tester) async {
    final (preview, tabs) = await open(tester, const Size(711, 1138));
    expect(preview.bottom, lessThanOrEqualTo(tabs.top));
    expect(preview.width, greaterThan(600));
  });

  testWidgets('sideways tablet: preview stays at the side', (tester) async {
    final (preview, tabs) = await open(tester, const Size(1138, 711));
    expect(preview.right, lessThan(tabs.left));
  });
}
