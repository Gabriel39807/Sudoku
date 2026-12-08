import 'package:go_router/go_router.dart';
import '../../legal/domain/legal_info.dart';
import '../../../shared/vibration_helper.dart';
import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/application/settings_provider.dart';
import '../../settings/domain/settings_model.dart';
import '../../stats/data/stats_storage.dart';
import '../../stats/application/stats_provider.dart';
import '../../../core/audio/audio_settings.dart';
import '../../../l10n/l10n.dart';
import '../application/locale_provider.dart';
import '../../notifications/application/notification_controller.dart';
import '../../notifications/domain/notification_plan.dart';
import '../../notifications/domain/notification_prefs.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final notifier = ref.read(settingsProvider.notifier);
    final audio = ref.watch(audioSettingsProvider);
    final audioNotifier = ref.read(audioSettingsProvider.notifier);

    final modePanel = _Section(
      title: context.l10n.settingsModoDeAsistencia,
      color: CandyColors.pink,
      children: [
        _AssistModeSelector(
          value: settings.assistMode,
          onChanged: notifier.setAssistMode,
        ),
        const SizedBox(height: 10),
        _assistModeDescription(settings.assistMode),
        const SizedBox(height: 6),
        Text(context.l10n.settingsElBonoUsaEl,
          style: TextStyle(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
    final soundPanel = _Section(
      title: context.l10n.settingsSonidoYVibracion,
      color: CandyColors.blue,
      children: [
        _SettingsSwitch(
          icon: Icons.volume_up_rounded,
          iconColor: CandyColors.blue,
          title: context.l10n.settingsSonido,
          subtitle: context.l10n.settingsEfectosAlJugar,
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
          title: context.l10n.settingsMusica,
          subtitle: context.l10n.settingsMelodiasDelMenuY,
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
            title: context.l10n.settingsVibrarAlError,
            subtitle: ref.watch(vibrationMotorProvider).asData?.value == false
                ? context.l10n.settingsEsteDispositivoNoTiene
                :  context.l10n.settingsAlErrarUnNumero,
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
      title: context.l10n.settingsTableroYAyudas,
      color: CandyColors.green,
      children: [
          _SettingsSwitch(
            icon: Icons.center_focus_strong,
            iconColor: Colors.purpleAccent,
            title: context.l10n.settingsResaltarRegionSeleccionada,
            subtitle: context.l10n.settingsIluminarFilaColumnaY,
            value: settings.highlightRegion,
            onChanged: (v) => notifier.setHighlightRegion(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.numbers,
            iconColor: Colors.tealAccent,
            title: context.l10n.settingsResaltarIguales,
            subtitle: context.l10n.settingsIluminarTodasLasCeldas,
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
            title: context.l10n.settingsAnimacionesTablero,
            subtitle: context.l10n.settingsEfectosVisualesAlCompletar,
            value: settings.boardAnimations,
            onChanged: (v) => notifier.setBoardAnimations(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.grid_on,
            iconColor: Colors.amberAccent,
            title: context.l10n.settingsSubcuadrosIntensos,
            subtitle: context.l10n.settingsMayorContrasteEnBordes,
            value: settings.intenseSubgrids,
            onChanged: (v) => notifier.setIntenseSubgrids(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.auto_fix_high,
            iconColor: Colors.greenAccent,
            title: context.l10n.settingsMostrarAutocompletar,
            subtitle: context.l10n.settingsBotonParaCompletarAutomaticamente,
            value: settings.showAutoComplete,
            onChanged: (v) => notifier.setShowAutoComplete(v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.auto_awesome,
            iconColor: Colors.cyanAccent,
            title: context.l10n.settingsAutoCandidatos,
            subtitle: context.l10n.settingsConLasNotasAvanzadas,
            value: settings.autoCandidates,
            onChanged: (v) => notifier.setAutoCandidates(v),
          ),

      ],
    );
    final dataPanel = _Section(
      title: context.l10n.settingsDatos,
      color: CandyColors.red,
      children: [
          _SettingsTile(
            icon: Icons.history,
            iconColor: Colors.orangeAccent,
            title: context.l10n.settingsResetTablerosJugados,
            subtitle: context.l10n.settingsPermiteVolverAJugar,
            onTap: () => _confirmAction(
              context,
              title: context.l10n.settingsResetearHistorialDeTableros,
              content: context.l10n.settingsSeBorraraElRegistro,
              onConfirm: () async {
                await StatsStorage.resetPlayedBoards();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.settingsHistorialDeTablerosReseteado)),
                  );
                }
              },
            ),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.delete_outline,
            iconColor: Colors.redAccent,
            title: context.l10n.settingsResetDeEstadisticas,
            subtitle: context.l10n.settingsBorraTablerosJugadosEstadisticas,
            onTap: () => _confirmAction(
              context,
              title: context.l10n.settingsResetearEstadisticas,
              content: context.l10n.settingsSeBorraranEstadisticasY,
              onConfirm: () async {
                await StatsStorage.resetAllGameData();
                ref.invalidate(statsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.settingsEstadisticasReseteadas)),
                  );
                }
              },
            ),
          ),
      ],
    );

    final notices = ref.watch(notificationControllerProvider);
    final noticeController = ref.read(notificationControllerProvider.notifier);
    final on = notices.decision == NoticeDecision.enabled;
    final noticesPanel = _Section(
      title: context.l10n.settingsAvisos,
      color: CandyColors.orange,
      children: [
        _SettingsSwitch(
          icon: Icons.notifications_active_outlined,
          iconColor: Colors.amberAccent,
          title: context.l10n.settingsRecordatorios,
          subtitle: context.l10n.settingsPocosAvisosNuncaMas,
          value: on,
          onChanged: (v) => v ? noticeController.enable() : noticeController.turnOff(),
        ),
        if (on) ...[
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.casino_outlined,
            iconColor: Colors.pinkAccent,
            title: context.l10n.settingsGiroGratisDeLa,
            subtitle: context.l10n.settingsCuandoVuelveAEstar,
            value: notices.freeSpin,
            onChanged: (v) => noticeController.setNotice(NoticeKind.freeSpin, v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.today_outlined,
            iconColor: Colors.lightBlueAccent,
            title: context.l10n.settingsDesafioDiario,
            subtitle: context.l10n.settingsSiTodaviaNoHas,
            value: notices.dailyChallenge,
            onChanged: (v) => noticeController.setNotice(NoticeKind.dailyChallenge, v),
          ),
          const Divider(color: Colors.white12),
          _SettingsSwitch(
            icon: Icons.local_fire_department_outlined,
            iconColor: Colors.orangeAccent,
            title: context.l10n.settingsRachaEnRiesgo,
            subtitle: context.l10n.settingsAntesDeQueSe,
            value: notices.streakRisk,
            onChanged: (v) => noticeController.setNotice(NoticeKind.streakRisk, v),
          ),
        ],
      ],
    );

    final chosen = ref.watch(localeProvider);
    final languagePanel = _Section(
      title: context.l10n.settingsLanguageTitle,
      color: CandyColors.green,
      children: [
        _LanguageChoice(
          label: context.l10n.languageAutomatic,
          hint: context.l10n.languageAutomaticHint,
          selected: chosen == null,
          onTap: () => ref.read(localeProvider.notifier).choose(null),
        ),
        for (final locale in supportedLocales) ...[
          const Divider(color: Colors.white12),
          _LanguageChoice(
            label: languageNames[locale.languageCode]!,
            selected: chosen == locale,
            onTap: () => ref.read(localeProvider.notifier).choose(locale),
          ),
        ],
      ],
    );

    final legalPanel = _Section(
      title: context.l10n.settingsLegalYAyuda,
      color: CandyColors.blue,
      children: [
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: Colors.lightBlueAccent,
            title: context.l10n.settingsPoliticaDePrivacidad,
            subtitle: context.l10n.settingsQueDatosUsaEl,
            onTap: () => context.push('/legal/privacy'),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.gavel,
            iconColor: Colors.amberAccent,
            title: context.l10n.settingsTerminosDeUso,
            subtitle: context.l10n.settingsReglasDelJuegoY,
            onTap: () => context.push('/legal/terms'),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.casino_outlined,
            iconColor: Colors.pinkAccent,
            title: context.l10n.settingsProbabilidades,
            subtitle: context.l10n.settingsQuePuedeSalirEn,
            onTap: () => context.push('/legal/odds'),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.shopping_bag_outlined,
            iconColor: Colors.orangeAccent,
            title: context.l10n.settingsComprasYReembolsos,
            subtitle: context.l10n.settingsPagosRetractoYReversion,
            onTap: () => context.push('/legal/purchases'),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.ondemand_video,
            iconColor: Colors.purpleAccent,
            title: context.l10n.settingsAnuncios,
            subtitle: context.l10n.settingsAnunciosConRecompensaY,
            onTap: () => context.push('/legal/ads'),
          ),
          const Divider(color: Colors.white12),
          _SettingsTile(
            icon: Icons.description_outlined,
            iconColor: Colors.greenAccent,
            title: context.l10n.settingsLicencias,
            subtitle: context.l10n.settingsFuentesYBibliotecasDe,
            onTap: () => context.push('/legal/licenses'),
          ),
          const Divider(color: Colors.white12),
          Text(context.l10n.settingsContacto(LegalInfo.appName, LegalInfo.version, LegalInfo.contact),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: CandyBanner(context.l10n.settingsAjustes, color: CandyColors.purple, fontSize: 20),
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
                            Expanded(child: column([modePanel, soundPanel, noticesPanel, languagePanel, dataPanel])),
                            const SizedBox(width: 14),
                            Expanded(child: column([boardPanel, legalPanel])),
                          ],
                        )
                      : column([modePanel, soundPanel, noticesPanel, languagePanel, boardPanel, dataPanel, legalPanel]),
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
      AssistMode.classic => currentL10n.settingsErroresIlimitadosYPistas,
      AssistMode.casual => currentL10n.settingsMaximo3ErroresCon,
      AssistMode.expert => currentL10n.settingsT3ErroresSinPistas,
      AssistMode.extreme => currentL10n.settingsT1VidaSinPausa,
    };

    return Padding(
      padding: EdgeInsets.only(left: 8),
      child: Text(text, style: TextStyle(fontSize: 12, color: Colors.white70, fontStyle: FontStyle.italic)),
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
            child: Text(context.l10n.settingsCancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.settingsContinuar, style: TextStyle(color: Colors.redAccent)),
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

  _AssistModeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AssistMode>(
      segments: [
        ButtonSegment(value: AssistMode.classic, label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.settingsClasico, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 12)))),
        ButtonSegment(value: AssistMode.casual, label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.settingsCasual, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 12)))),
        ButtonSegment(value: AssistMode.expert, label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.settingsExperto, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 12)))),
        ButtonSegment(value: AssistMode.extreme, label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.settingsExtremo, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 12)))),
      ],
      showSelectedIcon: false,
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
                      child: Text(context.l10n.settingsIntensidad,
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

class _LanguageChoice extends StatelessWidget {
  final String label;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageChoice({required this.label, this.hint, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: hint == null ? null : Text(hint!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? CandyColors.gold : Colors.white54,
      ),
      selected: selected,
      onTap: onTap,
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
