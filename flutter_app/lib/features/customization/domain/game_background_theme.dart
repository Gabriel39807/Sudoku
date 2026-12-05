import 'package:flutter/material.dart';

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
  );

  final String id;
  final String label;
  /// Sky of the landscape: top, then horizon.
  final List<Color> gradientColors;
  final String? assetPath;
  final bool lockedByDefault;
  final int unlockCost;

  const GameBackgroundTheme({
    required this.id,
    required this.label,
    required this.gradientColors,
    this.assetPath,
    this.lockedByDefault = false,
    this.unlockCost = 0,
  });

  static const defaultBackground = GameBackgroundTheme.darkSpace;
}
