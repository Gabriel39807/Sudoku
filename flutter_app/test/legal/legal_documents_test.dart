import 'dart:io';

import 'package:flutter_app/features/legal/domain/legal_documents.dart';
import 'package:flutter_app/features/legal/domain/legal_info.dart';
import 'package:flutter_app/features/legal/domain/prize_odds.dart';
import 'package:flutter_test/flutter_test.dart';

String all(LegalDocument document) => document.toMarkdown();

void main() {
  test('the privacy policy says what Google Play and Colombian law ask for', () {
    final text = all(privacyPolicy);
    for (final needed in [
      LegalInfo.responsible,
      LegalInfo.contact,
      'Colombia',
      'time.google.com',
      'copia de seguridad',
      'desinstal',
      'Ley 1581 de 2012',
      'Superintendencia de Industria y Comercio',
      '10 días hábiles',
      '15 días hábiles',
      '13 años',
      'anuncios',
      'notificaciones',
      'se programan en tu dispositivo',
      'reiniciar el teléfono',
    ]) {
      expect(text, contains(needed), reason: needed);
    }
  });

  test('the terms cover virtual currency, chance prizes and consumer law', () {
    final text = all(termsOfUse);
    for (final needed in [
      'no tienen valor en dinero',
      'al azar',
      'Probabilidades',
      '13 años',
      'Ley 1480 de 2011',
      LegalInfo.contact,
    ]) {
      expect(text, contains(needed), reason: needed);
    }
  });

  test('purchases are explained before anything is sold', () {
    final text = all(purchasesPolicy);
    for (final needed in [
      'Hoy no se vende nada',
      'Google Play',
      'no tienen valor en dinero',
      'retracto',
      '5 días hábiles',
      'reversión del pago',
      'artículo 47',
      'artículo 51',
      'Probabilidades',
      'menor de edad',
      LegalInfo.contact,
    ]) {
      expect(text, contains(needed), reason: needed);
    }
  });

  test('ads are explained before any is shown', () {
    final text = all(adsPolicy);
    for (final needed in ['Hoy el juego no muestra anuncios', 'opcional', 'AdMob', 'identificador de publicidad', 'consentimiento', LegalInfo.contact]) {
      expect(text, contains(needed), reason: needed);
    }
  });

  test('data nobody has given yet is visibly pending, never invented', () {
    if (LegalInfo.developerName == null) {
      expect(LegalInfo.missing, contains('nombre del responsable'));
      expect(all(privacyPolicy), contains('PENDIENTE'));
    }
    if (LegalInfo.contactEmail == null) {
      expect(LegalInfo.missing, contains('correo de contacto'));
    }
  });

  test('the app only talks to the servers the policy names', () {
    final sources = Directory('lib').listSync(recursive: true).whereType<File>();
    for (final file in sources.where((f) => f.path.endsWith('.dart'))) {
      final code = file.readAsStringSync();
      for (final banned in ['package:google_fonts', 'package:http/', 'HttpClient(', 'firebase']) {
        expect(code.contains(banned), isFalse, reason: '${file.path} uses $banned');
      }
    }
  });

  test('the version shown is the one that ships', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: ${LegalInfo.version}+'));
  });

  test('the copies to publish on the web say the same as the app', () {
    for (final (name, document) in [
      ('politica-de-privacidad', privacyPolicy),
      ('terminos-de-uso', termsOfUse),
      ('compras-y-reembolsos', purchasesPolicy),
      ('anuncios', adsPolicy),
    ]) {
      final file = File('docs/legal/$name.md');
      if (Platform.environment['UPDATE_LEGAL'] == '1') {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(document.toMarkdown());
      }
      expect(file.existsSync(), isTrue, reason: 'run with UPDATE_LEGAL=1');
      expect(file.readAsStringSync().replaceAll('\r\n', '\n'), document.toMarkdown(),
          reason: 'run with UPDATE_LEGAL=1');
    }
  });

  test('the wheel odds come from the real prize table', () {
    final odds = wheelOdds();
    expect(odds, hasLength(17));
    expect(odds.first.prize, '5 Fichas');
    expect(odds.first.percent, closeTo(14 / 121 * 100, 0.001));
    expect(odds.fold<double>(0, (sum, o) => sum + o.percent), closeTo(100, 0.001));
  });

  test('every chest with a cosmetic chance publishes it', () {
    final chests = chestOdds();
    expect(chests.map((c) => c.chance), [15, 35, 100]);
    for (final chest in chests) {
      expect(chest.rarities.fold<double>(0, (sum, r) => sum + r.percent), closeTo(100, 0.001));
    }
  });
}
