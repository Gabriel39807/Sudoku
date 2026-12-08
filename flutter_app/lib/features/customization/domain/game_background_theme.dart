import 'package:flutter/material.dart';
import '../../../l10n/catalog/catalog.dart';

enum GameBackgroundTheme {
  darkSpace(
    id: 'dark_space',
    label: 'Deep Space',
    gradientColors: [Color(0xFF1E5AA8), Color(0xFFF4A261)],
    assetPath: null,
    lockedByDefault: false,
  ),
  midnightBlue(
    id: 'midnight_blue',
    label: 'Midnight Blue',
    gradientColors: [Color(0xFF14246B), Color(0xFF5C7CFA)],
    assetPath: null,
    lockedByDefault: false,
  ),
  emeraldMist(
    id: 'emerald_mist',
    label: 'Emerald Mist',
    gradientColors: [Color(0xFF00695C), Color(0xFFA5D6A7)],
    assetPath: null,
    lockedByDefault: false,
  ),
  royalCrimson(
    id: 'royal_crimson',
    label: 'Royal Crimson',
    gradientColors: [Color(0xFF7B1030), Color(0xFFF06292)],
    assetPath: null,
    lockedByDefault: false,
  ),
  warmAmber(
    id: 'warm_amber',
    label: 'Warm Amber',
    gradientColors: [Color(0xFF8D3B0A), Color(0xFFFFB74D)],
    assetPath: null,
    lockedByDefault: false,
  ),
  cosmicPurple(
    id: 'cosmic_purple',
    label: 'Cosmic Purple',
    gradientColors: [Color(0xFF3A1078), Color(0xFFB388FF)],
    assetPath: null,
    lockedByDefault: true,
    unlockCost: 650,
  ),
  arcticDawn(
    id: 'arctic_dawn',
    label: 'Arctic Dawn',
    gradientColors: [Color(0xFF1A4E8A), Color(0xFF81D4FA)],
    assetPath: null,
    lockedByDefault: true,
    unlockCost: 350,
  ),
  sunsetBlaze(
    id: 'sunset_blaze',
    label: 'Sunset Blaze',
    gradientColors: [Color(0xFF4A1A4F), Color(0xFFFF8A3D)],
    assetPath: null,
    lockedByDefault: true,
    unlockCost: 650,
  ),
  cottonCandy(
    id: 'cotton_candy',
    label: 'Cotton Candy',
    gradientColors: [Color(0xFF7B4FC9), Color(0xFFFFA6D5)],
  ),
  deepOcean(
    id: 'deep_ocean',
    label: 'Deep Ocean',
    gradientColors: [Color(0xFF03254C), Color(0xFF2EC4B6)],
  ),
  aurora(
    id: 'aurora',
    label: 'Aurora',
    gradientColors: [Color(0xFF0B1D3A), Color(0xFF5CF2B0)],
  ),
  lavaGlow(
    id: 'lava_glow',
    label: 'Lava Glow',
    gradientColors: [Color(0xFF2B0A0A), Color(0xFFFF5A36)],
  ),
  springMeadow(
    id: 'spring_meadow',
    label: 'Spring Meadow',
    gradientColors: [Color(0xFF1F66B0), Color(0xFFB7E778)],
  ),
  goldenHour(
    id: 'golden_hour',
    label: 'Golden Hour',
    gradientColors: [Color(0xFF6A2C70), Color(0xFFFFD166)],
  ),
  lavender(
    id: 'lavender',
    label: 'Lavender',
    gradientColors: [Color(0xFF4B3F8F), Color(0xFFD6C2FF)],
  ),
  starryNight(
    id: 'starry_night',
    label: 'Starry Night',
    gradientColors: [Color(0xFF05061A), Color(0xFF6C7FE0)],
  ),
  spStreak7(
    id: 'sp_s_streak7',
    label: 'Semana de Fuego',
    gradientColors: [Color(0xFF3A0A05), Color(0xFFFF7A2E)],
  ),
  spStreak30(
    id: 'sp_s_streak30',
    label: 'Mes Imparable',
    gradientColors: [Color(0xFF3D0A36), Color(0xFFFF6FB5)],
  ),
  spStreak100(
    id: 'sp_s_streak100',
    label: 'Cien Días',
    gradientColors: [Color(0xFF4A2A00), Color(0xFFFFC83D)],
  ),
  spStreak365(
    id: 'sp_s_streak365',
    label: 'Un Año Entero',
    gradientColors: [Color(0xFF0B2147), Color(0xFF8FE3FF)],
  ),
  spStreak14(
    id: 'sp_s_streak14',
    label: 'Fulgor Dorado',
    gradientColors: [Color(0xFF3A2600), Color(0xFFFFC93C)],
  ),
  spStreak60(
    id: 'sp_s_streak60',
    label: 'Sol Dorado',
    gradientColors: [Color(0xFF3D1F00), Color(0xFFFFB200)],
  ),
  spStreak180(
    id: 'sp_s_streak180',
    label: 'Corona Dorada',
    gradientColors: [Color(0xFF2A1B00), Color(0xFFFFD700)],
  ),
  spStreak500(
    id: 'sp_s_streak500',
    label: 'Eternidad Dorada',
    gradientColors: [Color(0xFF1F1400), Color(0xFFFFE066)],
  ),
  spEasy100(
    id: 'sp_s_easy100',
    label: 'Maestro Sereno',
    gradientColors: [Color(0xFF08351F), Color(0xFF8BE8A0)],
  ),
  spInter100(
    id: 'sp_s_inter100',
    label: 'Mente Ágil',
    gradientColors: [Color(0xFF0A1B52), Color(0xFF5FA8FF)],
  ),
  spHard50(
    id: 'sp_s_hard50',
    label: 'Corazón de Acero',
    gradientColors: [Color(0xFF141824), Color(0xFF8A96B5)],
  ),
  spExpert50(
    id: 'sp_s_expert50',
    label: 'Gran Experto',
    gradientColors: [Color(0xFF1F0846), Color(0xFFB07CFF)],
  ),
  spEvil25(
    id: 'sp_s_evil25',
    label: 'Domador del Mal',
    gradientColors: [Color(0xFF1C0207), Color(0xFFE8384F)],
  ),
  spMythic10(
    id: 'sp_s_mythic10',
    label: 'Leyenda Mítica',
    gradientColors: [Color(0xFF12032B), Color(0xFFE06BFF)],
  ),
  spWins500(
    id: 'sp_s_wins500',
    label: 'Quinientas Victorias',
    gradientColors: [Color(0xFF03302E), Color(0xFF3FE0C0)],
  ),
  spPerfect100(
    id: 'sp_s_perfect100',
    label: 'Perfección Pura',
    gradientColors: [Color(0xFF2A1A52), Color(0xFFFFD98A)],
  ),
  colFresa(
    id: 'col_s_fresa',
    label: 'Cielo de Fresa',
    gradientColors: [Color(0xFF4A0A1E), Color(0xFFFF4D6D)],
  ),
  colMenta(
    id: 'col_s_menta',
    label: 'Cielo de Menta',
    gradientColors: [Color(0xFF06352A), Color(0xFF2FD6A0)],
  ),
  colMango(
    id: 'col_s_mango',
    label: 'Cielo de Mango',
    gradientColors: [Color(0xFF432200), Color(0xFFFF9F1C)],
  ),
  colUva(
    id: 'col_s_uva',
    label: 'Cielo de Uva',
    gradientColors: [Color(0xFF1F0A45), Color(0xFF8E4DFF)],
  ),
  colLimon(
    id: 'col_s_limon',
    label: 'Cielo de Limón',
    gradientColors: [Color(0xFF2E3300), Color(0xFFD4E300)],
  ),
  colMora(
    id: 'col_s_mora',
    label: 'Cielo Azul Mora',
    gradientColors: [Color(0xFF081545), Color(0xFF3A6BFF)],
  ),
  colChicle(
    id: 'col_s_chicle',
    label: 'Cielo de Chicle',
    gradientColors: [Color(0xFF45093A), Color(0xFFFF66C4)],
  ),
  colCoco(
    id: 'col_s_coco',
    label: 'Cielo de Coco',
    gradientColors: [Color(0xFF3A2A1A), Color(0xFFE8D9C0)],
  ),
  colCacao(
    id: 'col_s_cacao',
    label: 'Cielo de Cacao',
    gradientColors: [Color(0xFF2B1305), Color(0xFFB5703C)],
  ),
  colCereza(
    id: 'col_s_cereza',
    label: 'Cielo de Cereza',
    gradientColors: [Color(0xFF35030F), Color(0xFFE0143C)],
  ),
  colKiwi(
    id: 'col_s_kiwi',
    label: 'Cielo de Kiwi',
    gradientColors: [Color(0xFF17300A), Color(0xFF7BC62D)],
  ),
  colOceano(
    id: 'col_s_oceano',
    label: 'Cielo del Océano',
    gradientColors: [Color(0xFF032B3F), Color(0xFF0FB5D6)],
  ),
  colSelva(
    id: 'col_s_selva',
    label: 'Cielo de la Selva',
    gradientColors: [Color(0xFF052612), Color(0xFF1E9E4A)],
  ),
  colDesierto(
    id: 'col_s_desierto',
    label: 'Cielo del Desierto',
    gradientColors: [Color(0xFF3C2008), Color(0xFFE0A050)],
  ),
  colGlaciar(
    id: 'col_s_glaciar',
    label: 'Cielo del Glaciar',
    gradientColors: [Color(0xFF0B2A48), Color(0xFF8FD8FF)],
  ),
  colVolcan(
    id: 'col_s_volcan',
    label: 'Cielo del Volcán',
    gradientColors: [Color(0xFF2E0702), Color(0xFFFF5A1F)],
  ),
  colGalaxia(
    id: 'col_s_galaxia',
    label: 'Cielo de la Galaxia',
    gradientColors: [Color(0xFF0C0630), Color(0xFF9682E9)],
  ),
  colNeon(
    id: 'col_s_neon',
    label: 'Cielo de Neón',
    gradientColors: [Color(0xFF0A0A24), Color(0xFF00F0C8)],
  ),
  colAurora(
    id: 'col_s_aurora',
    label: 'Cielo de la Aurora',
    gradientColors: [Color(0xFF081B38), Color(0xFF3DF08A)],
  ),
  colCrepusculo(
    id: 'col_s_crepusculo',
    label: 'Cielo del Crepúsculo',
    gradientColors: [Color(0xFF24103F), Color(0xFFFF7A59)],
  ),
  colMedianoche(
    id: 'col_s_medianoche',
    label: 'Cielo de Medianoche',
    gradientColors: [Color(0xFF05081C), Color(0xFF7C89C2)],
  ),
  colAlgodon(
    id: 'col_s_algodon',
    label: 'Cielo de Algodón',
    gradientColors: [Color(0xFF2C1D66), Color(0xFFFF9ED8)],
  ),
  colRubi(
    id: 'col_s_rubi',
    label: 'Cielo de Rubí',
    gradientColors: [Color(0xFF2A0316), Color(0xFFDE578B)],
  ),
  colPerla(
    id: 'col_s_perla',
    label: 'Cielo de Perla',
    gradientColors: [Color(0xFF262147), Color(0xFFC9C4F0)],
  );

  final String id;
  final String _label;
  String get label => tr(_label);
  /// Sky of the landscape: top, then horizon.
  final List<Color> gradientColors;
  final String? assetPath;
  final bool lockedByDefault;
  final int unlockCost;

  const GameBackgroundTheme({
    required this.id,
    required String label,
    required this.gradientColors,
    this.assetPath,
    this.lockedByDefault = false,
    this.unlockCost = 0,
  }) : _label = label;

  static const defaultBackground = GameBackgroundTheme.darkSpace;
}
