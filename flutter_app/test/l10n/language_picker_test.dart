import 'package:flutter/material.dart';
import 'package:flutter_app/features/settings/application/locale_provider.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _open(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  // A phone set to Spanish.
  tester.platformDispatcher.localesTestValue = const [Locale('es')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: Consumer(builder: (context, ref, _) {
      return MaterialApp(
        locale: ref.watch(localeProvider),
        supportedLocales: supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: const SettingsScreen(),
      );
    }),
  ));
  await tester.pump(const Duration(seconds: 1));
  return container;
}

void main() {
  testWidgets('settings offer every language, each written in itself', (tester) async {
    await _open(tester);
    expect(find.text('IDIOMA'), findsOneWidget);
    for (final name in ['Automático', 'Español', 'English', 'Português (Brasil)']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('choosing one changes the language of the screen at once', (tester) async {
    final container = await _open(tester);
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(localeProvider), const Locale('en'));
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('Automatic'), findsOneWidget);

    await tester.tap(find.text('Automatic'));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(localeProvider), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
