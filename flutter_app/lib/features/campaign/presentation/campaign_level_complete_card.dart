import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/campaign_level.dart';
import '../domain/campaign_progress.dart';
import '../domain/campaign_star_rules.dart';
import '../application/campaign_provider.dart';
import '../../game/application/game_provider.dart';
import '../../progression/application/progression_provider.dart';
import 'widgets/level_complete/card_buttons.dart';
import 'widgets/level_complete/card_particles.dart';
import 'widgets/level_complete/complete_header.dart';
import 'widgets/level_complete/next_level_preview.dart';
import 'widgets/level_complete/reward_cards.dart';
import 'widgets/level_complete/star_feedback.dart';
import 'widgets/level_complete/stars_row.dart';

class CampaignLevelCompleteCard extends ConsumerStatefulWidget {
  final int level;
  final int elapsedSeconds;
  final int mistakes;
  final bool victory;
  final int? forcedStars;
  final bool showNext;
  final bool showPlatinum;
  final bool defeatMode;
  final VoidCallback? onContinue;
  final VoidCallback? onRepeat;
  final VoidCallback? onHome;

  const CampaignLevelCompleteCard({
    super.key,
    required this.level,
    required this.elapsedSeconds,
    required this.mistakes,
    this.victory = true,
    this.forcedStars,
    this.showNext = true,
    this.showPlatinum = true,
    this.defeatMode = false,
    this.onContinue,
    this.onRepeat,
    this.onHome,
  });

  @override
  ConsumerState<CampaignLevelCompleteCard> createState() => _CampaignLevelCompleteCardState();
}

class _CampaignLevelCompleteCardState extends ConsumerState<CampaignLevelCompleteCard>
    with TickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late AnimationController _glowCtrl;
  late List<CardParticle> _particles;
  late List<CardParticle> _confetti;

  static const _motivationalMessages = [
    'Cada intento mejora tu ruta',
    'Las 3 estrellas siguen disponibles',
    'Vuelve por el platino',
    'La práctica lleva a la perfección',
    'Seguí mejorando, nivel por nivel',
    'El próximo intento será el mejor',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack);
    _animCtrl.forward();
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);

    final isBoss = CampaignStage.fromLevel(widget.level).isBossLevel(widget.level);
    _particles = List.generate(20, (i) => CardParticle(
      x: math.Random().nextDouble(),
      y: math.Random().nextDouble(),
      size: isBoss ? 3 + math.Random().nextDouble() * 7 : 2 + math.Random().nextDouble() * 4,
      delay: i * (isBoss ? 50 : 80),
      type: isBoss ? ParticleType.fire : ParticleType.sparkle,
    ));
    _confetti = List.generate(16, (i) => CardParticle(
      x: 0.1 + math.Random().nextDouble() * 0.8,
      y: 0.1 + math.Random().nextDouble() * 0.8,
      size: 2 + math.Random().nextDouble() * 3,
      delay: i * 60 + 300,
      type: ParticleType.confetti,
    ));
  }

  bool get _hasParticles {
    if (widget.defeatMode) return false;
    final stage = CampaignStage.fromLevel(widget.level);
    return stage.isBossLevel(widget.level) || _computePlatinum();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  CampaignLevelResult? get _savedResult => ref.read(campaignProvider).resultFor(widget.level);

  bool _computePlatinum() => _stars >= 3;

  int get _calculatedStars => CampaignStarRules.compute(
        level: widget.level,
        timeSeconds: widget.elapsedSeconds,
        mistakes: widget.mistakes,
      );

  int get _stars {
    if (widget.forcedStars != null) return widget.forcedStars!;
    final result = _savedResult;
    if (result != null) return result.stars;
    return _calculatedStars;
  }

  bool get _isPlatinum => _computePlatinum();

  @override
  Widget build(BuildContext context) {
    final stage = CampaignStage.fromLevel(widget.level);
    final isBoss = stage.isBossLevel(widget.level);
    final nextLevel = widget.level + 1;
    final isLast = nextLevel > stage.levelEnd;
    final canContinue = !isLast;
    final result = ref.watch(campaignProvider).resultFor(widget.level);
    final xpEarned = result?.xpEarned ?? 0;
    final displayTokens = result?.tokensEarned ?? 0;
    final displayGems = result?.gemsEarned ?? 0;
    final playerLevel = ref.watch(playerLevelProvider);
    final nextStage = isLast ? null : CampaignStage.fromLevel(nextLevel);
    final nextChapter = nextStage?.chapterForLevel(nextLevel);
    final stars = _stars;
    final isPlatinum = _isPlatinum;
    final currentChapter = stage.chapterForLevel(widget.level);
    final isChapterEnd = currentChapter != null && currentChapter.endLevel == widget.level && !isLast;
    final maxTime = CampaignStarRules.parSeconds(widget.level);
    final gameState = ref.read(gameProvider);
    final hints = gameState.hintsUsed;
    final retries = gameState.retries;
    final continueCount = gameState.continuesUsed;
    final showParticles = _hasParticles && !widget.defeatMode;
    final showConfetti = isChapterEnd && !widget.defeatMode;
    final showChapterCompletion = isChapterEnd && !widget.defeatMode;
    final showStageCompleteNotice = isLast && !widget.defeatMode;

    // Defeat mode
    final int displayStars = widget.defeatMode ? 0 : stars;
    final bool displayIsPlatinum = widget.defeatMode ? false : isPlatinum;
    final int displayXpEarned = widget.defeatMode ? 0 : xpEarned;
    final int displayTokensEarned = widget.defeatMode ? 0 : displayTokens;
    final int displayGemsEarned = widget.defeatMode ? 0 : displayGems;

    // Random motivational message for 1★ (stable across builds)
    final motiMsg = _motivationalMessages[widget.level % _motivationalMessages.length];

    return Material(
      color: Colors.black87,
      child: Stack(
        children: [
          if (showParticles)
            ..._particles.map((p) => AnimatedBuilder(
              animation: _animCtrl,
              builder: (_, _) => Positioned(
                left: p.x * MediaQuery.of(context).size.width,
                top: p.y * MediaQuery.of(context).size.height,
                child: Opacity(
                  opacity: (_animCtrl.value - p.delay / 700).clamp(0.0, 1.0),
                  child: buildCardParticle(p),
                ),
              ),
            )),
          if (showConfetti)
            ..._confetti.map((c) => AnimatedBuilder(
              animation: _animCtrl,
              builder: (_, _) => Positioned(
                left: c.x * MediaQuery.of(context).size.width,
                top: c.y * MediaQuery.of(context).size.height,
                child: Opacity(
                  opacity: (_animCtrl.value - c.delay / 700).clamp(0.0, 1.0),
                  child: Container(
                    width: c.size, height: c.size * 1.6,
                    decoration: BoxDecoration(
                      color: [Colors.amber, Colors.orange, Colors.cyan, Colors.pink, Colors.greenAccent]
                          [(_confetti.indexOf(c) % 5)],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            )),
          Center(
            child: FadeTransition(
              opacity: _animCtrl,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Container(
                      constraints: BoxConstraints(
                        maxWidth: 420,
                        maxHeight: constraints.maxHeight * 0.92,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isBoss
                              ? (widget.defeatMode
                                  ? [const Color(0xFF2A0A0A), const Color(0xFF1A0A0A)]
                                  : [const Color(0xFF2A0A0A), const Color(0xFF1A0A2E)])
                              : (widget.defeatMode
                                  ? [const Color(0xFF1A0A0A), const Color(0xFF0F0F0F)]
                                  : stars == 1
                                      ? [const Color(0xFF0D1B2A), const Color(0xFF1B2838)]
                                      : [const Color(0xFF1A1A2E), const Color(0xFF16213E)]),
                        ),
                        border: Border.all(
                          color: isBoss
                              ? Colors.amber.withValues(alpha: 0.4)
                              : widget.defeatMode
                                  ? Colors.redAccent.withValues(alpha: 0.3)
                                  : displayIsPlatinum
                                      ? const Color(0xFFFFD700).withValues(alpha: 0.3)
                                      : Colors.white.withValues(alpha: 0.1),
                          width: isBoss ? 2 : displayIsPlatinum ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isBoss
                                ? Colors.amber.withValues(alpha: 0.25)
                                : widget.defeatMode
                                    ? Colors.redAccent.withValues(alpha: 0.15)
                                    : displayIsPlatinum
                                        ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                                        : Colors.amber.withValues(alpha: 0.08),
                            blurRadius: isBoss ? 50 : displayIsPlatinum ? 40 : 30,
                            spreadRadius: isBoss ? 8 : displayIsPlatinum ? 5 : 3,
                          ),
                          if (isBoss && !widget.defeatMode)
                            BoxShadow(color: Colors.red.withValues(alpha: 0.12), blurRadius: 30, spreadRadius: 3),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ── STARS ─────────────────────────────────────
                              StarsRow(
                                stars: displayStars,
                                isPlatinum: displayIsPlatinum,
                                starCount: stars,
                              ),
                              if (displayIsPlatinum) ...[
                                const SizedBox(height: 6),
                                PlatinumBadge(),
                              ],
                              const SizedBox(height: 14),

                              // ── HEADER ────────────────────────────────────
                              HeaderSection(
                                isBoss: isBoss,
                                level: widget.level,
                                stageName: stage.name,
                                bossType: isBoss ? stage.bossTypeForLevel(widget.level) : null,
                                isDefeat: widget.defeatMode,
                                stars: stars,
                              ),
                              const SizedBox(height: 18),

                              // ── REWARDS ───────────────────────────────────
                              RewardCards(
                                gems: displayGemsEarned,
                                tokens: displayTokensEarned,
                                xp: displayXpEarned,
                              ),
                              const SizedBox(height: 14),

                              // ── XP BAR ────────────────────────────────────
                              XpBar(playerLevel: playerLevel, xpEarned: displayXpEarned),
                              const SizedBox(height: 14),

                              // ── STAR FEEDBACK ─────────────────────────────
                              // 3★: next level premium preview
                              if (displayStars == 3 && canContinue && !widget.defeatMode && nextStage != null)
                                NextLevelPreview(
                                  currentLevel: widget.level,
                                  nextLevel: nextLevel,
                                  nextChapterName: nextChapter?.name ?? 'Nuevo nivel',
                                  nextStage: nextStage,
                                  isBossNext: nextStage.isBossLevel(nextLevel),
                                ),
                              // 3★ but stage complete: show stage notice
                              if (displayStars == 3 && showStageCompleteNotice)
                                StageCompleteNotice(stageName: stage.name),

                              // 2★: OBJETIVO PERDIDO card
                              if (displayStars == 2 && !widget.defeatMode)
                                ObjectiveFeedback(
                                  stars: stars,
                                  mistakes: widget.mistakes,
                                  elapsedSeconds: widget.elapsedSeconds,
                                  maxTime: maxTime,
                                  hints: hints,
                                  retries: retries,
                                  continueCount: continueCount,
                                ),

                              // 1★: detailed feedback card
                              if (displayStars == 1 && !widget.defeatMode)
                                OneStarFeedback(
                                  stars: stars,
                                  mistakes: widget.mistakes,
                                  elapsedSeconds: widget.elapsedSeconds,
                                  maxTime: maxTime,
                                  hints: hints,
                                  retries: retries,
                                  continueCount: continueCount,
                                  message: motiMsg,
                                ),

                              const SizedBox(height: 14),

                              // ── CHAPTER COMPLETION ────────────────────────
                              if (showChapterCompletion) ChapterCompletionBadge(
                                chapterNumber: currentChapter.number,
                                chapterName: currentChapter.name,
                              ),
                              if (showChapterCompletion) const SizedBox(height: 16),

                              // ── BUTTONS ───────────────────────────────────
                              ButtonSection(
                                stars: displayStars,
                                canContinue: canContinue,
                                isBoss: isBoss,
                                glowCtrl: _glowCtrl,
                                onContinue: _onContinue,
                                onHome: _onHome,
                                onRepeat: _onRepeat,
                                onPlatinum: _onRepeat,
                                isDefeatMode: widget.defeatMode,
                                showPlatinum: widget.showPlatinum && stars < 3 && !widget.defeatMode && !isBoss,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onContinue() {
    if (!mounted) return;
    widget.onContinue?.call();
  }

  void _onRepeat() {
    if (!mounted) return;
    widget.onRepeat?.call();
  }

  void _onHome() {
    if (!mounted) return;
    widget.onHome?.call();
  }
}
