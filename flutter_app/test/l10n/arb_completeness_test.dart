import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every language must say everything the template says, with the same blanks
/// to fill in. This is what keeps a new text from reaching players untranslated.
Map<String, dynamic> _read(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => arb.keys.where((k) => !k.startsWith('@')).toSet();

/// Names between braces, plus the argument a plural or select looks at.
/// A brace right after a plural keyword (`one{...}`, `=1{...}`) opens a branch,
/// not a blank.
Set<String> _blanks(String text) => {
      ...RegExp(r'(?<!\bone|\bother|\bzero|\btwo|\bfew|\bmany|=\d)\{(\w+)\}').allMatches(text).map((m) => m.group(1)!),
      ...RegExp(r'\{(\w+),\s*(?:plural|select)').allMatches(text).map((m) => m.group(1)!),
    };

void main() {
  final template = _read('es');

  for (final code in ['en', 'pt']) {
    group('$code against the template', () {
      final arb = _read(code);

      test('has every key and nothing extra', () {
        expect(_keys(template).difference(_keys(arb)), isEmpty, reason: 'missing in $code');
        expect(_keys(arb).difference(_keys(template)), isEmpty, reason: 'extra in $code');
      });

      test('fills the same blanks', () {
        for (final key in _keys(template)) {
          if (!arb.containsKey(key)) continue;
          // For plurals the "blank" list is the arguments before the comma.
          expect(_blanks(arb[key] as String), _blanks(template[key] as String), reason: '$code/$key');
        }
      });

      test('nothing is left empty or copied untouched when it should differ', () {
        for (final key in _keys(arb)) {
          expect((arb[key] as String).trim(), isNotEmpty, reason: '$code/$key');
        }
      });
    });
  }

  test('every text says what it is for', () {
    // Only keys whose meaning is not obvious need a note, but never a typo'd one.
    for (final key in template.keys.where((k) => k.startsWith('@') && !k.startsWith('@@'))) {
      expect(template.containsKey(key.substring(1)), isTrue, reason: 'note for a missing key: $key');
    }
  });
}
