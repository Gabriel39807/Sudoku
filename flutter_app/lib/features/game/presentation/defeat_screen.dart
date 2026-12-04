import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/widgets/candy.dart';
import '../application/game_provider.dart';
import 'widgets/game_hud.dart';

class DefeatScreen extends ConsumerWidget {
  final String difficulty;
  const DefeatScreen({super.key, required this.difficulty});

  Future<void> _retry(BuildContext context, WidgetRef ref) async {
    await Future.microtask(() {});
    if (!context.mounted) return;
    context.pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameProvider.notifier).init(difficulty);
    });
  }

  Future<void> _home(BuildContext context) async {
    await Future.microtask(() {});
    if (!context.mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: CandyPanel(
                accent: CandyColors.red,
                radius: 28,
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.heart_broken_rounded, size: 96, color: Color(0xFFFF4D6D))
                        .animate()
                        .scale(begin: const Offset(0.3, 0.3), duration: 600.ms, curve: Curves.elasticOut)
                        .then()
                        .shake(duration: 500.ms),
                    const SizedBox(height: 12),
                    const CandyBanner('DERROTA', color: CandyColors.red, fontSize: 30),
                    const SizedBox(height: 8),
                    Text(difficultyLabel(difficulty),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, letterSpacing: 3, color: CandyColors.gold)),
                    const SizedBox(height: 12),
                    const Text(
                      'Llegaste al máximo de errores.\n¡La próxima sale!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    const SizedBox(height: 22),
                    CandyButton(
                      label: 'REINTENTAR',
                      icon: Icons.replay_rounded,
                      color: CandyColors.green,
                      height: 60,
                      fontSize: 20,
                      expand: true,
                      onPressed: () => _retry(context, ref),
                    ),
                    const SizedBox(height: 12),
                    CandyButton(
                      label: 'MENÚ',
                      icon: Icons.home_rounded,
                      color: CandyColors.blue,
                      expand: true,
                      onPressed: () => _home(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
