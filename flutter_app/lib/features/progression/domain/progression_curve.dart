import '../../../l10n/catalog/catalog.dart';
enum ProgressionTier { onboarding, midgame, longGame, endgame }

class ProgressionCurve {
  ProgressionCurve._();

  static const _midgameStep = 80;
  static const _longGameStep = 30;
  static const maxXpPerLevel = 4000;

  /// XP needed to go from [level] to [level+1]:
  ///   1-10: onboarding table
  ///   11-30: 830 + (level-10) * 80
  ///   31+: 2430 + (level-30) * 30, never more than [maxXpPerLevel], so the
  ///   game can go on forever at a steady pace
  static int xpForLevel(int level) {
    if (level <= 10) return _onboardingXp(level);
    if (level <= 30) return 830 + (level - 10) * _midgameStep;
    final xp = 2430 + (level - 30) * _longGameStep;
    return xp > maxXpPerLevel ? maxXpPerLevel : xp;
  }

  static int cumulativeXp(int level) {
    if (level <= 1) return 0;
    var total = 0;
    for (var i = 1; i < level; i++) {
      total += xpForLevel(i);
    }
    return total;
  }

  static ProgressionTier tier(int level) {
    if (level >= 50) return ProgressionTier.endgame;
    if (level >= 26) return ProgressionTier.longGame;
    if (level >= 11) return ProgressionTier.midgame;
    return ProgressionTier.onboarding;
  }

  static String titleForLevel(int level) {
    if (level >= 96) return tr('Eternal Solver');
    if (level >= 86) return tr('Mythic');
    if (level >= 71) return tr('Legend');
    if (level >= 56) return tr('Grand Master');
    if (level >= 41) return tr('Master');
    if (level >= 31) return tr('Strategist');
    if (level >= 21) return tr('Expert');
    if (level >= 11) return tr('Solver');
    return tr('Beginner');
  }

  static int _onboardingXp(int level) {
    const table = {
      1: 100,
      2: 150,
      3: 200,
      4: 260,
      5: 330,
      6: 410,
      7: 500,
      8: 600,
      9: 710,
      10: 830,
    };
    return table[level] ?? 100;
  }
}
