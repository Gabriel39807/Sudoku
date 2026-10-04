import 'package:flutter/material.dart';
import '../../domain/wheel_claim.dart';
import '../../domain/wheel_reward.dart';

/// Colors of each prize tier, shared by the modal and the full-screen wheel.
Color rewardTierColor(RewardRarity tier) => switch (tier) {
      RewardRarity.common => Colors.greenAccent,
      RewardRarity.medium => Colors.purpleAccent,
      RewardRarity.rare => Colors.orangeAccent,
      RewardRarity.jackpot => Colors.amber,
    };

/// Player-visible name of a prize tier.
String rewardTierLabel(RewardRarity tier) => switch (tier) {
      RewardRarity.common => 'RECOMPENSA',
      RewardRarity.medium => 'BUEN PREMIO',
      RewardRarity.rare => 'PREMIO RARO',
      RewardRarity.jackpot => '¡JACKPOT!',
    };

/// Big number shown for a prize: "+20", "x2", or nothing for "try again".
String rewardAmountText(WheelReward reward, int multiplier) => switch (reward.kind) {
      WheelPrizeKind.tryAgain => '',
      WheelPrizeKind.doubleNext => 'x${reward.amount}',
      _ => '+${reward.amountWith(multiplier)}',
    };

/// Prize popup: shows what was won (with a pending x2 already applied), the
/// claim button and, once claimed, anything the player should know about
/// (x2 applied, full inventory paid back in tokens).
class ResultOverlay extends StatelessWidget {
  final WheelReward reward;

  /// 2 when a pending x2 will double this prize, otherwise 1.
  final int multiplier;
  final WheelClaim? claim;
  final bool claimed;
  final AnimationController popupCtrl;
  final VoidCallback onClaim;
  final VoidCallback onContinue;

  const ResultOverlay({
    super.key,
    required this.reward,
    required this.multiplier,
    required this.claim,
    required this.claimed,
    required this.popupCtrl,
    required this.onClaim,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final rc = rewardTierColor(reward.rarity);
    final shownMultiplier = claim?.multiplier ?? multiplier;
    final amountText = rewardAmountText(reward, shownMultiplier);
    final notice = claim?.notice;
    final isJackpot = reward.rarity == RewardRarity.jackpot;

    return Material(
      color: Colors.black87,
      child: AnimatedBuilder(
        animation: popupCtrl,
        builder: (context, _) {
          final scale = 0.3 + popupCtrl.value * 0.7;
          return Opacity(
            opacity: popupCtrl.value,
            child: Transform.scale(
              scale: scale,
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!reward.isEmpty) _TierChip(label: rewardTierLabel(reward.rarity), color: rc),
                        const SizedBox(height: 20),
                        _PrizeIcon(reward: reward, color: rc, glow: isJackpot),
                        const SizedBox(height: 12),
                        if (shownMultiplier > 1 && reward.canBeDoubled)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('✨ x$shownMultiplier ACTIVO',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.amber)),
                          ),
                        if (amountText.isNotEmpty)
                          Text(amountText,
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(reward.label, style: TextStyle(fontSize: 15, color: rc.withValues(alpha: 0.9))),
                        if (reward.isX2Reward) ...[
                          const SizedBox(height: 6),
                          Text('Tu próximo premio se duplica',
                              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                        ],
                        if (notice != null) ...[
                          const SizedBox(height: 14),
                          _NoticeBox(text: notice),
                        ],
                        const SizedBox(height: 24),
                        if (!reward.isEmpty && !claimed)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: onClaim,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: rc,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 8,
                                shadowColor: rc.withValues(alpha: 0.5),
                              ),
                              child: const Text('RECOGER',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 3)),
                            ),
                          ),
                        if (claimed)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
                                SizedBox(width: 8),
                                Text('RECOGIDO',
                                    style: TextStyle(
                                        color: Colors.greenAccent, fontWeight: FontWeight.bold, letterSpacing: 2)),
                              ],
                            ),
                          ),
                        if (claimed || reward.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: onContinue,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('CONTINUAR',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TierChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: color)),
    );
  }
}

class _PrizeIcon extends StatelessWidget {
  final WheelReward reward;
  final Color color;
  final bool glow;
  const _PrizeIcon({required this.reward, required this.color, required this.glow});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: reward.isEmpty ? 0.04 : 0.12),
        border: Border.all(color: color.withValues(alpha: reward.isEmpty ? 0.1 : 0.5), width: 2),
        boxShadow: reward.isEmpty
            ? null
            : [BoxShadow(color: color.withValues(alpha: glow ? 0.6 : 0.3), blurRadius: glow ? 36 : 22, spreadRadius: glow ? 6 : 2)],
      ),
      child: reward.isEmpty
          ? const Icon(Icons.sentiment_neutral, size: 56, color: Colors.white38)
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
