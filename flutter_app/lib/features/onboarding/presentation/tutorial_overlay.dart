import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/widgets/candy.dart';
import '../../../l10n/l10n.dart';

class TutorialOverlay extends StatelessWidget {
  final int level;
  final VoidCallback? onDismiss;

  const TutorialOverlay({super.key, required this.level, this.onDismiss});

  static Map<int, _TutorialLesson> get lessons => {
    1: _TutorialLesson(
      title: currentL10n.onboardingColocaUnNumero,
      text: currentL10n.onboardingTocaUnaCeldaVacia,
      mentorTip:  currentL10n.onboardingBien,
    ),
    2: _TutorialLesson(
      title: currentL10n.onboardingFilasYColumnas,
      text: currentL10n.onboardingCadaNumeroApareceUna,
      mentorTip:  currentL10n.onboardingLasLineasGuianEl,
    ),
    3: _TutorialLesson(
      title: currentL10n.onboardingBloques,
      text: currentL10n.onboardingTambienUnaVezPor,
      mentorTip:  currentL10n.onboardingElBloqueCompletaLa,
    ),
    4: _TutorialLesson(
      title: currentL10n.onboardingNotas,
      text: currentL10n.onboardingUsaNotasParaMarcar,
      mentorTip:  currentL10n.onboardingAnotarEsPensar,
    ),
    5: _TutorialLesson(
      title: currentL10n.onboardingFlujoCompleto,
      text: currentL10n.onboardingCombinaTodoNotasFilas,
      mentorTip:  currentL10n.onboardingAhoraEntiendesElPatron,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final lesson = lessons[level];
    if (lesson == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => onDismiss?.call(),
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        child: Stack(
          children: [
            // Spotlight hole
            Center(
              child: Container(
                width: 200, height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.95),
                      blurRadius: 80,
                      spreadRadius: 40,
                    ),
                  ],
                ),
              ),
            ),
            // Lesson card at bottom
            Positioned(
              left: 0, right: 0, bottom: 140,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: CandyPanel(
                    accent: CandyColors.pink,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(child: CandyBanner(lesson.title, fontSize: 18)),
                        const SizedBox(height: 12),
                        Text(lesson.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, height: 1.4, color: Colors.white)),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome, size: 16, color: CandyColors.gold),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(lesson.mentorTip,
                                  style: const TextStyle(
                                      fontSize: 13, color: CandyColors.gold, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialLesson {
  final String title;
  final String text;
  final String mentorTip;

  const _TutorialLesson({
    required this.title,
    required this.text,
    required this.mentorTip,
  });
}
