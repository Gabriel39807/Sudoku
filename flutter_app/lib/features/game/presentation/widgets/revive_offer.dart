import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../economy/application/wallet_provider.dart';
import '../../../economy/domain/economy_config.dart';
import '../../application/game_provider.dart';

Future<bool> showReviveDialog(BuildContext context, {required int stock}) async {
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('¿Revivir?'),
        content: const Text('Puedes continuar esta partida usando un Revivir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('NO, GRACIAS'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('REVIVIR ($stock)'),
          ),
        ],
      ),
    ),
  );
  return accepted ?? false;
}

/// Offers a revive after a defeat. Returns true when the game goes on, so the
/// caller must not show the defeat.
Future<bool> offerRevive(BuildContext context, WidgetRef ref) async {
  final stock = ref.read(walletProvider).reviveConsumables;
  final used = ref.read(gameProvider).revivesUsed;
  if (stock <= 0 || used >= EconomyConfig.maxRevivesPerGame) return false;
  if (!await showReviveDialog(context, stock: stock) || !context.mounted) return false;
  return ref.read(gameProvider.notifier).useRevive();
}
