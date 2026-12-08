import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/lesson.dart';
import '../domain/lesson_category.dart';
import '../domain/learning_progress.dart';
import '../data/lesson_catalog.dart';
import '../application/learning_provider.dart';
import '../../../l10n/l10n.dart';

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
      body: SafeArea(child: CandySheet(child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  children: [
                    // The only way out was the system back gesture.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: context.l10n.learningVolver,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                    ),
                    _AcademyHeader(key: const Key('academy-title'), completed: completed, total: total, ratio: ratio)
                        .animate()
                        .fade(duration: 300.ms)
                        .slideY(begin: -0.1),
                  ],
                ),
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
      ))),
    );
  }
}

IconData _categoryIcon(LessonCategory category) => switch (category) {
      LessonCategory.beginner => Icons.stars,
      LessonCategory.intermediate => Icons.auto_awesome,
      LessonCategory.advanced => Icons.psychology,
      LessonCategory.expert => Icons.bolt,
      LessonCategory.master => Icons.military_tech,
    };

class _AcademyHeader extends StatelessWidget {
  final int completed;
  final int total;
  final double ratio;

  const _AcademyHeader({super.key, 
    required this.completed,
    required this.total,
    required this.ratio,
  });

  static Widget _word(String text, double size, Color color) => Text(
        text,
        style: TextStyle(
          fontFamily: CandyFonts.display,
          fontSize: size,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: color,
          shadows: const [Shadow(color: Color(0xFF2A0F66), offset: Offset(0, 4))],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_stories, size: 52, color: CandyColors.gold),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _word( context.l10n.learningAcademia, 46, Colors.white),
                  _word( context.l10n.learningSudoku, 30, CandyColors.gold),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 18,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0x802A0F66),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ratio.clamp(0.0, 1.0),
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      CandyColors.green,
                      CandyColors.blue,
                      CandyColors.purple,
                      CandyColors.pink,
                      CandyColors.gold,
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(context.l10n.learningTecnicasDominadas(completed, total),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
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
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [CandyColors.lighten(color), color],
              ),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white,
                  child: Icon(
                    _categoryIcon(category),
                    size: 22,
                    color: CandyColors.darken(color, 0.15),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: Colors.white,
                      shadows: candyTextShadow,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$catCompleted/${techniques.length}',
                  style: TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: candyTextShadow,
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

    final top = CandyColors.darken(catColor, unlocked ? 0.12 : 0.45);
    final bottom = CandyColors.darken(catColor, unlocked ? 0.42 : 0.65);
    final radius = BorderRadius.circular(18);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
          border: Border.all(
            color: completed
                ? CandyColors.gold
                : Colors.white.withValues(alpha: unlocked ? 0.55 : 0.2),
            width: completed ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(color: CandyColors.darken(catColor, 0.7), offset: const Offset(0, 4)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: unlocked
                ? () {
                    ref.read(learningProvider.notifier).markViewed(lesson.id);
                    context.push('/academy/lesson', extra: lesson.id);
                  }
                : null,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _LessonNumber(
                    number: lesson.orderInCategory,
                    color: catColor,
                    dimmed: !unlocked,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.name,
                          style: TextStyle(
                            fontFamily: CandyFonts.display,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: unlocked ? Colors.white : Colors.white70,
                          ),
                        ),
                        if (unlocked) ...[
                          const SizedBox(height: 2),
                          Text(
                            lesson.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.85),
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
                    const Icon(Icons.check_circle, size: 28, color: CandyColors.gold)
                  else if (!unlocked)
                    const Icon(Icons.lock, size: 22, color: Colors.white60)
                  else if (hasBoard)
                    const Icon(Icons.play_circle_fill, size: 30, color: Colors.white)
                  else
                    const Icon(Icons.visibility, size: 24, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonNumber extends StatelessWidget {
  final int number;
  final Color color;
  final bool dimmed;

  const _LessonNumber({
    required this.number,
    required this.color,
    required this.dimmed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dimmed ? Colors.white.withValues(alpha: 0.55) : Colors.white,
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: CandyColors.darken(color, 0.3),
          ),
        ),
      ),
    );
  }
}
