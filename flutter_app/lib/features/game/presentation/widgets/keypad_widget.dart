import 'game_area_layout.dart';
import '../../../../shared/widgets/candy.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../application/game_provider.dart';
import '../../../campaign/domain/sudoku_variant.dart';

class KeypadWidget extends ConsumerWidget {
  const KeypadWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final config = state.session?.config ?? BoardConfig.normal9;
    final digits = config.digits;
    final lockedNumber = state.lockedNumber;
    final completedDigits = state.completedDigits;

    final columns = digits <= 4 ? 2 : (digits <= 6 ? 3 : 3);
    final rows = (digits + columns - 1) ~/ columns;

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        // Tablets have room for bigger keys.
        final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
        // Beside the board the keys fill the column, width and height.
        final wide = GameAreaLayout.isWide(context);
        final keyHeight = wide
            ? (h / rows - 8).clamp(24.0, 150.0)
            : math.min(
                (h * (1.0 / (rows + (tablet ? 0.5 : 1)))).clamp(40.0, tablet ? 104.0 : 72.0),
                math.max(24.0, h / rows - 6),
              );
        final fontSize = (keyHeight * 0.38).clamp(14.0, tablet ? 40.0 : 26.0);
        final keyWidth = wide ? double.infinity : keyHeight * (tablet ? 1.5 : 1.2);
        const spacing = 6.0;

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(rows, (row) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: spacing / 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(columns, (col) {
                    final number = row * columns + col + 1;
                    if (number > digits) return const Spacer();
                    final digitComplete = (completedDigits[number] ?? 0) >= config.boardSize;
                    return Flexible(
                      fit: wide ? FlexFit.tight : FlexFit.loose,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacing / 2),
                        child: SizedBox(
                          width: keyWidth,
                          height: keyHeight,
                          child: _KeypadButton(
                            number: number,
                            fontSize: fontSize,
                            isLocked: lockedNumber == number,
                            lockModeActive: lockedNumber != null,
                            isComplete: digitComplete,
                            onTap: digitComplete ? null : () {
                              if (lockedNumber != null && lockedNumber != number) {
                                ref.read(gameProvider.notifier).toggleLockedNumber(number);
                              } else if (lockedNumber == null) {
                                ref.read(gameProvider.notifier).inputNumber(number);
                              }
                            },
                            onLongHold: digitComplete ? null
                                : () => ref.read(gameProvider.notifier).toggleLockedNumber(number),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _KeypadButton extends StatefulWidget {
  final int number;
  final double fontSize;
  final bool isLocked;
  final bool lockModeActive;
  final bool isComplete;
  final VoidCallback? onTap;
  final VoidCallback? onLongHold;

  const _KeypadButton({
    required this.number, required this.fontSize,
    required this.isLocked, required this.lockModeActive, required this.isComplete,
    this.onTap, this.onLongHold,
  });

  @override
  State<_KeypadButton> createState() => _KeypadButtonState();
}

class _KeypadButtonState extends State<_KeypadButton> {
  bool _isHovered = false;
  bool _isHolding = false;
  bool _didLongHold = false;
  Timer? _holdTimer;

  @override
  void dispose() { _holdTimer?.cancel(); super.dispose(); }

  void _startHold() {
    if (widget.onLongHold == null) return;
    _holdTimer?.cancel();
    _didLongHold = false;
    setState(() => _isHolding = true);
    _holdTimer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      _didLongHold = true;
      setState(() => _isHolding = false);
      widget.onLongHold?.call();
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    if (_isHolding) setState(() => _isHolding = false);
  }

  @override
  Widget build(BuildContext context) {
    final face = widget.isComplete ? const Color(0xFF4A6B63)
        : widget.isLocked ? CandyColors.gold
        : _isHolding ? CandyColors.pink
        : CandyColors.purple;
    final textColor = Colors.white.withValues(alpha: widget.isComplete ? 0.45 : 1);
    final usedFontSize = widget.isLocked ? widget.fontSize * 1.15 : widget.fontSize;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: widget.onTap != null ? (_) => _startHold() : null,
        onTapUp: widget.onTap != null ? (_) { _cancelHold(); if (!_didLongHold) widget.onTap?.call(); _didLongHold = false; } : null,
        onTapCancel: widget.onTap != null ? () { _cancelHold(); _didLongHold = false; } : null,
        child: AnimatedScale(
          scale: _isHovered && !widget.isComplete ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: 300.ms,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(face, Colors.white, 0.3)!, face],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: widget.isComplete ? 0.25 : 0.9),
                width: widget.isLocked ? 3 : 2,
              ),
              boxShadow: const [BoxShadow(color: Color(0x99200A52), offset: Offset(0, 4))],
            ),
            child: Container(
              alignment: Alignment.center,
              child: AnimatedDefaultTextStyle(
                duration: 200.ms,
                style: TextStyle(
                  fontSize: usedFontSize,
                  color: textColor,
                  fontFamily: CandyFonts.display,
                  shadows: widget.isComplete ? null : candyTextShadow,
                  fontWeight: widget.isComplete ? FontWeight.w300 : FontWeight.w900,
                ),
                child: Text(widget.number.toString())
                    .animate(target: widget.isLocked ? 1 : 0)
                    .scaleXY(begin: 0.85, end: 1, duration: 300.ms, curve: Curves.easeOutBack),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
