import '../../features/cosmetics/domain/collection_themes.dart';
import 'package:flutter/material.dart';
import '../../l10n/catalog/catalog.dart';

class AppPalette {
  final String _label;

  String get label => tr(_label);
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color border;
  final Color glow;

  final Color textPrimary;
  final Color textSecondary;

  final Color success;
  final Color warning;
  final Color danger;

  final Color buttonPrimary;
  final Color buttonSecondary;
  final Color buttonPressed;
  final Color buttonDisabled;

  final Color cardBackground;
  final Color cardBorder;

  final Color rewardGold;
  final Color rewardSoul;
  final Color rewardToken;

  final Color wheelAccent;
  final Color campaignAccent;

  const AppPalette({
    required String label,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.border,
    required this.glow,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.buttonPrimary,
    required this.buttonSecondary,
    required this.buttonPressed,
    required this.buttonDisabled,
    required this.cardBackground,
    required this.cardBorder,
    required this.rewardGold,
    required this.rewardSoul,
    required this.rewardToken,
    required this.wheelAccent,
    required this.campaignAccent,
  }) : _label = label;

  AppPalette copyWith({
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? border,
    Color? glow,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? buttonPrimary,
    Color? buttonSecondary,
    Color? buttonPressed,
    Color? buttonDisabled,
    Color? cardBackground,
    Color? cardBorder,
    Color? rewardGold,
    Color? rewardSoul,
    Color? rewardToken,
    Color? wheelAccent,
    Color? campaignAccent,
  }) =>
      AppPalette(
        label: label,
        primary: primary ?? this.primary,
        secondary: secondary ?? this.secondary,
        accent: accent ?? this.accent,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        border: border ?? this.border,
        glow: glow ?? this.glow,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        danger: danger ?? this.danger,
        buttonPrimary: buttonPrimary ?? this.buttonPrimary,
        buttonSecondary: buttonSecondary ?? this.buttonSecondary,
        buttonPressed: buttonPressed ?? this.buttonPressed,
        buttonDisabled: buttonDisabled ?? this.buttonDisabled,
        cardBackground: cardBackground ?? this.cardBackground,
        cardBorder: cardBorder ?? this.cardBorder,
        rewardGold: rewardGold ?? this.rewardGold,
        rewardSoul: rewardSoul ?? this.rewardSoul,
        rewardToken: rewardToken ?? this.rewardToken,
        wheelAccent: wheelAccent ?? this.wheelAccent,
        campaignAccent: campaignAccent ?? this.campaignAccent,
      );

  static const _white = Colors.white;
  static const _white70 = Color(0xB3FFFFFF);


  static const _surface = Color(0xFF2E2463);
  static const _background = Color(0xFF1D1650);
  static const _border = Color(0xFF5B4BB7);

  static final AppPalette classic = AppPalette(
    label: 'Classic',
    primary: const Color(0xFF6C63FF),
    secondary: const Color(0xFF3F3D9E),
    accent: const Color(0xFF4FC3F7),
    background: _background,
    surface: _surface,
    border: _border,
    glow: const Color(0xFF4FC3F7),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFEF5350),
    buttonPrimary: const Color(0xFF6C63FF),
    buttonSecondary: const Color(0xFF3F3D9E),
    buttonPressed: const Color(0xFF5A52E0),
    buttonDisabled: const Color(0xFF424242),
    cardBackground: _surface,
    cardBorder: _border,
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFF66BB6A),
    rewardToken: const Color(0xFF42A5F5),
    wheelAccent: const Color(0xFFFFA726),
    campaignAccent: const Color(0xFFD7B45A),
  );

  static final AppPalette inferno = AppPalette(
    label: 'Inferno',
    primary: const Color(0xFFFF4500),
    secondary: const Color(0xFF8B0000),
    accent: const Color(0xFFFFD700),
    background: const Color(0xFF1A0000),
    surface: const Color(0xFF2D0000),
    border: const Color(0xFF4A0000),
    glow: const Color(0xFFFF4500),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFEF5350),
    buttonPrimary: const Color(0xFFFF4500),
    buttonSecondary: const Color(0xFF8B0000),
    buttonPressed: const Color(0xFFCC3700),
    buttonDisabled: const Color(0xFF3D0000),
    cardBackground: const Color(0xFF2D0000),
    cardBorder: const Color(0xFF4A0000),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFFFF6B6B),
    rewardToken: const Color(0xFFFF8C00),
    wheelAccent: const Color(0xFFFF6347),
    campaignAccent: const Color(0xFFFF4500),
  );

  static final AppPalette arcane = AppPalette(
    label: 'Arcane',
    primary: const Color(0xFFBB86FC),
    secondary: const Color(0xFF3700B3),
    accent: const Color(0xFFE040FB),
    background: const Color(0xFF0D001A),
    surface: const Color(0xFF1A0033),
    border: const Color(0xFF2D0059),
    glow: const Color(0xFFBB86FC),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFCF6679),
    buttonPrimary: const Color(0xFFBB86FC),
    buttonSecondary: const Color(0xFF3700B3),
    buttonPressed: const Color(0xFF9C64E0),
    buttonDisabled: const Color(0xFF1A0033),
    cardBackground: const Color(0xFF1A0033),
    cardBorder: const Color(0xFF2D0059),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFFCE93D8),
    rewardToken: const Color(0xFFBB86FC),
    wheelAccent: const Color(0xFFE040FB),
    campaignAccent: const Color(0xFFBB86FC),
  );

  static final AppPalette gold = AppPalette(
    label: 'Gold',
    primary: const Color(0xFFD4AF37),
    secondary: const Color(0xFF996515),
    accent: const Color(0xFFFFF8DC),
    background: const Color(0xFF1A1500),
    surface: const Color(0xFF2D2600),
    border: const Color(0xFF4A3D00),
    glow: const Color(0xFFFFD700),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFEF5350),
    buttonPrimary: const Color(0xFFD4AF37),
    buttonSecondary: const Color(0xFF996515),
    buttonPressed: const Color(0xFFB8960A),
    buttonDisabled: const Color(0xFF2D2600),
    cardBackground: const Color(0xFF2D2600),
    cardBorder: const Color(0xFF4A3D00),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFFFFF8DC),
    rewardToken: const Color(0xFFD4AF37),
    wheelAccent: const Color(0xFFFFD700),
    campaignAccent: const Color(0xFFD4AF37),
  );

  static final AppPalette emerald = AppPalette(
    label: 'Emerald',
    primary: const Color(0xFF00B894),
    secondary: const Color(0xFF00695C),
    accent: const Color(0xFF55EFC4),
    background: const Color(0xFF002B1F),
    surface: const Color(0xFF004D37),
    border: const Color(0xFF006B4D),
    glow: const Color(0xFF00B894),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFEF5350),
    buttonPrimary: const Color(0xFF00B894),
    buttonSecondary: const Color(0xFF00695C),
    buttonPressed: const Color(0xFF009B7A),
    buttonDisabled: const Color(0xFF002B1F),
    cardBackground: const Color(0xFF004D37),
    cardBorder: const Color(0xFF006B4D),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFF55EFC4),
    rewardToken: const Color(0xFF00B894),
    wheelAccent: const Color(0xFF55EFC4),
    campaignAccent: const Color(0xFF00B894),
  );

  static final AppPalette ice = AppPalette(
    label: 'Ice',
    primary: const Color(0xFF81ECEC),
    secondary: const Color(0xFF00CED1),
    accent: const Color(0xFFE0F7FA),
    background: const Color(0xFF001A1A),
    surface: const Color(0xFF003333),
    border: const Color(0xFF006666),
    glow: const Color(0xFF81ECEC),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFEF5350),
    buttonPrimary: const Color(0xFF81ECEC),
    buttonSecondary: const Color(0xFF00CED1),
    buttonPressed: const Color(0xFF00B4B4),
    buttonDisabled: const Color(0xFF002222),
    cardBackground: const Color(0xFF003333),
    cardBorder: const Color(0xFF006666),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFFE0F7FA),
    rewardToken: const Color(0xFF81ECEC),
    wheelAccent: const Color(0xFF00CED1),
    campaignAccent: const Color(0xFF81ECEC),
  );

  static final AppPalette blood = AppPalette(
    label: 'Blood',
    primary: const Color(0xFFCF6679),
    secondary: const Color(0xFF8B0000),
    accent: const Color(0xFFFF5252),
    background: const Color(0xFF1A0000),
    surface: const Color(0xFF2D0000),
    border: const Color(0xFF5C0000),
    glow: const Color(0xFFFF1744),
    textPrimary: _white,
    textSecondary: _white70,
    success: const Color(0xFF66BB6A),
    warning: const Color(0xFFFFA726),
    danger: const Color(0xFFCF6679),
    buttonPrimary: const Color(0xFFCF6679),
    buttonSecondary: const Color(0xFF8B0000),
    buttonPressed: const Color(0xFFB84C60),
    buttonDisabled: const Color(0xFF2D0000),
    cardBackground: const Color(0xFF2D0000),
    cardBorder: const Color(0xFF5C0000),
    rewardGold: const Color(0xFFFFD700),
    rewardSoul: const Color(0xFFFF5252),
    rewardToken: const Color(0xFFCF6679),
    wheelAccent: const Color(0xFFFF1744),
    campaignAccent: const Color(0xFFCF6679),
  );

  /// A palette built from its six identifying colours.
  static AppPalette _themed(
          String label, Color primary, Color secondary, Color accent, Color background, Color surface, Color border) =>
      AppPalette(
        label: label,
        primary: primary,
        secondary: secondary,
        accent: accent,
        background: background,
        surface: surface,
        border: border,
        glow: primary,
        textPrimary: _white,
        textSecondary: _white70,
        success: const Color(0xFF66BB6A),
        warning: const Color(0xFFFFA726),
        danger: const Color(0xFFEF5350),
        buttonPrimary: primary,
        buttonSecondary: secondary,
        buttonPressed: Color.lerp(primary, Colors.black, 0.15)!,
        buttonDisabled: background,
        cardBackground: surface,
        cardBorder: border,
        rewardGold: const Color(0xFFFFD700),
        rewardSoul: accent,
        rewardToken: primary,
        wheelAccent: accent,
        campaignAccent: primary,
      );

  static final AppPalette sakura = _themed('Sakura', const Color(0xFFFF6FA5), const Color(0xFFA83A6B),
      const Color(0xFFFFD1E3), const Color(0xFF2A0F1C), const Color(0xFF44172C), const Color(0xFF6E2846));

  static final AppPalette ocean = _themed('Ocean', const Color(0xFF1EA7FD), const Color(0xFF0B4F9C),
      const Color(0xFF7FE3FF), const Color(0xFF041A33), const Color(0xFF0A2B52), const Color(0xFF15457A));

  static final AppPalette sunset = _themed('Sunset', const Color(0xFFFF8A3D), const Color(0xFFB23A48),
      const Color(0xFFFFD166), const Color(0xFF260B14), const Color(0xFF45142A), const Color(0xFF6E2440));

  static final AppPalette forest = _themed('Forest', const Color(0xFF5FAD41), const Color(0xFF2D6A27),
      const Color(0xFFC5E86C), const Color(0xFF0E1F0C), const Color(0xFF1A3516), const Color(0xFF2F5526));

  static final AppPalette candy = _themed('Candy', const Color(0xFFFF4FA3), const Color(0xFF7B2FF7),
      const Color(0xFF5CE1E6), const Color(0xFF210A3D), const Color(0xFF3A1466), const Color(0xFF5C2A96));

  static final AppPalette midnight = _themed('Midnight', const Color(0xFF5C7CFA), const Color(0xFF1F2A6B),
      const Color(0xFFA5B4FC), const Color(0xFF060818), const Color(0xFF10142E), const Color(0xFF242B57));

  static final AppPalette lava = _themed('Lava', const Color(0xFFFF5A36), const Color(0xFF6E1405),
      const Color(0xFFFFC24B), const Color(0xFF170604), const Color(0xFF2E0D08), const Color(0xFF55190F));

  static final List<AppPalette> all = [
    classic, inferno, arcane, gold, emerald, ice, blood, //
    sakura, ocean, sunset, forest, candy, midnight, lava,
    // Collections go last: palettes are saved by their index.
    for (final t in collectionThemes)
      _themed('Paleta ${t.phrase}', t.main, Color.lerp(t.main, t.dark, 0.5)!, t.accent, t.dark, t.dark,
          Color.lerp(t.main, t.dark, 0.5)!),
  ];

  /// Earned by feats, one per goal id. Saved from 100 up, so adding ordinary
  /// palettes never moves them.
  static final Map<String, AppPalette> specials = {
    'streak7': _themed('Semana de Fuego', const Color(0xFFFF6A1F), const Color(0xFF8A2400),
        const Color(0xFFFFD2A6), const Color(0xFF35100A), const Color(0xFF35100A), const Color(0xFF8A2400)),
    'streak30': _themed('Mes Imparable', const Color(0xFFE83E9C), const Color(0xFF7A0E52),
        const Color(0xFFFFC2E8), const Color(0xFF31081F), const Color(0xFF31081F), const Color(0xFF7A0E52)),
    'streak100': _themed('Cien Días', const Color(0xFFF2B705), const Color(0xFF8A5A00),
        const Color(0xFFFFF1B0), const Color(0xFF322006), const Color(0xFF322006), const Color(0xFF8A5A00)),
    'streak365': _themed('Un Año Entero', const Color(0xFF7FE3FF), const Color(0xFF2F6FB0),
        const Color(0xFFE9FDFF), const Color(0xFF0C2340), const Color(0xFF0C2340), const Color(0xFF2F6FB0)),
    'easy100': _themed('Maestro Sereno', const Color(0xFF5AD66F), const Color(0xFF1B6E3A),
        const Color(0xFFD6FFD0), const Color(0xFF0A2A18), const Color(0xFF0A2A18), const Color(0xFF1B6E3A)),
    'inter100': _themed('Mente Ágil', const Color(0xFF3E8BFF), const Color(0xFF12388F),
        const Color(0xFFCDE4FF), const Color(0xFF0A1638), const Color(0xFF0A1638), const Color(0xFF12388F)),
    'hard50': _themed('Corazón de Acero', const Color(0xFF8F9BB8), const Color(0xFF39415A),
        const Color(0xFFE6EBF5), const Color(0xFF161A28), const Color(0xFF161A28), const Color(0xFF39415A)),
    'expert50': _themed('Gran Experto', const Color(0xFF9B4DFF), const Color(0xFF3E1285),
        const Color(0xFFE8CCFF), const Color(0xFF1B0A38), const Color(0xFF1B0A38), const Color(0xFF3E1285)),
    'evil25': _themed('Domador del Mal', const Color(0xFFD91E36), const Color(0xFF5E0614),
        const Color(0xFFFFB8B8), const Color(0xFF22040A), const Color(0xFF22040A), const Color(0xFF5E0614)),
    'mythic10': _themed('Leyenda Mítica', const Color(0xFFD457FF), const Color(0xFF3A0F6E),
        const Color(0xFFFFE6FA), const Color(0xFF17062E), const Color(0xFF17062E), const Color(0xFF3A0F6E)),
    'wins500': _themed('Quinientas Victorias', const Color(0xFF12C4A8), const Color(0xFF05605A),
        const Color(0xFFC9FFF2), const Color(0xFF052A28), const Color(0xFF052A28), const Color(0xFF05605A)),
    'perfect100': _themed('Perfección Pura', const Color(0xFFFFD86B), const Color(0xFF9A6BD0),
        const Color(0xFFFFFFFF), const Color(0xFF241640), const Color(0xFF241640), const Color(0xFF9A6BD0)),
    'streak14': _themed('Fulgor Dorado', const Color(0xFFFFC93C), const Color(0xFF8A5A00), const Color(0xFFFFF3B8), const Color(0xFF3A2600),
        const Color(0xFF3A2600), const Color(0xFF8A5A00)),
    'streak60': _themed('Sol Dorado', const Color(0xFFFFB200), const Color(0xFF8A5A00), const Color(0xFFFFEFA0), const Color(0xFF3D1F00),
        const Color(0xFF3D1F00), const Color(0xFF8A5A00)),
    'streak180': _themed('Corona Dorada', const Color(0xFFFFD700), const Color(0xFF8A5A00), const Color(0xFFFFFBE0), const Color(0xFF2A1B00),
        const Color(0xFF2A1B00), const Color(0xFF8A5A00)),
    'streak500': _themed('Eternidad Dorada', const Color(0xFFFFE066), const Color(0xFF8A5A00), const Color(0xFFFFFFFF), const Color(0xFF1F1400),
        const Color(0xFF1F1400), const Color(0xFF8A5A00)),
  };

  static const _specialBase = 100;

  static int indexOf(AppPalette palette) {
    final special = specials.values.toList().indexOf(palette);
    return special >= 0 ? _specialBase + special : all.indexOf(palette);
  }

  static AppPalette fromIndex(int index) {
    final special = index - _specialBase;
    if (special >= 0 && special < specials.length) return specials.values.elementAt(special);
    return all[index.clamp(0, all.length - 1)];
  }
}
