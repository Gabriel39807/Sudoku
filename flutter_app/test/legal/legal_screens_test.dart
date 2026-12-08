import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/app/router/router.dart';
import 'package:flutter_app/features/legal/application/font_licenses.dart';
import 'package:flutter_app/features/legal/presentation/legal_screens.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings lead to every legal screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1138, 711);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> wait() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 600));
      }
    }

    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: goRouter)));
    for (final (tile, banner) in [
      ('Política de privacidad', 'PRIVACIDAD'),
      ('Términos de uso', 'TÉRMINOS'),
      ('Probabilidades', 'PROBABILIDADES'),
      ('Compras y reembolsos', 'COMPRAS'),
      ('Anuncios', 'ANUNCIOS'),
    ]) {
      goRouter.go('/settings');
      await wait();
      await tester.ensureVisible(find.text(tile));
      await wait();
      await tester.tap(find.text(tile));
      await wait();
      expect(find.widgetWithText(CandyBanner, banner), findsOneWidget, reason: tile);
    }

    goRouter.go('/settings');
    await wait();
    await tester.ensureVisible(find.text('Licencias'));
    await wait();
    await tester.tap(find.text('Licencias'));
    await wait();
    expect(find.widgetWithText(CandyBanner, 'LICENCIAS'), findsOneWidget);
    // Our own candy screen, not Material's plain license page.
    expect(find.byType(LicensePage), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('each license opens in the same style', (tester) async {
    LicenseRegistry.addLicense(() => Stream.value(const LicenseEntryWithLineBreaks(['paquete_de_prueba'], 'Texto de prueba')));
    await tester.pumpWidget(const MaterialApp(home: LicensesScreen()));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.scrollUntilVisible(find.text('paquete_de_prueba'), 300);
    await tester.tap(find.text('paquete_de_prueba'));
    await tester.pumpAndSettle();
    expect(find.text('Texto de prueba'), findsOneWidget);
    expect(find.byType(CandyPanel), findsWidgets);
  });

  test('the bundled fonts ship their license', () async {
    registerFontLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    for (final font in ['Baloo2', 'Fredoka']) {
      final entry = entries.where((e) => e.packages.contains(font));
      expect(entry, hasLength(1), reason: font);
      final text = entry.single.paragraphs.map((p) => p.text).join(' ');
      expect(text, contains('SIL OPEN FONT LICENSE'));
      expect(text, contains('Copyright'));
    }
  });
}
