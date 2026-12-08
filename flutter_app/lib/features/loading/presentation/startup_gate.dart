import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/candy_kitty.dart';
import '../../../shared/widgets/sugar_board_art.dart';
import '../../legal/domain/legal_info.dart';
import '../../../l10n/l10n.dart';

/// The loading screen. The game is not built until it is over, so nothing it
/// announces on start (rewards, streak notices, music) happens out of sight.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key, required this.load, required this.child});

  static const boardKey = ValueKey('startup-board');

  /// Long enough to see the tiles light up.
  static const minimum = Duration(milliseconds: 1800);

  /// A load that takes longer than this no longer keeps the player waiting.
  static const patience = Duration(seconds: 5);

  final Future<void> Function() load;
  final Widget child;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> with TickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: StartupGate.minimum,
    // The wait is not decoration: it lasts the same with animations off.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final AnimationController _hop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  bool _loaded = false;
  bool _open = false;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((_) => _openWhenReady());
    _progress.forward();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still || _open) {
      _hop
        ..stop()
        ..value = 0;
    } else if (!_hop.isAnimating) {
      _hop.repeat();
    }
  }

  Future<void> _load() async {
    try {
      await widget.load().timeout(StartupGate.patience);
    } catch (error) {
      // The game reads its own data again; opening it is better than waiting.
      debugPrint('[Startup] load skipped: $error');
    }
    if (!mounted) return;
    setState(() => _loaded = true);
    _openWhenReady();
  }

  void _openWhenReady() {
    if (_open || !_loaded || !_progress.isCompleted) return;
    _hop.stop();
    setState(() => _open = true);
  }

  @override
  void dispose() {
    _progress.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
          child: _open
              ? KeyedSubtree(key: const ValueKey('game'), child: widget.child)
              : _cover(context),
        ),
      );

  Widget _cover(BuildContext context) {
    final side = math.min(MediaQuery.sizeOf(context).shortestSide * 0.55, 340.0);
    return DecoratedBox(
      key: const ValueKey('cover'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: SugarBoardArt.backgroundColors,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([_progress, _hop]),
                    builder: (context, _) {
                      const tiles = 8;
                      final reached = (_progress.value * tiles).floor();
                      return CustomPaint(
                        key: StartupGate.boardKey,
                        size: Size.square(side),
                        painter: SugarBoardPainter(
                          // The last tile only lights when the load is done.
                          lit: _loaded ? reached : math.min(reached, tiles - 1),
                          heroLift: _still ? 0 : 3.5 * math.sin(math.pi * _hop.value),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    LegalInfo.appName.toUpperCase(),
                    style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 52,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: Colors.white,
                      shadows: candyTextShadow,
                    ),
                  ),
                  Text(context.l10n.menuSudokuDulce,
                    style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 24,
                      letterSpacing: 6,
                      color: CandyColors.gold,
                      shadows: candyTextShadow,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Gomi dozes while the game loads and wakes up when it is ready.
                  CandyKitty(mood: _loaded ? KittyMood.happy : KittyMood.sleepy, size: 130),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
