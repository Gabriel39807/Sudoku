import '../../economy/domain/economy_config.dart';
import 'campaign_level.dart';

/// The single place that decides how many stars a won campaign level earns.
///
/// - Normal levels: 3 stars with no mistakes and within the par time, 2 stars
///   when exactly one of the two holds, 1 star otherwise.
/// - Boss levels: 3 stars with no mistakes, 1 star with any mistake (time does
///   not matter).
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
  }) {
    final noMistakes = mistakes == 0;
    if (CampaignStage.fromLevel(level).isBossLevel(level)) {
      return noMistakes ? 3 : 1;
    }
    final inTime = timeSeconds <= parSeconds(level);
    if (noMistakes && inTime) return 3;
    if (noMistakes || inTime) return 2;
    return 1;
  }
}
