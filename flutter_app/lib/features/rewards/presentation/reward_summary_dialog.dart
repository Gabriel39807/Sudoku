import 'dart:math' as math;

import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cosmetics/application/avatar_inventory_provider.dart';
import '../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../cosmetics/domain/unlock_reward.dart';
import '../../../l10n/l10n.dart';

/// Full screen with everything earned at once, one card per reward.
class RewardSummaryDialog extends StatelessWidget {
  final List<UnlockReward> rewards;
  const RewardSummaryDialog({super.key, required this.rewards});

  /// Cards shown at once; the rarest first, so the best is never hidden.
  static const _shown = 12;

  @override
  Widget build(BuildContext context) {
    final best = rewards
        .map((r) => r.rarity)
        .reduce((a, b) => a.index >= b.index ? a : b);
    final top = rewards.length <= _shown
        ? rewards
        : ([...rewards]..sort((a, b) => b.rarity.index - a.rarity.index)).sublist(0, _shown);
    return Dialog.fullscreen(
      child: CandyBackdrop(
        color: Color.lerp(best.color, CandyColors.purple, 0.55)!,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RewardRays(color: best.color),
            SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                CandyBanner(
                  rewards.length == 1 ? context.l10n.rewardsNuevoDesbloqueo : context.l10n.rewardsDesbloqueos(rewards.length),
                  fontSize: 24,
                ).animate().fade(duration: 300.ms).slideY(begin: 0.3, end: 0),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (var i = 0; i < top.length; i++)
                            _RewardTile(reward: top[i])
                                .animate(delay: (120 * i).ms)
                                .fade(duration: 300.ms)
                                .scale(
                                  begin: const Offset(0.85, 0.85),
                                  curve: Curves.easeOutBack,
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (rewards.length > top.length) ...[
                  Text(context.l10n.rewardsMasEnTuArmario(rewards.length - top.length),
                      style: TextStyle(
                          fontFamily: CandyFonts.display, fontSize: 18, color: Colors.white, shadows: candyTextShadow)),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: 320,
                  child: CandyButton(
                    label: context.l10n.menuContinuar,
                    height: 60,
                    fontSize: 22,
                    expand: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
          ],
        ),
      ),
    );
  }
}

/// A slow sunburst and falling confetti behind the prizes.
class RewardRays extends StatefulWidget {
  final Color color;
  const RewardRays({super.key, required this.color});

  @override
  State<RewardRays> createState() => _RewardRaysState();
}

class _RewardRaysState extends State<RewardRays> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(seconds: 9));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _RaysPainter(widget.color, _turn))));
}

class _RaysPainter extends CustomPainter {
  final Color color;
  final Animation<double> turn;
  _RaysPainter(this.color, this.turn) : super(repaint: turn);

  static const _confetti = [CandyColors.gold, CandyColors.pink, CandyColors.blue, CandyColors.green];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.45);
    final reach = size.longestSide;
    final ray = Paint()..color = Color.lerp(color, Colors.white, 0.6)!.withValues(alpha: 0.12);
    for (var i = 0; i < 14; i++) {
      final a = (i + turn.value) * math.pi / 7;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + math.cos(a - 0.1) * reach, center.dy + math.sin(a - 0.1) * reach)
          ..lineTo(center.dx + math.cos(a + 0.1) * reach, center.dy + math.sin(a + 0.1) * reach)
          ..close(),
        ray,
      );
    }
    for (var i = 0; i < 36; i++) {
      final x = (i * 97 % 360) / 360 * size.width + math.sin((turn.value * 4 + i) * math.pi) * 8;
      final y = ((turn.value * (1 + i % 3) + i * 0.137) % 1) * size.height;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(turn.value * math.pi * (6 + i % 5));
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -6, 8, 12), const Radius.circular(2)),
        Paint()..color = _confetti[i % _confetti.length].withValues(alpha: 0.75),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}

class _RewardTile extends ConsumerStatefulWidget {
  final UnlockReward reward;
  const _RewardTile({required this.reward});

  @override
  ConsumerState<_RewardTile> createState() => _RewardTileState();
}

class _RewardTileState extends ConsumerState<_RewardTile> {
  bool _equipped = false;

  /// How to equip this reward, or null when it is not something to wear.
  Future<void> Function()? get _equip {
    final id = widget.reward.cosmeticId;
    return switch (widget.reward.type) {
      RewardType.background => () =>
          ref.read(cosmeticInventoryProvider.notifier).equipBackground(id),
      RewardType.avatar => () =>
          ref.read(avatarInventoryProvider.notifier).selectAvatar(id),
      RewardType.frame => () =>
          ref.read(avatarInventoryProvider.notifier).selectFrame(id),
      RewardType.boardFrame || RewardType.achievement || RewardType.levelUp => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final reward = widget.reward;
    final rarity = reward.rarity;
    final lines = (reward.metadata?['lines'] as List?)?.cast<String>() ?? const <String>[];
    final equip = _equip;

    return SizedBox(
      width: 240,
      child: CandyPanel(
      accent: rarity.color,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 120,
            child: FittedBox(fit: BoxFit.scaleDown, child: RewardPreview(reward)),
          ),
          const SizedBox(height: 12),
          Text(
            reward.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              color: CandyColors.darken(rarity.color, 0.15),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              rarity.label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
          if (reward.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              reward.description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.white),
            ),
          ],
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                line,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          if (equip != null) ...[
            const SizedBox(height: 12),
            CandyButton(
              label: _equipped ? context.l10n.rewardsEquipado : context.l10n.rewardsEquipar,
              color: CandyColors.blue,
              height: 46,
              fontSize: 16,
              onPressed: _equipped
                  ? null
                  : () async {
                      await equip();
                      if (mounted) setState(() => _equipped = true);
                    },
            ),
          ],
        ],
      ),
      ),
    );
  }
}
