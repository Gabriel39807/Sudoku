import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/candy.dart';
import '../application/notification_controller.dart';
import '../../../l10n/l10n.dart';

/// Asks, once and kindly, whether the game may remind the player of things.
/// The system permission only appears if they say yes here.
Future<void> showNotificationPrompt(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialog) => Consumer(
      builder: (context, ref, _) {
        final controller = ref.read(notificationControllerProvider.notifier);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: CandyPanel(
              accent: CandyColors.blue,
              padding: const EdgeInsets.all(18),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(child: CandyBanner(context.l10n.notificationsTeAvisamos, fontSize: 20)),
                    const SizedBox(height: 14),
                    const Icon(Icons.notifications_active_rounded, size: 72, color: CandyColors.gold)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .rotate(begin: -0.04, end: 0.04, duration: 500.ms, curve: Curves.easeInOut),
                    const SizedBox(height: 10),
                    _Reason(Icons.casino_rounded,  context.l10n.notificationsTuGiroGratisDe),
                    _Reason(Icons.today_rounded,  context.l10n.notificationsHayUnDesafioDiario),
                    _Reason(Icons.local_fire_department_rounded,  context.l10n.notificationsTuRachaEstaEn),
                    const SizedBox(height: 6),
                    Text(context.l10n.notificationsPocosAvisosNuncaMas,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    CandyButton(
                      label: context.l10n.notificationsActivar,
                      color: CandyColors.green,
                      expand: true,
                      fontSize: 16,
                      onPressed: () async {
                        Navigator.pop(dialog);
                        await controller.enable();
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialog);
                        controller.decline();
                      },
                      child: Text(context.l10n.economyAhoraNo, style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _Reason extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Reason(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: CandyColors.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontFamily: CandyFonts.display, fontSize: 16, color: Colors.white, shadows: candyTextShadow)),
          ),
        ],
      ),
    );
  }
}
