import '../l10n.dart';
import 'catalog_en.dart';
import 'catalog_pt.dart';

/// Names and descriptions that live in data tables (cosmetics, achievements,
/// missions, lessons…) are written once, in Spanish — the template language —
/// and translated here, by their Spanish text.
///
/// Why not one ARB key each? Because the tables hold hundreds of entries, they
/// are built without a `BuildContext` and they are data, not screens. A table
/// per language keeps them in one place, and `test/l10n/catalog_test.dart`
/// fails the build if a text in the data has no translation.
///
/// A text that is missing falls back to Spanish rather than showing a blank.
String tr(String es) {
  switch (currentL10n.localeName) {
    case 'en':
      return catalogEn[es] ?? _composed(es, catalogEn, tailFirst: true) ?? es;
    case 'pt':
      return catalogPt[es] ?? _composed(es, catalogPt, tailFirst: false) ?? es;
    default:
      return es;
  }
}

/// The endings that turn one design into a whole family: "Michi" becomes
/// "Michi de Fresa", "Michi Azul Mora"… Each ending is translated once, so the
/// hundreds of family members do not each need a line.
const catalogTails = [
  'de Fresa', 'de Uva', 'Azul Mora', 'de Chicle', 'de Coco', 'de Cacao', 'de Cereza', 'de Kiwi',
  'de la Selva', 'del Desierto', 'del Glaciar', 'de la Galaxia', 'de la Aurora', 'del Crepúsculo',
  'de Rubí', 'de Perla', 'de Algodón', 'de Menta', 'de Mango', 'de Neón', 'de Limón', 'de Medianoche',
  'del Volcán', 'del Océano',
];

/// "Michi de Fresa" → English puts the ending first ("Strawberry Kitty"), Portuguese
/// after ("Gatinho de Morango"). Null when the text is not a family member whose
/// two halves are both known.
String? _composed(String es, Map<String, String> dictionary, {required bool tailFirst}) {
  for (final tail in catalogTails) {
    if (!es.endsWith(' $tail')) continue;
    final head = dictionary[es.substring(0, es.length - tail.length - 1)];
    final ending = dictionary[tail];
    if (head == null || ending == null) return null;
    return tailFirst ? '$ending $head' : '$head $ending';
  }
  return null;
}

/// [tr] for a text with blanks written as `{name}` — e.g. `Gana {target} en Fácil`.
/// The template is what gets translated; the values are put in afterwards.
String trf(String es, Map<String, Object?> values) {
  var text = tr(es);
  values.forEach((key, value) => text = text.replaceAll('{$key}', '$value'));
  return text;
}
