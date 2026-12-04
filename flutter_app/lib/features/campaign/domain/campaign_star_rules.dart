import '../../economy/domain/economy_config.dart';
import 'campaign_level.dart';

/// Help used in a run, which limits its stars.
class RunAids {
  final bool revived;
  final bool shield;
  final bool hint;
  final bool frozen;

  const RunAids({this.revived = false, this.shield = false, this.hint = false, this.frozen = false});
}

/// The single place that decides how many stars a won campaign level earns.
///
/// - Normal levels: 3 stars with no mistakes and within the par time, 2 stars
///   when exactly one of the two holds, 1 star otherwise.
/// - Boss levels: 3 stars with no mistakes, 1 star with any mistake (time does
///   not matter).
///
/// A revived run earns 1 star; a shield or a hint cap it at 2; a frozen clock
/// does not count as within the par time.
///
/// A defeat earns no stars and never reaches this function.
class CampaignStarRules {
  CampaignStarRules._();

  /// Par time of [level] in seconds (depends on its board size).
  static int parSeconds(int level) =>
      EconomyConfig.campaignParSeconds(CampaignStage.fromLevel(level).variant.boardSize);

  static int compute({
    required int level,
    required int timeSeconds,
    required int mistakes,
    RunAids aids = const RunAids(),
  }) {
    if (aids.revived) return 1;
    final stars = _unaided(level, timeSeconds, mistakes, aids.frozen);
    return (aids.shield || aids.hint) && stars > 2 ? 2 : stars;
  }

  static int _unaided(int level, int timeSeconds, int mistakes, bool frozen) {
    final noMistakes = mistakes == 0;
    if (CampaignStage.fromLevel(level).isBossLevel(level)) {
      return noMistakes ? 3 : 1;
    }
    final inTime = !frozen && timeSeconds <= parSeconds(level);
    if (noMistakes && inTime) return 3;
    if (noMistakes || inTime) return 2;
    return 1;
  }
}
