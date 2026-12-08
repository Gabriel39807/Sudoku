import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/candy.dart';
import '../application/adventure_provider.dart';
import '../application/campaign_provider.dart';
import '../domain/chest.dart';
import 'chest_modal.dart';
import 'widgets/chest_art.dart';
import 'widgets/chest_aura.dart';
import 'widgets/chest_show.dart' show CandyBurst;
import 'widgets/kawaii_chest.dart';
import 'widgets/wiggle.dart';
import '../../../l10n/l10n.dart';

/// Celebrates the chests reached by leaving [level] and offers to open them.
/// The crown chest is left to the celebration of the world.
Future<void> offerChests(BuildContext context, WidgetRef ref, int level) async {
  final adventure = ref.read(adventureProvider.notifier);
  await ref.read(campaignProvider.notifier).ready;
  await adventure.ready;
  for (final chest in chestsAtLevel(level)) {
    if (!context.mounted) return;
    if (chest.type == ChestType.completion ||
        !chestReady(chest, ref.read(campaignProvider)) ||
        adventure.isChestClaimed(chest.id)) {
      continue;
    }
    final open = await Navigator.of(context).push<bool>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => ChestUnlockScreen(type: chest.type),
    ));
    if (open != true) continue;
    final result = await adventure.claimChest(chest.id);
    if (result == null || !context.mounted) continue;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => ChestOpenModal(chest: chest, result: result),
    ));
  }
}

/// The padlock shakes, breaks and the chest is yours. Pops true to open it now.
class ChestUnlockScreen extends StatefulWidget {
  final ChestType type;

  const ChestUnlockScreen({super.key, required this.type});

  @override
  State<ChestUnlockScreen> createState() => _ChestUnlockScreenState();
}

/// Moment of the animation, 0..1, at which the padlock breaks.
const _breakAt = 0.55;

class _ChestUnlockScreenState extends State<ChestUnlockScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _show =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool _felt = false;

  @override
  void initState() {
    super.initState();
    _show.addListener(() {
      if (_felt || _show.value < _breakAt) return;
      _felt = true;
      HapticFeedback.heavyImpact();
    });
    _show.forward();
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  double _part(double from, double to) => ((_show.value - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final color = chestColorFor(widget.type);
    final size = math.min(MediaQuery.sizeOf(context).shortestSide * 0.5, 240.0);

    return Material(
      color: const Color(0xFF1B0F3D),
      child: CandyBackdrop(
        color: Color.lerp(color, CandyColors.purple, 0.55)!,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AnimatedBuilder(
                  animation: _show,
                  builder: (context, _) {
                    final arrive = Curves.elasticOut.transform(_part(0, 0.35));
                    final strain = _part(0.2, _breakAt);
                    final broken = _show.value >= _breakAt;
                    final fall = _part(_breakAt, 0.85);
                    final title = Curves.elasticOut.transform(_part(_breakAt, 0.9));

                    Widget chest = ChestArt(type: widget.type, size: size);
                    chest = broken
                        ? ChestAura(type: widget.type, size: size, child: Wiggle(strong: true, child: chest))
                        : Transform.rotate(angle: math.sin(_show.value * 110) * 0.09 * strain, child: chest);

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 62,
                          child: Transform.scale(
                            scale: broken ? title : 0,
                            child: FittedBox(
                              child: CandyBanner(context.l10n.campaignCofreDesbloqueado, color: CandyColors.orange),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Transform.scale(
                          scale: arrive,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CandyBurst(progress: _part(_breakAt, 1), color: color),
                                ),
                              ),
                              chest,
                              // The padlock strains, jumps off and falls.
                              if (fall < 1)
                                Positioned(
                                  bottom: size * 0.06,
                                  child: Transform.translate(
                                    offset: Offset(fall * size * 0.5, fall * fall * size * 1.2 - fall * size * 0.4),
                                    child: Transform.rotate(
                                      angle: broken ? fall * 4 : math.sin(_show.value * 160) * 0.25 * strain,
                                      child: Opacity(
                                        opacity: 1 - fall,
                                        child: Icon(
                                          broken ? Icons.lock_open_rounded : Icons.lock_rounded,
                                          size: size * 0.38,
                                          color: CandyColors.gold,
                                          shadows: candyTextShadow,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Visibility(
                          visible: broken,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Column(
                            children: [
                              CandyButton(
                                label: context.l10n.campaignAbrirAhora,
                                height: 60,
                                expand: true,
                                onPressed: () => Navigator.pop(context, true),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(context.l10n.campaignMasTarde,
                                    style: TextStyle(
                                        fontFamily: CandyFonts.display, fontSize: 15, color: Colors.white70)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
