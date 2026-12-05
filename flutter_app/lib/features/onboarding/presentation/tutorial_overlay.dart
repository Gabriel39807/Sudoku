import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/widgets/candy.dart';

class TutorialOverlay extends StatelessWidget {
  final int level;
  final VoidCallback? onDismiss;

  const TutorialOverlay({super.key, required this.level, this.onDismiss});

  static const lessons = {
    1: _TutorialLesson(
      title: 'Coloca un número',
      text: 'Toca una celda vacía,\nluego el número en el teclado.',
      mentorTip: 'Bien.',
    ),
    2: _TutorialLesson(
      title: 'Filas y columnas',
      text: 'Cada número aparece\nuna vez por fila y columna.',
      mentorTip: 'Las líneas guían el camino.',
    ),
    3: _TutorialLesson(
      title: 'Bloques',
      text: 'También una vez por\ncada bloque 2×2.',
      mentorTip: 'El bloque completa la regla.',
    ),
    4: _TutorialLesson(
      title: 'Notas',
      text: 'Usa notas para marcar\nposibles candidatos.',
      mentorTip: 'Anotar es pensar.',
    ),
    5: _TutorialLesson(
      title: 'Flujo completo',
      text: 'Combina todo:\nnotas, filas, bloques.',
      mentorTip: 'Ahora entiendes el patrón.',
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
