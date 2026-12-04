import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/game/application/game_provider.dart';
import '../../features/game/domain/game_state.dart';
import 'candy.dart';
import 'game_modal_card.dart';
import 'gameplay_overlay_guard.dart';

enum GameExitAction { save, abandon, cancel }

Future<GameExitAction?> showGameExitDialog(
  BuildContext context, WidgetRef ref, String difficulty,
  {String? modeLabel}
) async {
  final state = ref.read(gameProvider);

  return showDialog<GameExitAction>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => GameplayOverlayGuard(
      child: GameModalCard(
        onClose: () => Navigator.pop(ctx, GameExitAction.cancel),
        child: _GameExitBody(
          state: state,
          modeLabel: modeLabel,
          onSave: () => Navigator.pop(ctx, GameExitAction.save),
          onAbandon: () => Navigator.pop(ctx, GameExitAction.abandon),
        ),
      ),
    ),
  );
}

Future<bool?> showSavedGameDialog(
  BuildContext context, {
  required String difficulty,
  String? modeLabel,
  DateTime? savedAt,
}) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => GameplayOverlayGuard(
      child: GameModalCard(
        child: _GameResumeBody(
          icon: Icons.save,
          iconColor: Colors.amber.shade300,
          title: 'PARTIDA GUARDADA',
          titleColor: Colors.amber.shade200,
          subtitle: 'Tienes una partida guardada en '
              '${(modeLabel ?? difficulty).toUpperCase()}'
              '${savedAt != null ? ' del ${_fmtDate(savedAt)}' : ''}.',
        ),
      ),
    ),
  );
}

Future<bool?> showUnsavedGameDialog(
  BuildContext context, {
  required String difficulty,
  String? modeLabel,
}) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => GameplayOverlayGuard(
      child: GameModalCard(
        child: _GameResumeBody(
          icon: Icons.autorenew,
          iconColor: Colors.blue.shade300,
          title: 'PARTIDA ENCONTRADA',
          titleColor: Colors.blue.shade200,
          subtitle: 'Tienes una partida sin terminar en '
              '${(modeLabel ?? difficulty).toUpperCase()}.',
        ),
      ),
    ),
  );
}

String _fmtDate(DateTime dt) {
  return '${dt.day.toString().padLeft(2, '0')}/'
      '${dt.month.toString().padLeft(2, '0')}/'
      '${dt.year} ${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}

class _GameExitBody extends StatelessWidget {
  final GameState state;
  final String? modeLabel;
  final VoidCallback onSave;
  final VoidCallback onAbandon;

  const _GameExitBody({
    required this.state,
    this.modeLabel,
    required this.onSave,
    required this.onAbandon,
  });

  @override
  Widget build(BuildContext context) {
    final session = state.session;
    final diff = modeLabel ?? session?.difficulty ?? '';
    final elapsed = state.elapsedSeconds;
    final errors = state.errors;
    final hintsUsed = state.usedHints;
    final empty = session == null ? 81 : session.currentBoard.where((v) => v == 0).length;
    final pct = session == null ? 0 : ((81 - empty) * 100 / 81).round();
    final h = elapsed ~/ 3600;
    final m = (elapsed % 3600) ~/ 60;
    final s = elapsed % 60;
    final timeStr = h > 0
        ? '${h}h ${m.toString().padLeft(2, '0')}m'
        : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.exit_to_app, size: 40, color: Colors.amber.shade300)
            .animate().fade(duration: 300.ms).scale(begin: const Offset(0, 0), duration: 300.ms),
        const SizedBox(height: 16),
        Text('SALIR DE PARTIDA',
            style: TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1,
                color: Colors.amber.shade200))
            .animate().fade(delay: 100.ms, duration: 300.ms).slideY(begin: -0.2, duration: 300.ms),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(label: diff.toUpperCase(), icon: Icons.dashboard, value: ''),
              _StatItem(label: 'Tiempo', icon: Icons.timer_outlined, value: timeStr),
              _StatItem(label: 'Progreso', icon: Icons.pie_chart, value: '$pct%'),
              _StatItem(label: 'Errores', icon: Icons.cancel_outlined, value: '$errors'),
              _StatItem(label: 'Pistas', icon: Icons.lightbulb_outline, value: '$hintsUsed'),
            ],
          ),
        ).animate().fade(delay: 200.ms, duration: 300.ms).slideY(begin: 0.15, duration: 300.ms),
        const SizedBox(height: 16),
        Text('Puedes guardar tu progreso antes de salir',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6)))
            .animate().fade(delay: 300.ms, duration: 300.ms),
        const SizedBox(height: 24),
        CandyButton(
          label: 'GUARDAR PARTIDA',
          icon: Icons.save,
          expand: true,
          onPressed: onSave,
        ).animate().fade(delay: 350.ms, duration: 300.ms).slideX(begin: -0.1),
        const SizedBox(height: 10),
        CandyButton(
          label: 'ABANDONAR',
          icon: Icons.delete_outline,
          color: CandyColors.red,
          expand: true,
          onPressed: onAbandon,
        ).animate().fade(delay: 400.ms, duration: 300.ms).slideX(begin: 0.1),
        const SizedBox(height: 10),
        CandyButton(
          label: 'CONTINUAR JUGANDO',
          color: CandyColors.blue,
          expand: true,
          height: 46,
          fontSize: 14,
          onPressed: () => Navigator.pop(context),
        ).animate().fade(delay: 450.ms, duration: 300.ms),
      ],
    );
  }
}

class _GameResumeBody extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final String subtitle;

  const _GameResumeBody({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.titleColor,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: iconColor)
            .animate().fade().scale(begin: const Offset(0, 0)),
        const SizedBox(height: 16),
        Text(title,
            style: TextStyle(
                fontFamily: CandyFonts.display, fontSize: 24, fontWeight: FontWeight.w800,
                color: titleColor)),
        const SizedBox(height: 12),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white70)),
        const SizedBox(height: 24),
        CandyButton(
          label: 'CONTINUAR',
          icon: Icons.play_arrow_rounded,
          expand: true,
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 10),
        CandyButton(
          label: 'NUEVA PARTIDA',
          color: CandyColors.orange,
          expand: true,
          height: 46,
          fontSize: 14,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const _StatItem({required this.label, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: CandyColors.gold),
        const SizedBox(height: 6),
        if (value.isNotEmpty)
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
      ],
    );
  }
}
