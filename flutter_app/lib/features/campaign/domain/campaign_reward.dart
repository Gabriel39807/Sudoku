/// XP, tokens and gems of a campaign level (what it is worth or what it paid).
class CampaignReward {
  final int xp;
  final int tokens;
  final int gems;

  const CampaignReward({this.xp = 0, this.tokens = 0, this.gems = 0});

  static const none = CampaignReward();

  bool get isEmpty => xp <= 0 && tokens <= 0 && gems <= 0;

  CampaignReward operator +(CampaignReward other) => CampaignReward(
        xp: xp + other.xp,
        tokens: tokens + other.tokens,
        gems: gems + other.gems,
      );
}
