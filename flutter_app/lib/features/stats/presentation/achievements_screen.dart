import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/achievement.dart';
import '../../../l10n/l10n.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementsProvider);
    final all = AchievementRegistry.all();
    final list = achievements.values.toList()
      ..sort((a, b) {
        if (a.unlocked != b.unlocked) return a.unlocked ? 1 : -1;
        return a.id.compareTo(b.id);
      });

    final unlockedCount = list.where((a) => a.unlocked).length;
    final totalCount = all.length;
    final completionPct = totalCount > 0 ? unlockedCount / totalCount : 0.0;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(context.l10n.statsLogros, color: CandyColors.orange, fontSize: 18)),
        centerTitle: true,
      ),
      body: CandySheet(
        colors: const [Color(0xFF1E8E9E), Color(0xFF4A45B8), Color(0xFF9B3C9E)],
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _Summary(unlocked: unlockedCount, total: totalCount, ratio: completionPct),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final columns = box.maxWidth >= 640 ? 2 : 1;
                  final width = (box.maxWidth - 32 - (columns - 1) * 12) / columns;
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: (list.length / columns).ceil(),
                    itemBuilder: (context, row) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = row * columns;
                              i < (row + 1) * columns && i < list.length;
                              i++) ...[
                            if (i % columns != 0) const SizedBox(width: 12),
                            SizedBox(
                              width: width,
                              child: _AchievementTile(achievement: list[i], index: i),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int unlocked;
  final int total;
  final double ratio;
  const _Summary({required this.unlocked, required this.total, required this.ratio});

  @override
  Widget build(BuildContext context) {
    return CandyPanel(
      accent: CandyColors.gold,
      child: Row(
        children: [
          const Icon(Icons.emoji_events, size: 52, color: CandyColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$unlocked / $total',
                    style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 12,
                    backgroundColor: Colors.black26,
                    color: CandyColors.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text('${(ratio * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                  fontFamily: CandyFonts.display,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: CandyColors.gold)),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final Achievement achievement;
  final int index;

  const _AchievementTile({required this.achievement, required this.index});

  static const _palette = [
    CandyColors.pink,
    CandyColors.blue,
    CandyColors.green,
    CandyColors.orange,
    CandyColors.purple,
    CandyColors.red,
  ];

  Color _rarityColor() => switch (achievement.rarity) {
        'legendario' => CandyColors.orange,
         'épico' => CandyColors.purple,
        'raro' => CandyColors.blue,
         'poco común' => CandyColors.green,
        _ => CandyColors.disabled,
      };

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;
    final isHidden = achievement.hidden && !unlocked;
    final color = unlocked ? CandyColors.gold : _palette[index % _palette.length];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [CandyColors.darken(color, 0.2), CandyColors.darken(color, 0.55)],
        ),
        border: Border.all(color: CandyColors.lighten(color, 0.2), width: unlocked ? 3 : 1.5),
        boxShadow: const [BoxShadow(color: Color(0x55200A52), offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            key: const ValueKey('achievement-medal'),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [CandyColors.lighten(color), color],
              ),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              isHidden ? Icons.help_outline : Icons.emoji_events,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isHidden ? '???' : achievement.title,
                    style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                Text(
                  isHidden ? context.l10n.statsSigueJugandoParaDescubrir : achievement.description,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: unlocked ? 1 : achievement.ratio,
                    minHeight: 8,
                    backgroundColor: Colors.black26,
                    color: CandyColors.lighten(color, 0.15),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _rarityColor(),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(achievement.rarity,
                          style: const TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    const Spacer(),
                    if (unlocked)
                      const Icon(Icons.check_circle, size: 20, color: CandyColors.gold)
                    else
                      Text('${(achievement.ratio * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
