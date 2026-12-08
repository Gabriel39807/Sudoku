import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/candy.dart';
import '../application/progression_provider.dart';
import '../domain/daily_mission.dart';
import 'reward_chips.dart';
import '../../../l10n/l10n.dart';

/// Today's missions: what to do, how far along they are and what they pay.
class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen> {
  @override
  void initState() {
    super.initState();
    // A new day may have started since the app was opened.
    Future.microtask(() {
      if (mounted) ref.read(missionsProvider.notifier).reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final missions = ref.watch(missionsProvider);
    final done = missions.where((m) => m.completed).length;

    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(context.l10n.progressionMisiones, color: CandyColors.orange, fontSize: 18)), centerTitle: true),
      body: CandySheet(
        colors: const [Color(0xFFE8663D), Color(0xFFB03A8C), Color(0xFF4A3FB8)],
        child: missions.isEmpty
            ? const _Empty()
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _Summary(done: done, total: missions.length),
                      const SizedBox(height: 16),
                      for (var i = 0; i < missions.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _MissionCard(mission: missions[i])
                              .animate()
                              .fade(delay: (i * 90).ms)
                              .slideX(begin: i.isEven ? -0.08 : 0.08),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hourglass_empty, size: 56, color: Colors.white),
            SizedBox(height: 12),
            CandyBanner(context.l10n.progressionNoHayMisionesHoy),
            SizedBox(height: 12),
            Text(context.l10n.progressionVuelveMananaParaNuevos, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int done;
  final int total;
  const _Summary({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CandyBanner(context.l10n.progressionMisionesDiarias, color: CandyColors.orange),
        const SizedBox(height: 10),
        Text(context.l10n.progressionCompletaDesafiosParaGanar,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.white, shadows: candyTextShadow),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < total; i++)
              Icon(
                Icons.star_rounded,
                size: 44,
                color: i < done ? CandyColors.gold : Colors.white30,
                shadows: candyTextShadow,
              ),
          ],
        ),
        Text(context.l10n.progressionDeCompletadas(done, total),
          style: TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            shadows: candyTextShadow,
          ),
        ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  final DailyMission mission;
  const _MissionCard({required this.mission});

  @override
  Widget build(BuildContext context) {
    final done = mission.completed;
    final (color, label) = switch (mission.difficulty) {
      MissionDifficulty.easy => (CandyColors.green,  context.l10n.gameFacil),
      MissionDifficulty.medium => (CandyColors.blue,  context.l10n.gameMedio),
      MissionDifficulty.hard => (CandyColors.purple,  context.l10n.gameDificil),
      MissionDifficulty.elite => (CandyColors.orange,  context.l10n.progressionElite),
    };
    final icon = switch (mission.id) {
      'play_three' => Icons.sports_esports,
      'perfect_win' => Icons.auto_awesome,
      'no_hints' => Icons.visibility_off,
      'solve_50' => Icons.grid_on,
      'zero_errors' => Icons.verified,
      'three_combos' => Icons.bolt,
      _ => Icons.emoji_events,
    };

    return CandyPanel(
      accent: done ? CandyColors.gold : color,
      tinted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [CandyColors.lighten(color), color]),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(done ? Icons.check_rounded : icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(mission.description,
                        style: const TextStyle(fontSize: 13, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: mission.ratio,
              minHeight: 12,
              backgroundColor: Colors.black26,
              color: done ? CandyColors.gold : CandyColors.lighten(color, 0.2),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('${mission.progress} / ${mission.target}',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x66200A52),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: RewardChips(
                      xp: mission.xpReward,
                      gems: mission.gemsReward,
                      tokens: mission.tokensReward,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (done)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(context.l10n.progressionCompletada,
                  style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontWeight: FontWeight.w800,
                      color: CandyColors.gold)),
            ),
        ],
      ),
    );
  }
}
