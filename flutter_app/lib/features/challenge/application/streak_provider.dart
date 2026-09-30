import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/daily_streak.dart';
import '../data/streak_storage.dart';
import 'streak_event.dart';
import '../../economy/application/wallet_provider.dart';

class StreakNotifier extends Notifier<DailyStreak> {
  @override
  DailyStreak build() {
    _load();
    return const DailyStreak();
  }

  Future<void> _load() async {
    state = await StreakStorage.load();
  }

  Future<void> reload() async {
    state = await StreakStorage.load();
  }

  /// Registra una victoria diaria y calcula la nueva racha.
  ///
  /// ## Lógica de racha
  ///
  /// La racha representa días consecutivos con actividad (victoria en
  /// daily challenge o campaña). Si el usuario no juega durante un día
  /// completo, la racha se pierde a menos que tenga Protectores de Racha.
  ///
  /// ## Consumo de Protectores
  ///
  /// - Cada Protector cubre exactamente 1 día perdido.
  /// - Se consumen automáticamente del Wallet al registrar la victoria.
  /// - Máximo acumulable: 3 (definido en Wallet.maxStreakShields).
  /// - Si los protectores cubren todos los días perdidos, la racha continúa.
  /// - Si faltan más días que protectores, la racha se pierde.
  ///
  /// ## Ejemplo
  ///
  /// Racha 20, 3 protectores. Ausencia 4 días.
  /// Día 1 → consume 1 protector
  /// Día 2 → consume 1 protector
  /// Día 3 → consume 1 protector
  /// Día 4 → sin protector → racha perdida.
  ///
  /// Resultado: racha reiniciada a 1.
  Future<void> onDailyWin() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final lastDate = state.lastDailyDate != null
        ? DateTime(state.lastDailyDate!.year, state.lastDailyDate!.month,
            state.lastDailyDate!.day)
        : null;

    if (lastDate == today) return;

    int newStreak;
    bool shieldConsumed = false;
    bool streakLost = false;

    if (lastDate == null) {
      newStreak = 1;
    } else {
      final diff = today.difference(lastDate).inDays;

      if (diff == 0) {
        return;
      } else if (diff == 1) {
        newStreak = state.currentStreak + 1;
      } else {
        final daysMissed = diff - 1;
        final walletNotifier = ref.read(walletProvider.notifier);

        int consumed = 0;
        for (int i = 0; i < daysMissed; i++) {
          final ok = await walletNotifier.consumeStreakShield();
          if (ok) {
            consumed++;
          } else {
            break;
          }
        }

        if (consumed > 0) {
          shieldConsumed = true;
        }

        if (consumed >= daysMissed) {
          newStreak = state.currentStreak + 1;
        } else {
          newStreak = 1;
          streakLost = true;
        }
      }
    }

    final newBest = newStreak > state.bestStreak ? newStreak : state.bestStreak;

    state = DailyStreak(
      currentStreak: newStreak,
      bestStreak: newBest,
      lastDailyDate: today,
    );

    await StreakStorage.save(state);

    if (streakLost) {
      ref.read(streakEventProvider.notifier).emit(const StreakLost());
    } else if (shieldConsumed) {
      final remaining = ref.read(walletProvider).streakShields;
      ref.read(streakEventProvider.notifier).emit(
          StreakShieldConsumed(remaining));
    }
  }
}

final streakProvider = NotifierProvider<StreakNotifier, DailyStreak>(
  StreakNotifier.new,
);
