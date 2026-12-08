import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The Spanish of the game is neutral ("tú"), which is what every Spanish-speaking
/// market understands; the "vos" forms of the region where it was first written
/// ("Tocá", "podés") must not come back.
final _voseo = RegExp(
  r'(?<![\wÁÉÍÓÚáéíóúñ])(Abrí|Acumulá|Aprendé|[Bb]uscá|Colocá|Completá|Comprá|Conseguí|Derrotá|Guardá|JUGÁ|Reintentá|[Ss]eguí|Tenés|Tocá|abandonás|entendés|perdés|[Pp]odés|vos|sos)(?![\wÁÉÍÓÚáéíóúñ])',
);

void main() {
  test('the Spanish texts address the player as "tú"', () {
    final offenders = <String>[];
    final files = [
      File('lib/l10n/app_es.arb'),
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart') && !entity.path.contains('app_localizations')) entity,
    ];
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        // Comments are for the team; only the texts the player reads matter.
        if (lines[i].trimLeft().startsWith('//')) continue;
        final match = _voseo.firstMatch(lines[i]);
        if (match != null) offenders.add('${file.path}:${i + 1}  ${match.group(0)}');
      }
    }
    expect(offenders, isEmpty, reason: 'Use "tú" forms:\n${offenders.join('\n')}');
  });
}
