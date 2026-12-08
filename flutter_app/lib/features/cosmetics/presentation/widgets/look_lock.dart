import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/candy.dart';
import '../../../economy/application/look_ownership_provider.dart';
import '../../../economy/domain/look_unlocks.dart';
import '../../../economy/presentation/look_purchase.dart';
import '../../../../l10n/l10n.dart';

/// Covers a piece the player does not have yet: it shows how to get it, and a
/// tap explains it or sells it. Owned pieces pass through untouched.
class LookLock extends ConsumerWidget {
  final LookKind kind;
  final String id;
  final VoidCallback onBought;
  final Widget child;

  /// For the pieces kept in their own inventory (avatars, avatar frames and
  /// backgrounds); the others are asked to the look ownership.
  final bool? owned;

  const LookLock(
      {super.key, required this.kind, required this.id, required this.onBought, required this.child, this.owned});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (owned ?? ref.watch(lookOwnershipProvider).owns(kind, id)) return child;
    final rule = LookUnlocks.of(kind, id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _ask(context, ref, rule),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: Opacity(opacity: 0.55, child: child)),
          Align(
            alignment: const Alignment(0, -0.25),
            child: Padding(
              padding: const EdgeInsets.all(4),
              // Tiles can be very narrow: the badge shrinks instead of spilling.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xE6140E3A),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: CandyColors.gold, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock, size: 14, color: CandyColors.gold),
                      const SizedBox(width: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(rule.label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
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

  Future<void> _ask(BuildContext context, WidgetRef ref, LookUnlock rule) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    final name = LookUnlocks.nameOf(kind, id);
    if (rule.gems == null) {
      say(switch (rule) {
        LookUnlock(:final level?) => context.l10n.cosmeticsSeDesbloqueaEnEl(name, level),
        LookUnlock(chest: true) => context.l10n.cosmeticsSeEncuentraEnLos(name),
        LookUnlock(quest: final quest?) when quest.hidden => context.l10n.cosmeticsEsUnSecreto(quest.label),
        _ => '$name: ${rule.label}',
      });
      return;
    }
    if (await confirmAndBuyLook(context, ref, kind: kind, id: id, price: rule.gems!)) onBought();
  }
}
