import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A screen must never carry its own words: every text a player reads comes
/// from `lib/l10n` (or from a catalog translated by `tr`). This is the guard
/// that stops a new hard-coded text from reaching players in one language only.
///
/// What counts as text: a literal given to a widget that shows words (`Text`,
/// `CandyBanner`) or to the parameters whose job is to hold words (`label`,
/// `title`, `subtitle`, `hintText`, `tooltip`, `semanticsLabel`). A literal with
/// no word of three letters — "x3", "/", "$a / $b" — is a number or a symbol.
final _holders = RegExp(
  r"""(?:\b(?:Text|CandyBanner|SelectableText)\(\s*|\b(?:label|title|subtitle|hintText|tooltip|semanticsLabel|detail|text)\s*:\s*)(?:'((?:[^'\\\n]|\\.)*)'|"((?:[^"\\\n]|\\.)*)")""",
);

final _word = RegExp(r'[A-Za-zÁÉÍÓÚÑáéíóúñ]{3,}');

/// Words that are not language: file names, font names, ids, debug output.
bool _isRealText(String literal) {
  // An interpolation may hold quotes of its own, which cut the literal short.
  final withoutBlanks = literal.replaceAll(RegExp(r'\$\{[^}]*(\}|$)|\$\w+'), '');
  if (!_word.hasMatch(withoutBlanks)) return false;
  if (RegExp(r'^[a-z0-9_\-./:]+$').hasMatch(literal)) return false; // ids and paths
  if (literal.startsWith('[')) return false; // debug logs
  return true;
}

Iterable<File> _screens() sync* {
  const roots = ['lib/features', 'lib/shared', 'lib/ui', 'lib/app'];
  for (final root in roots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      final isScreen = path.contains('/presentation/') || path.startsWith('lib/shared/') || path.startsWith('lib/ui/');
      // The legal documents are long texts with their own translation plan.
      if (!isScreen || path.contains('/legal/')) continue;
      yield entity;
    }
  }
}

void main() {
  test('no screen has words of its own', () {
    final offenders = <String>[];
    for (final file in _screens()) {
      final source = file.readAsStringSync();
      final lines = source.split('\n');
      for (final match in _holders.allMatches(source)) {
        final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
        if (lines[line - 1].trimLeft().startsWith('//')) continue;
        final literal = match.group(1) ?? match.group(2) ?? '';
        if (_isRealText(literal)) offenders.add('${file.path}:$line  "$literal"');
      }
    }
    expect(offenders, isEmpty, reason: 'Move these texts to lib/l10n/app_es.arb (and en, pt):\n${offenders.join('\n')}');
  });
}
