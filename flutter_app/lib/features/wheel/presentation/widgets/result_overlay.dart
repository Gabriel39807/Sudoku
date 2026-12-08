import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../../campaign/presentation/widgets/chest_show.dart' show CandyBurst;
import '../../../menu/presentation/widgets/sunburst.dart';
import '../../domain/wheel_claim.dart';
import '../../domain/wheel_reward.dart';
import '../../../../l10n/l10n.dart';

/// Colors of each prize tier, shared by the modal and the full-screen wheel.
Color rewardTierColor(RewardRarity tier) => switch (tier) {
      RewardRarity.common => Colors.greenAccent,
      RewardRarity.medium => Colors.purpleAccent,
      RewardRarity.rare => Colors.orangeAccent,
      RewardRarity.jackpot => Colors.amber,
    };

/// Player-visible name of a prize tier.
String rewardTierLabel(RewardRarity tier) => switch (tier) {
      RewardRarity.common => currentL10n.wheelRecompensa,
      RewardRarity.medium => currentL10n.wheelBuenPremio,
      RewardRarity.rare => currentL10n.wheelPremioRaro,
      RewardRarity.jackpot => currentL10n.campaignJackpot,
    };

/// Big number shown for a prize: "+20", "x2", or nothing for "try again".
String rewardAmountText(WheelReward reward, int multiplier) => switch (reward.kind) {
      WheelPrizeKind.tryAgain => '',
      WheelPrizeKind.doubleNext => 'x${reward.amount}',
      _ => '+${reward.amountWith(multiplier)}',
    };

/// Prize popup, the only screen between a spin and the wheel: what was won
/// (with a pending x2 already applied), anything the player should know about
/// it and one button. The prize is credited as soon as the wheel stops.
class ResultOverlay extends StatelessWidget {
  final WheelReward reward;

  /// 2 when a pending x2 will double this prize, otherwise 1.
  final int multiplier;
  final WheelClaim? claim;
  final AnimationController popupCtrl;
  final VoidCallback onDone;

  const ResultOverlay({
    super.key,
    required this.reward,
    required this.multiplier,
    required this.claim,
    required this.popupCtrl,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final rc = rewardTierColor(reward.rarity);
    final shownMultiplier = claim?.multiplier ?? multiplier;
    final amountText = rewardAmountText(reward, shownMultiplier);
    final notice = claim?.notice;

    return Material(
      color: const Color(0xB3160B33),
      child: Stack(
        children: [
          if (!reward.isEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1100),
                  builder: (context, t, _) => CandyBurst(progress: t, color: rc),
                ),
              ),
            ),
          Positioned.fill(child: FadeTransition(
        opacity: popupCtrl,
        child: ScaleTransition(
          scale: CurvedAnimation(parent: popupCtrl, curve: Curves.easeOutBack),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: CandyPanel(
                  accent: rc,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        child: CandyBanner(reward.isEmpty ? context.l10n.wheelCasi : rewardTierLabel(reward.rarity),
                            color: reward.isEmpty ? CandyColors.blue : CandyColors.pink),
                      ),
                      const SizedBox(height: 18),
                      Sunburst(
                        size: 112,
                        color: rc.withValues(alpha: 0.55),
                        child: _PrizeIcon(reward: reward, color: rc),
                      ),
                      const SizedBox(height: 16),
                      if (shownMultiplier > 1 && reward.canBeDoubled)
                        Text(context.l10n.wheelXActivo(shownMultiplier),
                            style: TextStyle(fontFamily: CandyFonts.display, fontSize: 14, color: CandyColors.gold)),
                      if (amountText.isNotEmpty)
                        Text(amountText,
                            style: TextStyle(
                                fontFamily: CandyFonts.display,
                                fontSize: 48,
                                color: Colors.white,
                                shadows: candyTextShadow)),
                      Text(reward.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: CandyFonts.body,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      if (reward.isX2Reward) ...[
                        const SizedBox(height: 6),
                        Text(context.l10n.wheelTuProximoPremioSe,
                            style: TextStyle(fontSize: 12, color: Colors.white70)),
                      ],
                      if (notice != null) ...[
                        const SizedBox(height: 14),
                        _NoticeBox(text: notice),
                      ],
                      const SizedBox(height: 20),
                      CandyButton(
                        label: reward.isEmpty ? context.l10n.menuContinuar : context.l10n.wheelRecoger,
                        color: reward.isEmpty ? CandyColors.blue : CandyColors.green,
                        expand: true,
                        height: 58,
                        onPressed: onDone,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      )),
        ],
      ),
    );
  }
}

class _PrizeIcon extends StatelessWidget {
  final WheelReward reward;
  final Color color;
  const _PrizeIcon({required this.reward, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CandyColors.lighten(color), CandyColors.darken(color, 0.25)],
        ),
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: reward.isEmpty
          ? const Icon(Icons.sentiment_neutral, size: 56, color: Colors.white)
          : Text(reward.icon, style: const TextStyle(fontSize: 52)),
    );
  }
}

class _NoticeBox extends StatelessWidget {
  final String text;
  const _NoticeBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Text(text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, height: 1.3, color: Colors.amberAccent)),
    );
  }
}
