import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/campaign_level.dart';
import '../domain/campaign_reward.dart';
import '../domain/defeat_message.dart';
import '../../game/domain/defeat_reason.dart';
import '../domain/campaign_star_rules.dart';
import '../application/campaign_provider.dart';
import '../../game/application/game_provider.dart';
import '../../progression/application/progression_provider.dart';
import 'widgets/level_complete/card_buttons.dart';
import 'widgets/level_complete/card_frame.dart';
import 'widgets/level_complete/card_particles.dart';
import 'widgets/level_complete/complete_header.dart';
import 'widgets/level_complete/next_level_preview.dart';
import 'widgets/level_complete/replay_note.dart';
import 'widgets/level_complete/reward_cards.dart';
import 'widgets/level_complete/star_feedback.dart';
import 'widgets/level_complete/stars_row.dart';
import '../../../l10n/l10n.dart';

class CampaignLevelCompleteCard extends ConsumerStatefulWidget {
  final int level;
  final int elapsedSeconds;
  final int mistakes;
  final bool victory;
  final int? forcedStars;
  final bool showNext;
  final bool showPlatinum;
  final bool defeatMode;

  /// What winning this level did (stars of THIS play, what it paid, the best
  /// result). Null when the play was a defeat.
  final CampaignResult? result;

  /// Why the level was lost (defeat only).
  final DefeatReason? defeatReason;
  final VoidCallback? onContinue;
  final VoidCallback? onRepeat;
  final VoidCallback? onHome;

  CampaignLevelCompleteCard({
    super.key,
    required this.level,
    required this.elapsedSeconds,
    required this.mistakes,
    this.victory = true,
    this.forcedStars,
    this.showNext = true,
    this.showPlatinum = true,
    this.defeatMode = false,
    this.result,
    this.defeatReason,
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

  static List<String> get _motivationalMessages => [
     currentL10n.campaignCadaIntentoMejoraTu,
     currentL10n.campaignLas3EstrellasSiguen,
     currentL10n.campaignVuelvePorElPlatino,
     currentL10n.campaignLaPracticaLlevaA,
     currentL10n.campaignSeguiMejorandoNivelPor,
     currentL10n.campaignElProximoIntentoSera,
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

  bool _computePlatinum() => _stars >= 3;

  int get _calculatedStars => CampaignStarRules.compute(
        level: widget.level,
        timeSeconds: widget.elapsedSeconds,
        mistakes: widget.mistakes,
      );

  int get _stars {
    if (widget.forcedStars != null) return widget.forcedStars!;
    // The stars of THIS play, not the best the level has saved.
    final result = widget.result;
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
    final result = widget.result;
    // What this play credited (zero on a replay that did not improve).
    final paid = result?.paid ?? CampaignReward.none;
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
    final int displayXpEarned = widget.defeatMode ? 0 : paid.xp;
    final int displayTokensEarned = widget.defeatMode ? 0 : paid.tokens;
    final int displayGemsEarned = widget.defeatMode ? 0 : paid.gems;

    // Random motivational message for 1★ (stable across builds)
    final motiMsg = _motivationalMessages[widget.level % _motivationalMessages.length];

    return Material(
      // Purple veil: the level stays visible behind, never a black screen.
      color: const Color(0xE63B2792),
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
                  child: CompleteCardFrame(
                    isBoss: isBoss,
                    isDefeat: widget.defeatMode,
                    stars: stars,
                    isPlatinum: displayIsPlatinum,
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
                                defeat: widget.defeatMode
                                    ? DefeatMessage.forLevel(widget.level, widget.defeatReason)
                                    : null,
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

                              if (result != null && !widget.defeatMode && !result.isFirstClear) ...[
                                ReplayNote(result: result),
                                const SizedBox(height: 14),
                              ],

                              // ── XP BAR ────────────────────────────────────
                              XpBar(playerLevel: playerLevel, xpEarned: displayXpEarned),
                              const SizedBox(height: 14),

                              // ── STAR FEEDBACK ─────────────────────────────
                              // 3★: next level premium preview
                              if (displayStars == 3 && canContinue && !widget.defeatMode && nextStage != null)
                                NextLevelPreview(
                                  currentLevel: widget.level,
                                  nextLevel: nextLevel,
                                  nextChapterName: nextChapter?.name ??  context.l10n.campaignNuevoNivel,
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
