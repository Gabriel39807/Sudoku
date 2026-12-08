import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../domain/campaign_level.dart';
import '../../../../../l10n/l10n.dart';

class NextLevelPreview extends StatelessWidget {
  final int currentLevel;
  final int nextLevel;
  final String nextChapterName;
  final CampaignStage nextStage;
  final bool isBossNext;

  const NextLevelPreview({super.key, 
    required this.currentLevel,
    required this.nextLevel,
    required this.nextChapterName,
    required this.nextStage,
    this.isBossNext = false,
  });

  @override
  Widget build(BuildContext context) {
    final variantName = switch (nextStage.variant.boardSize) {
      4 => context.l10n.campaignMiniSudoku,
      6 => context.l10n.campaignSudoku66,
      8 => context.l10n.campaignSudoku88,
      _ => context.l10n.campaignSudokuClasico,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isBossNext
              ? [Colors.red.withValues(alpha: 0.1), Colors.orange.withValues(alpha: 0.05)]
              : [const Color(0xFFFFD700).withValues(alpha: 0.08), Colors.amber.withValues(alpha: 0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBossNext
              ? Colors.red.withValues(alpha: 0.2)
              : const Color(0xFFFFD700).withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.campaignProximo,
                  style: TextStyle(
                    fontSize: 9, fontWeight: FontWeight.bold,                    color: isBossNext ? Colors.orange.shade300 : const Color(0xFFFFD700).withValues(alpha: 0.6),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.campaignNivel3(nextLevel),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(variantName,
                    style: const TextStyle(fontSize: 10, color: Colors.white54)),
              ),
              if (isBossNext) ...[
                const SizedBox(width: 6),
                Icon(Icons.whatshot, size: 14, color: Colors.orange.shade400),
              ],
            ],
          ),
          if (nextChapterName != context.l10n.campaignNuevoNivel) ...[
            const SizedBox(height: 4),
            Text(nextChapterName,
                style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.35))),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${currentLevel.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.3))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward, size: 12, color: Colors.white.withValues(alpha: 0.2)),
              ),
              Text('${nextLevel.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ],
      ),
    ).animate().fade(delay: 600.ms, duration: 400.ms).slideY(begin: 0.15, delay: 600.ms, duration: 400.ms);
  }
}

class StageCompleteNotice extends StatelessWidget {
  final String stageName;
  const StageCompleteNotice({super.key, required this.stageName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.withValues(alpha: 0.15), Colors.green.withValues(alpha: 0.05)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 20, color: Colors.greenAccent),
          const SizedBox(width: 10),
          Text(context.l10n.campaignCompletado(stageName),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        ],
      ),
    ).animate().fade(delay: 700.ms, duration: 400.ms).scale(delay: 700.ms, begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack);
  }
}


class ChapterCompletionBadge extends StatelessWidget {
  final int chapterNumber;
  final String chapterName;
  const ChapterCompletionBadge({super.key, required this.chapterNumber, required this.chapterName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.withValues(alpha: 0.15), Colors.orange.withValues(alpha: 0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.card_giftcard, size: 20, color: Colors.amber),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.campaignCapituloCompletado(chapterNumber),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold,                      color: Colors.amber.withValues(alpha: 0.7))),
              Text(chapterName,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ],
      ),
    ).animate().fade(delay: 800.ms, duration: 500.ms).scale(delay: 800.ms, begin: const Offset(0.7, 0.7), curve: Curves.easeOutBack);
  }
}
