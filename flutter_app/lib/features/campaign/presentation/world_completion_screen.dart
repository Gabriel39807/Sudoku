import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../domain/adventure_content.dart';
import '../../../shared/widgets/candy.dart';
import '../domain/chest.dart';
import 'widgets/chest_reward_lines.dart';
import 'widgets/chest_show.dart';
import 'world_background.dart';
import '../../../l10n/l10n.dart';

class WorldCompletionScreen extends StatefulWidget {
  final BiomeConfig biome;
  final int stageNum;

  /// What the crown chest of the world really gave.
  final ChestResult result;

  const WorldCompletionScreen({
    super.key,
    required this.biome,
    required this.stageNum,
    required this.result,
  });

  @override
  State<WorldCompletionScreen> createState() => _WorldCompletionScreenState();
}

class _WorldCompletionScreenState extends State<WorldCompletionScreen> {
  final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    _confetti.play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(widget.biome.accentColor);

    return Material(
      color: const Color(0xFF1B0F3D),
      child: Stack(
        children: [
          Positioned.fill(child: WorldScenery(stageNum: widget.stageNum)),
          // Dims the landscape so the chest and its rewards stand out.
          const Positioned.fill(child: ColoredBox(color: Color(0x661B0F3D))),
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(child: CandyBanner(context.l10n.campaignMundoCompletado, fontSize: 24)),
                        const SizedBox(height: 8),
                        Text('${widget.biome.icon} ${widget.biome.name}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontFamily: CandyFonts.display,
                                fontSize: 22,
                                color: Colors.white,
                                shadows: candyTextShadow)),
                        ChestShow(
                          type: ChestType.completion,
                          lines: chestRewardLines(widget.result),
                          buttonLabel: context.l10n.menuContinuar,
                          onDone: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [accent, CandyColors.pink, CandyColors.gold, Colors.white],
              numberOfParticles: 40,
              maxBlastForce: 30,
              minBlastForce: 5,
              gravity: 0.08,
            ),
          ),
        ],
      ),
    );
  }
}
