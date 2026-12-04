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
