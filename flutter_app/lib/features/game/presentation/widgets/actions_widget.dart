import 'game_area_layout.dart';
import '../../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../campaign/domain/campaign_level_rules.dart';
import '../../application/game_provider.dart';
import '../../domain/game_state.dart';
import '../../../settings/application/settings_provider.dart';
import '../../../settings/domain/settings_model.dart';
import '../../../../shared/widgets/game_modal_card.dart';
import '../../../../features/smart_hints/domain/hint_target_keys.dart';
import '../../../economy/application/wallet_provider.dart';
import '../../../economy/domain/economy_config.dart';
import '../../../../l10n/l10n.dart';

class ActionsWidget extends ConsumerWidget {
  final VoidCallback? onShopRequested;
  final HintTargetKeys? hintKeys;

  const ActionsWidget({super.key, this.onShopRequested, this.hintKeys});

  /// Dark panel behind the buttons: the landscape under them can be bright.
  static const panelKey = ValueKey('actions_panel');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pencilMode = ref.watch(
      gameProvider.select((state) => state.pencilMode),
    );
    final advancedNotes = ref.watch(
      gameProvider.select((state) => state.advancedNotesEnabled),
    );
    final canUndo = ref.watch(
      gameProvider.select((state) => state.undoStack.isNotEmpty),
    );
    final remainingHints = ref.watch(
      gameProvider.select((state) => state.remainingHints),
    );
    final assistMode = ref.watch(
      settingsProvider.select((s) => s.assistMode),
    );
    // Limits of the campaign level (boss mechanics): locked buttons stay visible
    // with a lock so the player knows why they do not work.
    final rules = ref.watch(gameProvider.select((state) => state.rules));
    final notesLocked = rules != null && !rules.allowNotes;
    final advNotesLocked = rules != null && !rules.allowAdvancedNotes;
    final hintsLocked = rules?.boss != null && !rules!.boss!.allowHints;
    final shieldStock = ref.watch(walletProvider.select((w) => w.errorShieldConsumables));
    final freezeStock = ref.watch(walletProvider.select((w) => w.timeFreezeConsumables));
    final shieldActive = ref.watch(gameProvider.select((s) => s.mistakeShields > 0));
    final freezeActive = ref.watch(gameProvider.select((s) => s.freezeMs > 0));
    final shieldsLeft = ref.watch(gameProvider.select((s) => s.shieldsUsed < EconomyConfig.maxErrorShieldsPerGame));
    final freezesLeft = ref.watch(gameProvider.select((s) => s.freezesUsed < EconomyConfig.maxTimeFreezesPerGame));
    final boughtLeft = EconomyConfig.maxBoughtHintsPerGame -
        ref.watch(gameProvider.select((s) => s.boughtHintsUsed));
    final hintStock = ref.watch(walletProvider.select((w) => w.hintConsumables));
    final isExtreme = assistMode == AssistMode.extreme;
    final isExpert = assistMode == AssistMode.expert;
    final showHints = !isExpert && !isExtreme && (rules?.allowHints ?? true);
    final hintLabel = remainingHints < 0
        ? context.l10n.gamePistaIlim
        : context.l10n.gamePistaN(remainingHints > 0 ? remainingHints : hintStock.clamp(0, boughtLeft).toInt());

    final buttons = <Widget>[
      _ActionButton(
        icon: Icons.undo,
        label: context.l10n.gameDeshacer,
        onTap: canUndo ? () => ref.read(gameProvider.notifier).undo() : null,
        isDisabled: !canUndo,
      ),
      _ActionButton(
        icon: Icons.backspace_outlined,
        label: context.l10n.gameBorrar,
        key: hintKeys?.erase,
        onTap: () => ref.read(gameProvider.notifier).erase(),
      ),
      _ActionButton(
        icon: Icons.edit,
        label: notesLocked ? context.l10n.gameSinNotas : context.l10n.gameLapiz,
        key: hintKeys?.notes,
        isActive: pencilMode,
        locked: notesLocked,
        onTap: notesLocked
            ? () => _showLockedMessage(context, rules, 'notas')
            : () => ref.read(gameProvider.notifier).togglePencil(),
      ),
      _ActionButton(
        icon: Icons.auto_awesome,
        label: advNotesLocked ? context.l10n.gameSinNotas : context.l10n.gameNotas,
        key: hintKeys?.advNotes,
        isActive: advancedNotes,
        locked: advNotesLocked,
        onTap: advNotesLocked
            ? () => _showLockedMessage(context, rules,  context.l10n.gameNotasAvanzadas)
            : () async {
          final ok = await ref.read(gameProvider.notifier).toggleAdvancedNotes();
          if (!ok && context.mounted) {
            final wantsShop = await _showNoAvancedNotesDialog(context);
            if (wantsShop) onShopRequested?.call();
          }
        },
      ),
      if (hintsLocked)
        _ActionButton(
          icon: Icons.lightbulb_outline,
          label: context.l10n.gameSinPistas,
          locked: true,
          onTap: () => _showLockedMessage(context, rules, 'pistas'),
        )
      else if (showHints)
        _ActionButton(
          icon: Icons.lightbulb_outline,
          label: hintLabel,
          onTap: () async {
            final result = await ref.read(gameProvider.notifier).useHint();
            if (result == HintResult.noSelection) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.gameSeleccionaUnaCasilla)),
              );
            } else if (result == HintResult.limitReached && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.gameLlegasteAlLimiteDe)),
              );
            } else if (result == HintResult.noHints && context.mounted) {
              final wantsShop = await _showNoHintsDialog(context);
              if (wantsShop) onShopRequested?.call();
            }
          },
        ),
      if ((shieldStock > 0 && shieldsLeft) || shieldActive)
        _ActionButton(
          icon: Icons.gpp_good_outlined,
          label: shieldActive ? context.l10n.gameEscudoOn : context.l10n.gameEscudo(shieldStock),
          isActive: shieldActive,
          onTap: shieldActive
              ? null
              : () => ref.read(gameProvider.notifier).useErrorShield(),
        ),
      if ((freezeStock > 0 && freezesLeft) || freezeActive)
        _ActionButton(
          icon: Icons.ac_unit,
          label: freezeActive ? context.l10n.gameCongelado : context.l10n.gameCongelar(freezeStock),
          isActive: freezeActive,
          onTap: freezeActive
              ? null
              : () => ref.read(gameProvider.notifier).useTimeFreeze(),
        ),
      if (!isExtreme)
        _ActionButton(
          icon: Icons.pause,
          label: context.l10n.gamePausa,
          onTap: () => ref.read(gameProvider.notifier).togglePause(),
        ),
    ];

    // On tablets the row grows to use the width; on phones it only shrinks.
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Padding(
      // Keeps the panel off the screen edges.
      padding: EdgeInsets.symmetric(horizontal: GameAreaLayout.isWide(context) ? 3 : 12),
      child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: tablet ? 640 : double.infinity),
        child: SizedBox(
        // A fixed height lets the FittedBox grow the row, not only shrink it.
        height: tablet ? 96 : null,
        child: FittedBox(
        fit: tablet ? BoxFit.contain : BoxFit.scaleDown,
        child: Container(
          key: panelKey,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xB30B1020),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: buttons,
          ),
        ),
      ),
      ),
      ),
    ),
    );
  }
}

void _showLockedMessage(BuildContext context, CampaignLevelRules? rules, String what) {
  final boss = rules?.boss?.type.label ?? '';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(context.l10n.gameJefeNoSePueden(boss, what))),
  );
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;
  final bool isDisabled;

  /// The level forbids this action (boss rule): shown dimmed with a lock.
  final bool locked;

  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.isDisabled = false,
    this.locked = false,
  });

  static final _colors = <IconData, Color>{
    Icons.undo: CandyColors.blue,
    Icons.backspace_outlined: CandyColors.red,
    Icons.edit: CandyColors.purple,
    Icons.auto_awesome: Color(0xFF14B8A6),
    Icons.lightbulb_outline: CandyColors.orange,
    Icons.gpp_good_outlined: CandyColors.green,
    Icons.ac_unit: Color(0xFF38BDF8),
    Icons.pause: CandyColors.pink,
  };

  @override
  Widget build(BuildContext context) {
    final dim = isDisabled || locked;
    final color = dim ? const Color(0xFF6E679E) : _colors[icon] ?? CandyColors.blue;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(color, Colors.white, 0.28)!, color],
                ),
                border: Border.all(
                  color: isActive ? CandyColors.gold : Colors.white.withValues(alpha: dim ? 0.35 : 0.95),
                  width: isActive ? 3.5 : 2,
                ),
                boxShadow: const [BoxShadow(color: Color(0x80200A52), offset: Offset(0, 3))],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 24, color: Colors.white.withValues(alpha: dim ? 0.55 : 1)),
                  if (locked) const Icon(Icons.lock_outline, size: 17, color: Colors.redAccent),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isActive ? CandyColors.gold : Colors.white.withValues(alpha: dim ? 0.6 : 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> _showNoHintsDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => GameModalCard(
      onClose: () => Navigator.pop(ctx, false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lightbulb_outline, size: 40, color: Theme.of(context).primaryColor)
              .animate().fade().scale(begin: Offset(0, 0)),
          const SizedBox(height: 16),
          Text(context.l10n.gameSinPistas,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(context.l10n.gameNoTeQuedanPistas,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.white54)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(context.l10n.economyComprar, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(context.l10n.challengeCancelar, style: TextStyle(fontSize: 13, color: Colors.white54)),
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}

Future<bool> _showNoAvancedNotesDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => GameModalCard(
      onClose: () => Navigator.pop(ctx, false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 40, color: Theme.of(context).primaryColor)
              .animate().fade().scale(begin: Offset(0, 0)),
          const SizedBox(height: 16),
          Text(context.l10n.gameSinNotasAvanzadas,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(context.l10n.gameNoTeQuedanNotas,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.white54)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(context.l10n.economyComprar, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(context.l10n.challengeCancelar, style: TextStyle(fontSize: 13, color: Colors.white54)),
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}