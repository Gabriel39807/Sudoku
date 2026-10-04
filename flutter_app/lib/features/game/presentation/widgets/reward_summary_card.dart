import 'package:flutter/material.dart';
import '../../../../ui/currency/currency_assets.dart';
import '../../../../ui/currency/currency_type.dart';
import '../../../campaign/domain/adventure_content.dart';
import '../../../economy/domain/economy_config.dart';
import '../../../economy/domain/game_reward_calculator.dart';
import '../../../progression/domain/daily_mission.dart';
import '../../../progression/domain/level_up_grant.dart';
import '../../../progression/presentation/reward_chips.dart';

/// What a won game paid, for the victory screen: the XP, gems and tokens of the
/// game itself, then the levels it gained and the missions it completed (each
/// with what they paid).
class RewardSummaryCard extends StatelessWidget {
  final GameReward reward;
  final List<LevelUpGrant> levelUps;
  final List<DailyMission> missions;
  final Color accentColor;

  /// What the game did to the perfect-win streak (not the daily streak), when
  /// it is worth showing.
  final PerfectStreakResult? perfectStreak;

  const RewardSummaryCard({
    super.key,
    required this.reward,
    this.levelUps = const [],
    this.missions = const [],
    required this.accentColor,
    this.perfectStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: accentColor.withValues(alpha: 0.12), blurRadius: 18, spreadRadius: 1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RECOMPENSAS',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold, color: accentColor),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _RewardTile(
                  icon: Icons.bolt,
                  color: Colors.greenAccent.shade200,
                  label: 'XP',
                  amount: reward.xp,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RewardTile(
                  icon: CurrencyAssets.iconFor(CurrencyType.gems),
                  color: CurrencyAssets.colorFor(CurrencyType.gems),
                  label: 'GEMAS',
                  amount: reward.gems,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RewardTile(
                  icon: CurrencyAssets.iconFor(CurrencyType.tokens),
                  color: CurrencyAssets.colorFor(CurrencyType.tokens),
                  label: 'FICHAS',
                  amount: reward.tokens,
                ),
              ),
            ],
          ),
          if (reward.perfect) ...[
            const SizedBox(height: 12),
            _BonusNote(
              text: 'Partida perfecta: +${(EconomyConfig.gamePerfectGemBonus * 100).round()}% gemas y '
                  '+${EconomyConfig.gamePerfectBonusTokens} ficha',
              color: accentColor,
            ),
          ],
          if (_streakNote(perfectStreak) case final note?) ...[
            const SizedBox(height: 8),
            _BonusNote(text: note, color: accentColor),
          ],
          for (final grant in levelUps) ...[
            const SizedBox(height: 12),
            _LevelUpRow(grant: grant, accentColor: accentColor),
          ],
          for (final mission in missions) ...[
            const SizedBox(height: 12),
            _MissionRow(mission: mission),
          ],
        ],
      ),
    );
  }
}

/// Text about the perfect-win streak, or null when there is nothing to say.
String? _streakNote(PerfectStreakResult? result) {
  if (result == null) return null;
  if (result.broken) return 'Racha perfecta rota (llevabas ${result.streakBefore})';
  if (result.streakAfter == 0) return null;
  final multiplier = result.gemMultiplierApplied;
  final bonus = multiplier > 1 ? ' · gemas x${multiplier.toStringAsFixed(2)}' : '';
  return 'Racha perfecta: ${result.streakAfter}$bonus';
}

class _RewardTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int amount;

  const _RewardTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 26, color: color),
          const SizedBox(height: 6),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: amount),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '+$value',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, letterSpacing: 1.5, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class _BonusNote extends StatelessWidget {
  final String text;
  final Color color;

  const _BonusNote({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.auto_awesome, size: 14, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.9))),
        ),
      ],
    );
  }
}

class _LevelUpRow extends StatelessWidget {
  final LevelUpGrant grant;
  final Color accentColor;

  const _LevelUpRow({required this.grant, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.arrow_circle_up, size: 20, color: accentColor),
              const SizedBox(width: 8),
              Text(
                '¡NIVEL ${grant.level}!',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final line in grant.summaryLines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Text(line, style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ),
          for (final cosmetic in grant.cosmetics)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Text(
                'Desbloqueaste: ${cosmetic.name} (${cosmetic.rarity.label})',
                style: TextStyle(fontSize: 12, color: cosmetic.rarity.color),
              ),
            ),
        ],
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  final DailyMission mission;

  const _MissionRow({required this.mission});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 16, color: Colors.greenAccent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Misión: ${mission.title}',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        RewardChips(
          xp: mission.xpReward,
          gems: mission.gemsReward,
          tokens: mission.tokensReward,
          fontSize: 10,
        ),
      ],
    );
  }
}
