import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/lesson.dart';
import '../domain/lesson_category.dart';
import '../domain/learning_progress.dart';
import '../data/lesson_catalog.dart';
import '../application/learning_provider.dart';

class AcademyScreen extends ConsumerWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(learningProvider);
    final notifier = ref.read(learningProvider.notifier);
    final completed = notifier.completedCount;
    final total = notifier.totalCount;
    final ratio = total > 0 ? completed / total : 0.0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_stories, size: 28),
                        const SizedBox(width: 10),
                        Text(
                          'ACADEMIA SUDOKU',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completed / $total técnicas dominadas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ).animate().fade(duration: 300.ms).slideY(begin: -0.1),
              ),
            ),
            ...LessonCategory.values.map((cat) => _CategorySection(
              category: cat,
              techniques: LessonTechniqueRegistry.byCategory(cat),
              progress: progress,
              isUnlockedCallback: (t) => notifier.isUnlocked(t.id),
            )),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  final LessonCategory category;
  final List<LessonTechnique> techniques;
  final Map<String, LessonProgress> progress;
  final bool Function(LessonTechnique) isUnlockedCallback;

  const _CategorySection({
    required this.category,
    required this.techniques,
    required this.progress,
    required this.isUnlockedCallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(category.color);
    final catCompleted = techniques.where((t) => progress[t.id]?.completed ?? false).length;

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  category.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: color,
                  ),
                ),
                const Spacer(),
                Text(
                  '$catCompleted/${techniques.length}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          ...techniques.map((t) {
            final p = progress[t.id];
            final completed = p?.completed ?? false;
            return LessonTile(
              lesson: t,
              completed: completed,
              unlocked: isUnlockedCallback(t),
            );
          }),
        ],
      ),
    );
  }
}

class LessonTile extends ConsumerWidget {
  final LessonTechnique lesson;
  final bool completed;
  final bool unlocked;

  const LessonTile({
    super.key,
    required this.lesson,
    required this.completed,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasBoard = lesson.hasInteractiveBoard;
    final catColor = Color(lesson.category.color);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      child: InkWell(
        onTap: unlocked
            ? () {
                ref.read(learningProvider.notifier).markViewed(lesson.id);
                context.push('/academy/lesson', extra: lesson.id);
              }
            : null,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: completed
                ? catColor.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: completed
                  ? catColor.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              _LessonNumber(
                number: lesson.orderInCategory,
                color: completed ? catColor : Colors.white24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: unlocked ? Colors.white : Colors.white38,
                      ),
                    ),
                    if (unlocked) ...[
                      const SizedBox(height: 2),
                      Text(
                        lesson.description.length > 80
                            ? '${lesson.description.substring(0, 80)}...'
                            : lesson.description,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (completed)
                const Icon(Icons.check_circle, size: 20, color: Colors.greenAccent)
              else if (!unlocked)
                const Icon(Icons.lock, size: 18, color: Colors.white24)
              else if (hasBoard)
                Icon(Icons.play_circle_fill, size: 20, color: catColor)
              else
                Icon(Icons.visibility, size: 18, color: catColor.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonNumber extends StatelessWidget {
  final int number;
  final Color color;

  const _LessonNumber({required this.number, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
