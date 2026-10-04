import 'package:flutter/material.dart';
import '../../domain/wheel_reward.dart';

// ── Result overlay ─────────────────────────────────────────────────────

class ResultOverlay extends StatelessWidget {
  final WheelReward reward;
  final bool claimed;
  final AnimationController popupCtrl;
  final VoidCallback onClaim;
  final VoidCallback onContinue;

  const ResultOverlay({
    super.key,
    required this.reward, required this.claimed, required this.popupCtrl,
    required this.onClaim, required this.onContinue,
  });

  Color _rarityColor() => switch (reward.rarity) {
    RewardRarity.common => Colors.greenAccent,
    RewardRarity.medium => Colors.purpleAccent,
    RewardRarity.rare => Colors.orangeAccent,
    RewardRarity.jackpot => Colors.amber,
  };

  @override
  Widget build(BuildContext context) {
    final rc = _rarityColor();
    return Material(
      color: Colors.black87,
      child: AnimatedBuilder(
        animation: popupCtrl,
        builder: (context, _) {
          final scale = 0.3 + popupCtrl.value * 0.7;
          final opacity = popupCtrl.value;
          return Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: scale,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!reward.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: rc.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: rc.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            reward.rarity == RewardRarity.jackpot ? 'JACKPOT!' : 'RECOMPENSA',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: rc),
                          ),
                        ),
                      const SizedBox(height: 24),
                      if (reward.isEmpty)
                        const Icon(Icons.sentiment_neutral, size: 56, color: Colors.white38)
                      else
                        Text(reward.icon, style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 12),
                      Text('+${reward.amount}',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(reward.label, style: TextStyle(fontSize: 14, color: rc.withValues(alpha: 0.8))),
                      const SizedBox(height: 28),
                      if (!reward.isEmpty && !claimed)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onClaim,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: rc, foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 8, shadowColor: rc.withValues(alpha: 0.5),
                            ),
                            child: const Text('RECOGER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 3)),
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
                              Text('RECOGIDO', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, letterSpacing: 2)),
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
                              child: const Text('CONTINUAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                            ),
                          ),
                        ),
                    ],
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
