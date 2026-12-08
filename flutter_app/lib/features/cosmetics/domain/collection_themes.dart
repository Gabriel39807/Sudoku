import 'package:flutter/painting.dart';
import '../../../l10n/catalog/catalog.dart';

/// The colours of a collection. [main] is the bright one, [dark] the deep one.
class CollectionTheme {
  final String id;

  /// Goes after the name of a piece: "Michi de Fresa".
  final String _phrase;
  String get phrase => tr(_phrase);
  final Color main;
  final Color dark;
  final Color accent;

  const CollectionTheme(this.id, String phrase, this.main, this.dark, this.accent) : _phrase = phrase;
}

const collectionThemes = <CollectionTheme>[
  CollectionTheme('fresa', 'de Fresa', Color(0xFFFF4D6D), Color(0xFF4A0A1E), Color(0xFFFFB3C1)),
  CollectionTheme('menta', 'de Menta', Color(0xFF2FD6A0), Color(0xFF06352A), Color(0xFFC9FFE8)),
  CollectionTheme('mango', 'de Mango', Color(0xFFFF9F1C), Color(0xFF432200), Color(0xFFFFE29A)),
  CollectionTheme('uva', 'de Uva', Color(0xFF8E4DFF), Color(0xFF1F0A45), Color(0xFFD9C2FF)),
  CollectionTheme('limon', 'de Limón', Color(0xFFD4E300), Color(0xFF2E3300), Color(0xFFFBFF9E)),
  CollectionTheme('mora', 'Azul Mora', Color(0xFF3A6BFF), Color(0xFF081545), Color(0xFFB6CBFF)),
  CollectionTheme('chicle', 'de Chicle', Color(0xFFFF66C4), Color(0xFF45093A), Color(0xFFFFC9EC)),
  CollectionTheme('coco', 'de Coco', Color(0xFFE8D9C0), Color(0xFF3A2A1A), Color(0xFFFFF8EC)),
  CollectionTheme('cacao', 'de Cacao', Color(0xFFB5703C), Color(0xFF2B1305), Color(0xFFF2C9A0)),
  CollectionTheme('cereza', 'de Cereza', Color(0xFFE0143C), Color(0xFF35030F), Color(0xFFFF9BB0)),
  CollectionTheme('kiwi', 'de Kiwi', Color(0xFF7BC62D), Color(0xFF17300A), Color(0xFFDBFFAE)),
  CollectionTheme('oceano', 'del Océano', Color(0xFF0FB5D6), Color(0xFF032B3F), Color(0xFFAEF4FF)),
  CollectionTheme('selva', 'de la Selva', Color(0xFF1E9E4A), Color(0xFF052612), Color(0xFF9CF5B8)),
  CollectionTheme('desierto', 'del Desierto', Color(0xFFE0A050), Color(0xFF3C2008), Color(0xFFFFE3B5)),
  CollectionTheme('glaciar', 'del Glaciar', Color(0xFF8FD8FF), Color(0xFF0B2A48), Color(0xFFEAF8FF)),
  CollectionTheme('volcan', 'del Volcán', Color(0xFFFF5A1F), Color(0xFF2E0702), Color(0xFFFFC08A)),
  CollectionTheme('galaxia', 'de la Galaxia', Color(0xFF6A4DE0), Color(0xFF0C0630), Color(0xFFE3A6FF)),
  CollectionTheme('neon', 'de Neón', Color(0xFF00F0C8), Color(0xFF0A0A24), Color(0xFFFF3DF0)),
  CollectionTheme('aurora', 'de la Aurora', Color(0xFF3DF08A), Color(0xFF081B38), Color(0xFF9AD0FF)),
  CollectionTheme('crepusculo', 'del Crepúsculo', Color(0xFFFF7A59), Color(0xFF24103F), Color(0xFFFFC46B)),
  CollectionTheme('medianoche', 'de Medianoche', Color(0xFF4457A8), Color(0xFF05081C), Color(0xFFA9B8FF)),
  CollectionTheme('algodon', 'de Algodón', Color(0xFFFF9ED8), Color(0xFF2C1D66), Color(0xFF9EE7FF)),
  CollectionTheme('rubi', 'de Rubí', Color(0xFFD1105A), Color(0xFF2A0316), Color(0xFFFF8FC0)),
  CollectionTheme('perla', 'de Perla', Color(0xFFC9C4F0), Color(0xFF262147), Color(0xFFFFFFFF)),
];
