import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../../../../shared/widgets/candy.dart';
import '../../domain/difficulty_model.dart';
import '../../../../l10n/l10n.dart';

class DifficultyCard extends StatefulWidget {
  final DifficultyModel model;
  final VoidCallback onTap;

  const DifficultyCard({super.key, required this.model, required this.onTap});

  @override
  State<DifficultyCard> createState() => _DifficultyCardState();
}

class _DifficultyCardState extends State<DifficultyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  bool _isHovered = false;

  static const _accentColors = {
    'easy': Color(0xFF4CAF50),
    'intermediate': Color(0xFF2196F3),
    'hard': Color(0xFFFF9800),
    'expert': Color(0xFFF44336),
    'evil': Color(0xFF9C27B0),
    'mythic': Color(0xFFFFD700),
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color get _accent =>
      _accentColors[widget.model.id] ?? Colors.grey;

  bool get _isLocked => widget.model.state == DifficultyState.locked;
  bool get _isHidden => widget.model.state == DifficultyState.hidden;
  bool get _isBlocked => _isLocked || _isHidden;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: _isBlocked ? null : (_) => _animController.forward(),
        onTapUp: _isBlocked ? null : (_) {
          _animController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _animController.reverse(),
        child: AnimatedBuilder(
          animation: _scaleAnim,
          builder: (context, child) => Transform.scale(
            scale: _scaleAnim.value,
            child: child,
          ),
          child: CustomPaint(
            foregroundPainter: const CandyGlossPainter(radius: 24, strength: 0.5),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [CandyColors.lighten(_rim, 0.4), _rim, CandyColors.darken(_rim)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: _isHovered ? 1 : 0.75), width: 2),
                boxShadow: [
                  BoxShadow(color: CandyColors.darken(_rim, 0.4), offset: const Offset(0, 6)),
                  const BoxShadow(color: Color(0x66190A38), blurRadius: 12, offset: Offset(0, 10)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.35),
                      radius: 0.95,
                      colors: [
                        Color.lerp(_rim, Colors.white, 0.25)!,
                        Color.lerp(_rim, const Color(0xFF2E2463), 0.55)!,
                        const Color(0xFF2E2463),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(child: _buildImageSection()),
                      SizedBox(width: double.infinity, child: _buildFooter()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color get _rim => _isBlocked ? CandyColors.disabled : _accent;

  Widget _buildImageSection() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // The art has a wide empty margin of its own.
        Transform.scale(
          scale: 1.4,
          child: Image.asset(
            'assets/ui/difficulties/${widget.model.id}.webp',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
          ),
        ),
        // Full overlay for locked/hidden
        if (_isHidden) ...[
          Container(color: CandyColors.wellBottom.withValues(alpha: 0.92)),
          Positioned.fill(
            child: ClipRRect(
              child: BackdropFilter(
                filter: _blurFilter,
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          const Center(
            child: Text(
              '???',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
                letterSpacing: 4,
              ),
            ),
          ),
        ],
        if (_isLocked) ...[
          Container(color: CandyColors.wellTop.withValues(alpha: 0.55)),
          // Blur effect via BackdropFilter
          Positioned.fill(
            child: ClipRRect(
              child: BackdropFilter(
                filter: _blurFilter,
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 40, color: Colors.white),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    widget.model.unlockRequirement ??  context.l10n.difficultyLocked,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Baloo2',
                      color: Colors.white,
                      shadows: candyTextShadow,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        // Difficulty badge top-left
        if (!_isHidden)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: CandyColors.darken(_accent, 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                widget.model.name,
                style: TextStyle(
                  fontFamily: 'Baloo2',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.white,
                  shadows: candyTextShadow,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Static blur to avoid rebuilding
  ImageFilter get _blurFilter {
    _blur ??= ImageFilter.blur(sigmaX: 6, sigmaY: 6);
    return _blur!;
  }
  ImageFilter? _blur;

  Widget _buildFooter() {
    final progress = widget.model.totalCount > 0
        ? widget.model.completedCount / widget.model.totalCount
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isHidden ? '?????' : widget.model.name,
            style: TextStyle(
              fontFamily: 'Baloo2',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            _isHidden
                ? context.l10n.difficultyLocked
                : (_isLocked
                    ? widget.model.unlockRequirement ?? ''
                    : _subtitle),
            style: TextStyle(
              fontFamily: 'Baloo2',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: Color.lerp(_accent, Colors.white, 0.55),
            ),
          ),
          if (!_isHidden) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.black38,
                valueColor: AlwaysStoppedAnimation<Color>(_accent),
                minHeight: 9,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${widget.model.completedCount} / ${widget.model.totalCount}',
              style: TextStyle(
                fontFamily: 'Baloo2',
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
                letterSpacing: 1,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String get _subtitle => widget.model.subtitle;
}
