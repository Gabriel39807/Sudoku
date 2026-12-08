import 'package:flutter/material.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_app/features/settings/application/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Locale? locale, {required ValueChanged<AppLocalizations> onText}) => MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: supportedLocales,
      home: Builder(builder: (context) {
        onText(context.l10n);
        return const SizedBox();
      }),
    );

void main() {
  currentTexts();
  testWidgets('without delegates the game still speaks Spanish (plain test apps)', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      l10n = context.l10n;
      return const SizedBox();
    })));
    expect(l10n.localeName, 'es');
    expect(l10n.settingsLanguageTitle, 'IDIOMA');
  });

  for (final (code, title) in [('es', 'IDIOMA'), ('en', 'LANGUAGE'), ('pt', 'IDIOMA')]) {
    testWidgets('speaks $code when asked', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(_app(Locale(code), onText: (value) => l10n = value));
      await tester.pump();
      expect(l10n.localeName, code);
      expect(l10n.settingsLanguageTitle, title);
    });
  }

  group('which language a phone gets', () {
    Locale pick(Locale? device) => resolveLocale(device, supportedLocales);

    test('its own language when we have it, whatever the region', () {
      expect(pick(const Locale('es', 'MX')), const Locale('es'));
      expect(pick(const Locale('en', 'US')), const Locale('en'));
      expect(pick(const Locale('pt', 'BR')), const Locale('pt'));
      expect(pick(const Locale('pt', 'PT')), const Locale('pt'));
    });

    test('English for everything else, and when the phone says nothing', () {
      expect(pick(const Locale('fr', 'FR')), const Locale('en'));
      expect(pick(const Locale('ja')), const Locale('en'));
      expect(pick(null), const Locale('en'));
    });
  });

  group('the chosen language', () {
    Future<ProviderContainer> open([Map<String, Object> saved = const {}]) async {
      SharedPreferences.setMockInitialValues(saved);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(localeProvider.notifier).ready;
      return container;
    }

    test('starts on automatic', () async {
      final container = await open();
      expect(container.read(localeProvider), isNull);
    });

    test('is remembered', () async {
      final container = await open();
      await container.read(localeProvider.notifier).choose(const Locale('pt'));
      expect(container.read(localeProvider), const Locale('pt'));
      expect((await SharedPreferences.getInstance()).getString('app_language'), 'pt');

      final again = await open({'app_language': 'pt'});
      expect(again.read(localeProvider), const Locale('pt'));
    });

    test('going back to automatic forgets the choice', () async {
      final container = await open({'app_language': 'en'});
      await container.read(localeProvider.notifier).choose(null);
      expect(container.read(localeProvider), isNull);
      expect((await SharedPreferences.getInstance()).getString('app_language'), isNull);
    });

    test('a saved language we no longer ship is ignored', () async {
      final container = await open({'app_language': 'xx'});
      expect(container.read(localeProvider), isNull);
    });
  });
}

void currentTexts() {
  testWidgets('code outside widgets reads the language the app loaded', (tester) async {
    await tester.pumpWidget(_app(const Locale('en'), onText: (_) {}));
    await tester.pump();
    expect(currentL10n.settingsLanguageTitle, 'LANGUAGE');
    await tester.pumpWidget(_app(const Locale('pt'), onText: (_) {}));
    await tester.pump();
    expect(currentL10n.localeName, 'pt');
  });
}
