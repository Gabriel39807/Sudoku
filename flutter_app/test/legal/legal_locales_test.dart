import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_app/features/legal/domain/legal_documents.dart';
import 'package:flutter_app/features/legal/domain/legal_info.dart';
import 'package:flutter_app/features/legal/domain/prize_odds.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// The legal texts are read in the language of the player, with the laws of the
/// places where the game is played named in each of them. They describe what the
/// app does, so they must say the same thing in every language.
void main() {
  tearDown(() => currentL10n = lookupAppLocalizations(const Locale('es')));

  final documents = <String, LegalDocument Function()>{
    'politica-de-privacidad': () => privacyPolicy,
    'terminos-de-uso': () => termsOfUse,
    'compras-y-reembolsos': () => purchasesPolicy,
    'anuncios': () => adsPolicy,
  };

  for (final code in ['es', 'en', 'pt']) {
    group(code, () {
      setUp(() => currentL10n = lookupAppLocalizations(Locale(code)));

      test('every document has the same sections as the Spanish one and no blank is left', () {
        for (final MapEntry(key: name, value: read) in documents.entries) {
          currentL10n = lookupAppLocalizations(const Locale('es'));
          final spanish = read().sections.length;
          currentL10n = lookupAppLocalizations(Locale(code));
          final document = read();
          expect(document.sections, hasLength(spanish), reason: name);
          final text = document.toMarkdown();
          expect(RegExp(r'\{(appName|responsible|contact|country|minAge|date)\}').hasMatch(text), isFalse, reason: name);
          expect(text, contains(LegalInfo.appName), reason: name);
        }
      });

      test('the privacy policy names the laws of the main markets', () {
        final text = privacyPolicy.toMarkdown();
        for (final needed in ['1581', 'LGPD', '13.709', '25.326', '29733', '19.628', 'COPPA']) {
          expect(text.replaceAll(',', '.'), contains(needed), reason: needed);
        }
        expect(text, contains('13'));
      });

      test('the effective date is written in the language', () {
        final date = LegalInfo.effectiveText;
        expect(date, contains('2026'));
        if (code != 'es') expect(date, isNot(contains('diciembre')));
      });
    });
  }

  test('the wheel odds speak the language of the player', () {
    currentL10n = lookupAppLocalizations(const Locale('en'));
    expect(wheelOdds().first.prize, '5 Tokens');
    expect(chestOdds().map((c) => c.chest), contains('Boss chest'));
  });

  test('the web copies of every language say the same as the app', () {
    for (final code in ['en', 'pt']) {
      currentL10n = lookupAppLocalizations(Locale(code));
      for (final MapEntry(key: name, value: read) in documents.entries) {
        final file = File('docs/legal/$code/$name.md');
        if (Platform.environment['UPDATE_LEGAL'] == '1') {
          file.parent.createSync(recursive: true);
          file.writeAsStringSync(read().toMarkdown());
        }
        expect(file.existsSync(), isTrue, reason: 'run with UPDATE_LEGAL=1');
        expect(file.readAsStringSync().replaceAll('\r\n', '\n'), read().toMarkdown(), reason: '$code/$name');
      }
    }
  });
}
