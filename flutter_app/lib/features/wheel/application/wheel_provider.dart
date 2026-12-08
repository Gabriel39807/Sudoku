import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../domain/wheel_claim.dart';
import '../domain/wheel_reward.dart';
import '../data/wheel_storage.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../../core/time/global_time_service.dart';

enum WheelStatus { ready, spinning, reward, cooldown, offline }

/// Result of trying to buy a spin pack with tokens.
enum SpinPurchaseOutcome {
  success,
  insufficientTokens,

  /// The pack would take the stored spins above `EconomyConfig.wheelMaxStoredSpins`.
  /// Refused (not clamped) so the player never pays for spins that are dropped.
  spinLimit,
}

class WheelState {
  final WheelStatus status;
  final bool hasFreeSpin;
  final int extraSpins;
  final WheelReward? lastReward;
  final int targetIndex;
  final bool isOnline;
  final String timeUntilReset;
  final int adSpins;
  final int remainingSeconds;

  /// A x2 prize is pending: the next prize that can be doubled is doubled.
  final bool doubleNext;

  const WheelState({
    this.status = WheelStatus.cooldown,
    this.hasFreeSpin = false,
    this.extraSpins = 0,
    this.lastReward,
    this.targetIndex = 0,
    this.isOnline = true,
    this.timeUntilReset = '',
    this.adSpins = 0,
    this.remainingSeconds = 0,
    this.doubleNext = false,
  });

  WheelState copyWith({
    WheelStatus? status,
    bool? hasFreeSpin,
    int? extraSpins,
    WheelReward? lastReward,
    int? targetIndex,
    bool? clearReward,
    bool? isOnline,
    String? timeUntilReset,
    int? adSpins,
    int? remainingSeconds,
    bool? doubleNext,
  }) => WheelState(
    status: status ?? this.status,
    hasFreeSpin: hasFreeSpin ?? this.hasFreeSpin,
    extraSpins: extraSpins ?? this.extraSpins,
    lastReward: clearReward == true ? null : (lastReward ?? this.lastReward),
    targetIndex: targetIndex ?? this.targetIndex,
    isOnline: isOnline ?? this.isOnline,
    timeUntilReset: timeUntilReset ?? this.timeUntilReset,
    adSpins: adSpins ?? this.adSpins,
    remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    doubleNext: doubleNext ?? this.doubleNext,
  );

  bool get canSpin =>
    isOnline &&
    status != WheelStatus.spinning &&
    (hasFreeSpin || extraSpins > 0 || adSpins > 0);
}

final wheelProvider = NotifierProvider<WheelNotifier, WheelState>(
  WheelNotifier.new,
);

class WheelNotifier extends Notifier<WheelState> {
  StreamSubscription? _connectivitySub;
  Timer? _resetTimer;
  bool _mounted = false;

  @override
  WheelState build() {
    _mounted = true;
    ref.onDispose(() {
      _mounted = false;
      _connectivitySub?.cancel();
      _resetTimer?.cancel();
    });
    _init();
    return const WheelState();
  }

  Future<void> _init() async {
    await Future.wait([_syncTimeAndState(), _listenConnectivity()]);
  }

  Future<void> _syncTimeAndState() async {
    final service = GlobalTimeService.instance;
    final serverTime = await service.serverNow();
    final valid = await service.isTimeValid(serverTime);
    if (!valid) {
      state = state.copyWith(status: WheelStatus.cooldown, isOnline: true);
      return;
    }

    final hasFree = await WheelStorage.hasFreeSpinAvailable();
    final extras = await WheelStorage.getExtraSpins();
    final adSpins = await WheelStorage.getAdSpins();
    final doubleNext = await WheelStorage.isDoubleNextArmed();
    final timeUntil = await service.timeUntilResetFormatted();
    final remainingDur = await service.timeUntilNextReset();
    final remainingSecs = remainingDur.inSeconds.clamp(0, 86400);
    final canDoAnything = hasFree || extras > 0 || adSpins > 0;

    state = state.copyWith(
      status: canDoAnything ? WheelStatus.ready : WheelStatus.cooldown,
      hasFreeSpin: hasFree,
      extraSpins: extras,
      adSpins: adSpins,
      doubleNext: doubleNext,
      isOnline: true,
      timeUntilReset: timeUntil,
      remainingSeconds: remainingSecs,
    );

    _startResetCountdown();
  }

  Future<void> _listenConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();
      final online = !result.contains(ConnectivityResult.none);
      if (online != state.isOnline) {
        state = state.copyWith(
          isOnline: online,
          status: online ? (state.hasFreeSpin || state.extraSpins > 0 ? WheelStatus.ready : WheelStatus.cooldown) : WheelStatus.offline,
        );
      }
      _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
        final online = !result.contains(ConnectivityResult.none);
        if (online != state.isOnline && _mounted) {
          state = state.copyWith(
            isOnline: online,
            status: online
                ? (state.hasFreeSpin || state.extraSpins > 0 ? WheelStatus.ready : WheelStatus.cooldown)
                : WheelStatus.offline,
          );
          if (online) _syncTimeAndState();
        }
      });
    } catch (_) {
      state = state.copyWith(isOnline: false, status: WheelStatus.offline);
    }
  }

  void _startResetCountdown() {
    _resetTimer?.cancel();
    _resetTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!_mounted) return;
      final remaining = state.remainingSeconds - 1;
      if (remaining <= 0) {
        await _syncTimeAndState();
        return;
      }
      state = state.copyWith(remainingSeconds: remaining);
      if (remaining % 30 == 0) {
        final hasFree = await WheelStorage.hasFreeSpinAvailable();
        if (hasFree != state.hasFreeSpin && _mounted) {
          await _syncTimeAndState();
        }
      }
    });
  }



  // ── Spin ────────────────────────────────────────────────────────────────

  Future<WheelReward> spin() async {
    if (!state.canSpin) throw Exception('No se puede girar');

    final index = pickWeightedIndex();
    final reward = wheelSegments[index].reward;

    if (state.hasFreeSpin) {
      await WheelStorage.useFreeSpin();
      state = state.copyWith(
        status: WheelStatus.spinning,
        targetIndex: index,
        hasFreeSpin: false,
        lastReward: null,
      );
    } else if (state.extraSpins > 0) {
      await WheelStorage.useExtraSpin();
      final remaining = await WheelStorage.getExtraSpins();
      state = state.copyWith(
        status: WheelStatus.spinning,
        targetIndex: index,
        extraSpins: remaining,
        lastReward: null,
      );
    } else if (state.adSpins > 0) {
      await WheelStorage.useAdSpin();
      final remaining = await WheelStorage.getAdSpins();
      state = state.copyWith(
        status: WheelStatus.spinning,
        targetIndex: index,
        adSpins: remaining,
        lastReward: null,
      );
    }

    return reward;
  }

  // ── Claim ───────────────────────────────────────────────────────────────

  /// Gives the player what [reward] says and returns what really happened.
  ///
  /// - Tokens, gems and spins are added as shown.
  /// - Hints and advanced notes go to the inventory. Units that do not fit
  ///   (cap reached) are paid back in tokens at the shop price, and the claim
  ///   says so ([WheelClaim.notice]).
  /// - `x2_reward` arms a x2: the next prize that can be doubled is doubled.
  ///   "Try again" and another x2 keep it pending (it is never lost or stacked).
  Future<WheelClaim> claimReward(WheelReward reward) async {
    final wallet = ref.read(walletProvider.notifier);
    final pendingDouble = await WheelStorage.isDoubleNextArmed();
    final multiplier = pendingDouble && reward.canBeDoubled ? 2 : 1;
    final desired = reward.amountWith(multiplier);
    var granted = 0;
    var compensation = 0;

    switch (reward.kind) {
      case WheelPrizeKind.tokens:
        await wallet.addTokens(desired);
        granted = desired;
      case WheelPrizeKind.gems:
        await wallet.addGems(desired);
        granted = desired;
      case WheelPrizeKind.hints:
      case WheelPrizeKind.advancedNotes:
        final type = reward.consumable!;
        granted = await wallet.addConsumable(type, desired);
        compensation = WheelClaim.compensationTokensFor(type, desired - granted);
        if (compensation > 0) await wallet.addTokens(compensation);
      case WheelPrizeKind.freeSpin:
        await WheelStorage.addExtraSpins(desired);
        granted = desired;
      case WheelPrizeKind.doubleNext:
      case WheelPrizeKind.tryAgain:
        break;
    }

    final armed = reward.isX2Reward;
    final keeps = pendingDouble && multiplier == 1 && !armed;
    final doubleAfter = armed || keeps;
    if (doubleAfter != pendingDouble) await WheelStorage.setDoubleNext(doubleAfter);

    final extras = await WheelStorage.getExtraSpins();
    final canDoAnything = state.hasFreeSpin || extras > 0 || state.adSpins > 0;
    state = state.copyWith(
      status: canDoAnything ? WheelStatus.ready : WheelStatus.cooldown,
      extraSpins: extras,
      doubleNext: doubleAfter,
      lastReward: reward,
      clearReward: false,
    );
    return WheelClaim(
      reward: reward,
      multiplier: multiplier,
      desired: desired,
      granted: granted,
      compensationTokens: compensation,
      armedDouble: armed,
      keepsDouble: keeps,
    );
  }

  void clearReward() {
    state = state.copyWith(
      clearReward: true,
      status: state.hasFreeSpin || state.extraSpins > 0 || state.adSpins > 0
          ? WheelStatus.ready
          : WheelStatus.cooldown,
    );
  }

  Future<void> refreshExtraSpins() async {
    final extras = await WheelStorage.getExtraSpins();
    final adSpins = await WheelStorage.getAdSpins();
    final doubleNext = await WheelStorage.isDoubleNextArmed();
    state = state.copyWith(extraSpins: extras, adSpins: adSpins, doubleNext: doubleNext);
  }

  /// The spin a rewarded ad pays for.
  Future<void> addAdSpin() async {
    await WheelStorage.addAdSpin();
    final adSpins = await WheelStorage.getAdSpins();
    state = state.copyWith(
      adSpins: adSpins,
      status: state.status == WheelStatus.spinning ? state.status : WheelStatus.ready,
    );
  }

  /// Buys [spins] spins for [cost] tokens. Nothing is charged unless the
  /// outcome is [SpinPurchaseOutcome.success].
  Future<SpinPurchaseOutcome> buyWithTokens(int cost, int spins) async {
    final stored = await WheelStorage.getExtraSpins();
    if (stored + spins > EconomyConfig.wheelMaxStoredSpins) return SpinPurchaseOutcome.spinLimit;
    final ok = await ref.read(walletProvider.notifier).spendTokens(cost);
    if (!ok) return SpinPurchaseOutcome.insufficientTokens;
    await WheelStorage.addExtraSpins(spins);
    final extras = await WheelStorage.getExtraSpins();
    state = state.copyWith(extraSpins: extras, status: WheelStatus.ready);
    return SpinPurchaseOutcome.success;
  }
}
