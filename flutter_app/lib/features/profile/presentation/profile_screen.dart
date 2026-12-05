import '../../economy/presentation/widgets/inventory_panel.dart';
import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../stats/application/stats_provider.dart';
import '../../stats/domain/stats_model.dart';
import '../../progression/application/progression_provider.dart';
import '../../progression/domain/player_level.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/presentation/widgets/player_profile_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);
    final playerLevel = ref.watch(playerLevelProvider);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: const Text('PERFIL', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        centerTitle: true,
      ),
      body: CandySheet(
        colors: const [Color(0xFF2A7BD6), Color(0xFF6B3FC4), Color(0xFFB83B7E)],
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (stats) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    _PlayerHeader(playerLevel: playerLevel, stats: stats)
                        .animate()
                        .fade()
                        .slideY(begin: -0.1),
                    const SizedBox(height: 20),
                    const InventoryPanel(),
                    const SizedBox(height: 20),
                    _StatsSection(stats: stats).animate().fade(delay: 200.ms),
                    const SizedBox(height: 20),
                    _ProgressSection(stats: stats, playerLevel: playerLevel)
                        .animate()
                        .fade(delay: 300.ms),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Player Header ──────────────────────────────────────────────────────────

class _PlayerHeader extends ConsumerWidget {
  final PlayerLevel playerLevel;
  final GameStats stats;

  const _PlayerHeader({required this.playerLevel, required this.stats});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarInv = ref.watch(avatarInventoryProvider);

    return CandyPanel(
      accent: CandyColors.gold,
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            PlayerProfileAvatar(
              avatarId: avatarInv.selectedAvatarId,
              frameId: avatarInv.selectedFrameId,
              size: 112,
            ),
            const SizedBox(height: 10),
            CandyBanner(playerLevel.title, fontSize: 16),
            const SizedBox(height: 10),
            Text('NIVEL ${playerLevel.level}',
                style: const TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: candyTextShadow)),
            Text('${playerLevel.totalXp} XP total',
                style: const TextStyle(fontSize: 14, color: CandyColors.gold)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: playerLevel.progress),
                duration: const Duration(milliseconds: 600),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 14,
                  backgroundColor: Colors.black26,
                  color: CandyColors.green,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text('${playerLevel.currentXp} / ${playerLevel.xpForNext} XP',
                style: const TextStyle(fontSize: 12, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Lays [children] out in columns of at least 150 px.
class _Grid extends StatelessWidget {
  final List<Widget> children;
  const _Grid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth / 160).floor().clamp(2, 4);
        final width = (box.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final c in children) SizedBox(width: width, child: c)],
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _Figure(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, CandyColors.darken(color, 0.35)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [BoxShadow(color: CandyColors.darken(color, 0.6), offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 26, shadows: candyTextShadow),
          Text(value,
              style: const TextStyle(
                  fontFamily: CandyFonts.display,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: candyTextShadow)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white, shadows: candyTextShadow)),
        ],
      ),
    );
  }
}

// ── Stats Section ──────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  final GameStats stats;
  const _StatsSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CandyBanner('ESTADÍSTICAS', color: CandyColors.blue, fontSize: 16),
        const SizedBox(height: 14),
        _Grid(children: [
          _Figure('Victorias', '${stats.gamesWon}', Icons.emoji_events, CandyColors.green),
          _Figure('Derrotas', '${stats.gamesLost}', Icons.heart_broken, CandyColors.red),
          _Figure('Winrate', '${(stats.winRate * 100).toStringAsFixed(1)}%', Icons.pie_chart,
              CandyColors.blue),
          _Figure('Racha máxima', '${stats.bestWinStreak}', Icons.local_fire_department,
              CandyColors.orange),
          _Figure('Victorias perfectas', '${stats.perfectVictories}', Icons.auto_awesome,
              CandyColors.purple),
          _Figure('Pistas usadas', '${stats.hintsUsed}', Icons.lightbulb, const Color(0xFFD99A00)),
          _Figure('Combo máximo', '${stats.maxCombo}', Icons.bolt, CandyColors.pink),
          _Figure('Notas usadas', '${stats.totalNoteUsage}', Icons.edit, const Color(0xFF12A3A3)),
        ]),
      ],
    );
  }
}

// ── Progress Section (per-difficulty completion) ──────────────────────────

class _ProgressSection extends StatelessWidget {
  final GameStats stats;
  final PlayerLevel playerLevel;
  const _ProgressSection({required this.stats, required this.playerLevel});

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('easy', 'Fácil', CandyColors.green),
      ('intermediate', 'Medio', CandyColors.blue),
      ('hard', 'Difícil', Color(0xFFD99A00)),
      ('expert', 'Experto', CandyColors.orange),
      ('evil', 'Malvado', CandyColors.red),
    ];

    return Column(
      children: [
        const CandyBanner('PROGRESIÓN', color: CandyColors.green, fontSize: 16),
        const SizedBox(height: 10),
        const Text('Victorias en clásico y desafío diario',
            style: TextStyle(fontSize: 12, color: Colors.white)),
        const SizedBox(height: 10),
        _Grid(children: [
          for (final (key, label, color) in rows)
            _Figure(
              label,
              '${stats.winsByDifficulty[key] ?? 0}',
              (stats.winsByDifficulty[key] ?? 0) > 0 ? Icons.check_circle : Icons.circle_outlined,
              color,
            ),
          const _Figure('???', '???', Icons.lock, CandyColors.disabled),
        ]),
      ],
    );
  }
}
