import 'boss_rules.dart';

/// Everything that limits what the player can do in one campaign level: the
/// rules every level has (by level number) combined with the mechanics of its
/// boss, if it is one. The game reads this, it does not hard-code limits.
///
/// - Every level allows hints (a few free ones, see `EconomyConfig`).
/// - Levels up to 10: unlimited mistakes.
/// - Levels 11 to 25: 5 mistakes.
/// - Levels above 25: 3 mistakes and no pause.
/// - A boss tightens them (see [BossRules]); it never loosens them.
class CampaignLevelRules {
  final int level;

  /// Mistakes after which the game is lost; null = unlimited.
  final int? maxMistakes;
  final bool allowHints;
  final bool allowPause;
  final bool allowNotes;
  final bool allowAdvancedNotes;

  /// Countdown in seconds (time attack bosses); null = no countdown.
  final int? timeLimitSeconds;
  final bool fog;
  final BossRules? boss;

  const CampaignLevelRules({
    required this.level,
    required this.maxMistakes,
    required this.allowHints,
    required this.allowPause,
    required this.allowNotes,
    required this.allowAdvancedNotes,
    required this.timeLimitSeconds,
    required this.fog,
    required this.boss,
  });

  factory CampaignLevelRules.forLevel(int level) {
    final int? baseMistakes = level <= 10 ? null : (level <= 25 ? 5 : 3);
    final boss = BossRules.forLevel(level);
    return CampaignLevelRules(
      level: level,
      maxMistakes: _tighter(baseMistakes, boss?.maxMistakes),
      allowHints: boss?.allowHints ?? true,
      allowPause: level <= 25,
      allowNotes: boss?.allowNotes ?? true,
      allowAdvancedNotes: boss?.allowAdvancedNotes ?? true,
      timeLimitSeconds: boss?.timeLimitSeconds,
      fog: boss?.fog ?? false,
      boss: boss,
    );
  }

  bool get isBoss => boss != null;

  /// True when having made [mistakesAfter] mistakes ends the game.
  bool isMistakeFatal(int mistakesAfter) {
    final limit = maxMistakes;
    return limit != null && mistakesAfter >= limit;
  }

  static int? _tighter(int? a, int? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a < b ? a : b;
  }
}
