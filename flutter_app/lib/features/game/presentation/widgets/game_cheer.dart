import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../../shared/widgets/candy_kitty.dart';
import '../../application/game_provider.dart';
import '../../../../l10n/l10n.dart';

/// What is being celebrated, the most important last.
enum _Cheer { combo, digit, block, column, row }

/// Cheers the player (combos and completed rows, columns, blocks and digits)
/// over its [child], the scoreboard, so the board is never covered.
class GameCheer extends ConsumerStatefulWidget {
  final Widget child;

  const GameCheer({super.key, required this.child});

  @override
  ConsumerState<GameCheer> createState() => _GameCheerState();
}

class _GameCheerState extends ConsumerState<GameCheer> with SingleTickerProviderStateMixin {
  late final AnimationController _show =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  final _subs = <StreamSubscription<int>>[];

  /// Achievements of the latest move.
  final _done = <_Cheer, int>{};
  int _combo = 0;

  @override
  void initState() {
    super.initState();
    final game = ref.read(gameProvider.notifier);
    _subs.addAll([
      game.comboEvent.listen((streak) {
        _combo = streak;
        if (streak > 1) {
          _add(_Cheer.combo, streak);
        } else {
          _done.remove(_Cheer.combo);
          if (_done.isEmpty) _show.value = 1;
        }
      }),
      game.digitCompleted.listen((d) => _add(_Cheer.digit, d)),
      game.blockCompleted.listen((b) => _add(_Cheer.block, b)),
      game.colCompleted.listen((c) => _add(_Cheer.column, c)),
      game.rowCompleted.listen((r) => _add(_Cheer.row, r)),
    ]);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _show.dispose();
    super.dispose();
  }

  void _add(_Cheer cheer, int value) {
    if (!mounted) return;
    // What arrives together belongs to the same move.
    if (!_show.isAnimating || _show.value > 0.1) _done.clear();
    setState(() => _done[cheer] = value);
    _show.forward(from: 0);
  }

  (String, IconData, Color) get _message {
    final lines = [_Cheer.row, _Cheer.column, _Cheer.block].where(_done.containsKey).length;
    if (lines > 1) return ( context.l10n.gameCombinacionX(lines), Icons.auto_awesome, CandyColors.pink);
    return switch (_done.keys.reduce((a, b) => a.index > b.index ? a : b)) {
      _Cheer.row => ( context.l10n.gameFilaCompletada, Icons.auto_awesome, CandyColors.green),
      _Cheer.column => ( context.l10n.gameColumnaCompletada, Icons.auto_awesome, CandyColors.blue),
      _Cheer.block => ( context.l10n.gameBloqueCompletado, Icons.grid_view_rounded, CandyColors.purple),
      _Cheer.digit => ( context.l10n.gameTodosLos(_done[_Cheer.digit]!), Icons.star_rounded, CandyColors.pink),
      _Cheer.combo => ( context.l10n.gameComboX(_combo), Icons.local_fire_department, CandyColors.orange),
    };
  }

  /// How much of the cheer is showing: it fades in at once and out at the end.
  double get _visible {
    final t = _show.value;
    if (_done.isEmpty || t >= 1) return 0;
    return math.min(1, math.min(t * 12, (1 - t) * 5));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _show,
        child: widget.child,
        builder: (context, child) {
          final visible = _visible;
          return Stack(
            children: [
              // The scoreboard makes way: nothing peeks out behind the cheer.
              Opacity(opacity: 1 - visible, child: child),
              if (_done.isNotEmpty && _show.value < 1)
                Positioned.fill(
                  child: IgnorePointer(child: Opacity(opacity: visible, child: _card())),
                ),
            ],
          );
        },
      );

  Widget _card() {
    final (text, _, color) = _message;
    final pop = Curves.elasticOut.transform((_show.value * 3).clamp(0.0, 1.0));
    return Container(
      key: const Key('game-cheer'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CandyColors.lighten(color), color],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Transform.scale(
        scale: 0.5 + 0.5 * pop,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CandyKitty(mood: KittyMood.happy, size: 60),
              Text(text,
                  style: TextStyle(
                      fontFamily: CandyFonts.display,
                      fontSize: 30,
                      color: Colors.white,
                      decoration: TextDecoration.none,
                      shadows: candyTextShadow)),
            ],
          ),
        ),
      ),
    );
  }
}
