import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router/router.dart';
import 'app/theme/theme.dart';
import 'features/customization/application/customization_provider.dart';
import 'features/rewards/presentation/reward_overlay_widget.dart';
import 'features/challenge/application/streak_event.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SudokuApp(),
    ),
  );
}

class SudokuApp extends ConsumerWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<StreakEvent?>(streakEventProvider, (prev, event) {
      if (event == null) return;
      String msg;
      if (event is StreakShieldConsumed) {
        msg = '\u00a1Protector de racha consumido! Te quedan ${event.remaining}.';
      } else if (event is StreakLost) {
        msg = '\u00a1Perdiste tu racha! No ten\u00edas suficientes protectores.';
      } else {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        backgroundColor: event is StreakLost ? Colors.redAccent : const Color(0xFFE91E63),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ));
      ref.read(streakEventProvider.notifier).emit(null);
    });

    final palette = ref.watch(customizationProvider).palette;
    return MaterialApp.router(
      title: 'Sudoku Classic',
      theme: buildTheme(palette),
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Stack(
        children: [
          if (child != null) child,
          const RewardOverlayWidget(),
        ],
      ),
    );
  }
}
