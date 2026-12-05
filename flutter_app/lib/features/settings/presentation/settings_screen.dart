import '../../../shared/vibration_helper.dart';
import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/application/settings_provider.dart';
import '../../settings/domain/settings_model.dart';
import '../../stats/data/stats_storage.dart';
import '../../stats/application/stats_provider.dart';
import '../../../core/audio/audio_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final notifier = ref.read(settingsProvider.notifier);
    final audio = ref.watch(audioSettingsProvider);
    final audioNotifier = ref.read(audioSettingsProvider.notifier);

    final modePanel = _Section(
      title: 'MODO DE ASISTENCIA',
      color: CandyColors.pink,
      children: [
        _AssistModeSelector(
          value: settings.assistMode,
          onChanged: notifier.setAssistMode,
        ),
        const SizedBox(height: 10),
        _assistModeDescription(settings.assistMode),
        const SizedBox(height: 6),
        const Text(
          'El bono usa el modo más fácil que tuviste durante la partida. '
          'En la campaña mandan las reglas del nivel.',
          style: TextStyle(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
    final soundPanel = _Section(
      title: 'SONIDO Y VIBRACIÓN',
      color: CandyColors.blue,
      children: [
        _SettingsSwitch(
          icon: Icons.volume_up_rounded,
          iconColor: CandyColors.blue,
          title: 'Sonido',
          subtitle: 'Efectos al jugar',
          value: !audio.muted,
          onChanged: (v) => audioNotifier.setMuted(!v),
        ),
        if (!audio.muted)
          Row(
            children: [
              const Icon(Icons.volume_down_rounded, color: Colors.white70),
              Expanded(
                child: Slider(
                  value: audio.volume,
                  divisions: 10,
                  activeColor: CandyColors.blue,
                  onChanged: audioNotifier.setVolume,
                ),
              ),
              Text('${(audio.volume * 100).round()}%'),
            ],
          ),
        _SettingsSwitch(
          icon: Icons.music_note_rounded,
          iconColor: CandyColors.pink,
          title: 'Música',
          subtitle: 'Melodías del menú y de la partida',
          value: audio.musicOn,
          onChanged: audioNotifier.setMusicOn,
        ),
        if (audio.musicOn)
          Row(
            children: [
              const Icon(Icons.music_note_rounded, color: Colors.white70),
              Expanded(
                child: Slider(
                  value: audio.musicVolume,
                  divisions: 10,
                  activeColor: CandyColors.pink,
                  onChanged: audioNotifier.setMusicVolume,
                ),
              ),
              Text('${(audio.musicVolume * 100).round()}%'),
            ],
          ),
          _SettingsSwitch(
            icon: Icons.vibration,
            iconColor: Colors.blueAccent,
            title: 'Vibrar al error',
            subtitle: ref.watch(vibrationMotorProvider).asData?.value == false
                ? 'Este dispositivo no tiene motor de vibración'
                : 'Al errar un número (en modo Experto no vibra)',
            value: settings.vibrateOnError,
            onChanged: (v) {
              notifier.setVibrateOnError(v);
              // A taste of it, so it is clear that it works.
              if (v) VibrationHelper.vibrateError();
            },
          ),
      ],
    );
    final boardPanel = _Section(
      title: 'TABLERO Y AYUDAS',
      color: CandyColors.green,
      children: [
          _SettingsSwitch(
            icon: Icons.center_focus_strong,
            iconColor: Colors.purpleAccent,
            title: 'Resaltar región seleccionada',
            subtitle: 'Iluminar fila, columna y bloque de la celda activa',
            value: settings.highlightRegion,
            onChanged: (v) => notifier.setHighlightRegion(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.numbers,
            iconColor: Colors.tealAccent,
            title: 'Resaltar iguales',
            subtitle: 'Iluminar todas las celdas con el mismo número',
            value: settings.highlightSameNumbers,
            onChanged: (v) => notifier.setHighlightSameNumbers(v),
          ),
          if (settings.highlightSameNumbers) ...[
            const SizedBox(height: 4),
            _OpacitySlider(
              value: settings.similarNumberOpacity,
              active: settings.highlightSameNumbers,
              onChanged: (v) => notifier.setSimilarNumberOpacity(v),
            ),
          ],
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.animation,
            iconColor: Colors.orangeAccent,
            title: 'Animaciones tablero',
            subtitle: 'Efectos visuales al completar filas, columnas y bloques',
            value: settings.boardAnimations,
            onChanged: (v) => notifier.setBoardAnimations(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.grid_on,
            iconColor: Colors.amberAccent,
            title: 'Subgrids intensos',
            subtitle: 'Mayor contraste en bordes de bloques para mejor legibilidad',
            value: settings.intenseSubgrids,
            onChanged: (v) => notifier.setIntenseSubgrids(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.auto_fix_high,
            iconColor: Colors.greenAccent,
            title: 'Mostrar autocompletar',
            subtitle: 'Botón para completar automáticamente las celdas restantes',
            value: settings.showAutoComplete,
            onChanged: (v) => notifier.setShowAutoComplete(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.auto_awesome,
            iconColor: Colors.cyanAccent,
            title: 'Auto candidatos',
            subtitle: 'Con las notas avanzadas activas, las mantiene al día',
            value: settings.autoCandidates,
            onChanged: (v) => notifier.setAutoCandidates(v),
          ),

      ],
    );
    final dataPanel = _Section(
      title: 'DATOS',
      color: CandyColors.red,
      children: [
          _SettingsTile(
            icon: Icons.history,
            iconColor: Colors.orangeAccent,
            title: 'Reset tableros jugados',
            subtitle: 'Permite volver a jugar tableros ya completados',
            onTap: () => _confirmAction(
              context,
              title: 'Resetear historial de tableros',
              content: 'Se borrará el registro de tableros jugados. Las estadísticas no se modificarán.',
              onConfirm: () async {
                await StatsStorage.resetPlayedBoards();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Historial de tableros reseteado')),
                  );
                }
              },
            ),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.delete_outline,
            iconColor: Colors.redAccent,
            title: 'Reset de estadísticas',
            subtitle: 'Borra tableros jugados, estadísticas y caché de partidas',
            onTap: () => _confirmAction(
              context,
              title: 'Resetear estadísticas',
              content: 'Se borrarán estadísticas y tableros jugados. Tu nivel, monedas y compras se conservan. No se puede deshacer.',
              onConfirm: () async {
                await StatsStorage.resetAllGameData();
                ref.invalidate(statsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Estadísticas reseteadas')),
                  );
                }
              },
            ),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: const CandyBanner('AJUSTES', color: CandyColors.purple, fontSize: 20),
        centerTitle: true,
      ),
      body: CandySheet(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            Widget column(List<Widget> panels) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final panel in panels)
                      Padding(padding: const EdgeInsets.only(bottom: 14), child: panel),
                  ],
                );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: column([modePanel, soundPanel, dataPanel])),
                            const SizedBox(width: 14),
                            Expanded(child: column([boardPanel])),
                          ],
                        )
                      : column([modePanel, soundPanel, boardPanel, dataPanel]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _assistModeDescription(AssistMode mode) {
    final text = switch (mode) {
      AssistMode.classic => 'Errores ilimitados y pistas. Con 6 o más errores, gemas y fichas a la mitad.',
      AssistMode.casual => 'Máximo 3 errores, con pistas y autocompletar. Recompensa normal.',
      AssistMode.expert => '3 errores, sin pistas, autocompletar ni vibración. Bono: +10 % XP.',
      AssistMode.extreme => '1 vida, sin pausa, pistas ni autocompletar. Bono: +25 % XP y +20 % gemas.',
    };

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.white70, fontStyle: FontStyle.italic)),
    );
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String content,
    required Future<void> Function() onConfirm,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true) await onConfirm();
  }
}

// ── Assist Mode Selector ─────────────────────────────────────────────────────

class _AssistModeSelector extends StatelessWidget {
  final AssistMode value;
  final ValueChanged<AssistMode> onChanged;

  const _AssistModeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AssistMode>(
      segments: const [
        ButtonSegment(value: AssistMode.classic, label: Text('Clásico', style: TextStyle(fontSize: 10))),
        ButtonSegment(value: AssistMode.casual, label: Text('Casual', style: TextStyle(fontSize: 10))),
        ButtonSegment(value: AssistMode.expert, label: Text('Experto', style: TextStyle(fontSize: 10))),
        ButtonSegment(value: AssistMode.extreme, label: Text('Extremo', style: TextStyle(fontSize: 10))),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        foregroundColor: WidgetStateProperty.all(Colors.white),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? CandyColors.pink : Colors.transparent,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

// ── Shared widgets ───────────────────────────────────────────────────────────

/// A candy panel with its own colored banner.
class _Section extends StatelessWidget {
  final String title;
  final Color color;
  final List<Widget> children;

  const _Section({required this.title, required this.color, required this.children});

  @override
  Widget build(BuildContext context) {
    return CandyPanel(
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CandyBanner(title, color: color, fontSize: 15),
              ),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: _IconBubble(icon: icon, color: iconColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white60),
      onTap: onTap,
    );
  }
}

class _OpacitySlider extends StatelessWidget {
  final double value;
  final bool active;
  final ValueChanged<double> onChanged;

  const _OpacitySlider({
    required this.value,
    required this.active,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8),
      child: Row(
        children: [
          const SizedBox(width: 44),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Intensidad',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.tealAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${(value * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.tealAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: value,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  activeColor: Colors.tealAccent,
                  inactiveColor: Colors.white.withValues(alpha: 0.1),
                  onChanged: active ? onChanged : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: _IconBubble(icon: icon, color: iconColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: CandyColors.green,
        activeThumbColor: Colors.white,
      ),
      onTap: () => onChanged(!value),
    );
  }
}

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBubble({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.alphaBlend(color.withValues(alpha: 0.75), const Color(0xFF200A52)),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(icon, size: 21, color: Colors.white),
      );
}
