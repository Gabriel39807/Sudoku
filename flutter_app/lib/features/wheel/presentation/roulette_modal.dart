import '../../../core/audio/audio_events.dart';
import '../../../core/audio/sfx.dart';
import 'dart:math' as math;
import '../../../shared/widgets/candy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/wheel_reward.dart';
import '../application/wheel_provider.dart';
import '../domain/wheel_claim.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/theme/theme_palette.dart';
import '../../economy/application/wallet_provider.dart';
import '../../economy/domain/economy_config.dart';
import '../../economy/domain/wallet.dart';
import 'widgets/double_badge.dart';
import 'widgets/future_monetization.dart';
import '../../../ui/currency/currency_type.dart';
import '../../economy/presentation/not_enough_dialog.dart';
import 'widgets/purchase_feedback.dart';
import 'widgets/result_overlay.dart';
import 'widgets/spin_button.dart';
import 'widgets/token_shop.dart';
import 'widgets/wheel_close_button.dart';
import 'widgets/wheel_particles.dart';
import 'widgets/wheel_section.dart';
import 'widgets/wheel_status_header.dart';
import '../../../l10n/l10n.dart';

void showRouletteModal(BuildContext context) {
  try {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel:  context.l10n.menuRuleta,
      barrierColor: const Color(0xCC1B0B4B),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim, _) => _RouletteBody(),
    );
  } catch (_) {}
}

class _RouletteBody extends ConsumerStatefulWidget {
  @override
  ConsumerState<_RouletteBody> createState() => _RouletteBodyState();
}

class _RouletteBodyState extends ConsumerState<_RouletteBody>
    with TickerProviderStateMixin {
  late AnimationController _wheelCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _particleCtrl;
  late AnimationController _popupCtrl;
  late AnimationController _purchaseAnimCtrl;

  final _wheelAngle = ValueNotifier<double>(0);
  bool _spinning = false;
  double _spinTarget = 0;
  double _spinStart = 0;
  WheelReward? _pendingReward;
  WheelReward? _resultReward;
  WheelClaim? _claimResult;
  int _resultMultiplier = 1;
  bool _claimed = false;
  bool _popping = false;

  int _purchaseAmount = 0;
  String _purchaseFeedback = '';
  bool _showingLimit = false;

  final _segAngle = 2 * math.pi / wheelSegments.length;
  final _particles = <Particle>[];
  static const _particleCount = 20;

  @override
  void initState() {
    super.initState();
    _wheelCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 4000));
    _wheelCtrl.addListener(_onWheelTick);
    _wheelCtrl.addStatusListener(_onWheelDone);

    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _pulseCtrl.repeat(reverse: true);

    _particleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));
    _particleCtrl.repeat();

    _popupCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    _purchaseAnimCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _purchaseAnimCtrl.addStatusListener(_onPurchaseAnimDone);

    for (var i = 0; i < _particleCount; i++) {
      _particles.add(Particle.random());
    }
  }

  @override
  void dispose() {
    _wheelCtrl.removeListener(_onWheelTick);
    _wheelCtrl.removeStatusListener(_onWheelDone);
    _wheelCtrl.dispose();
    _pulseCtrl.dispose();
    _particleCtrl.dispose();
    _popupCtrl.dispose();
    _purchaseAnimCtrl.removeStatusListener(_onPurchaseAnimDone);
    _purchaseAnimCtrl.dispose();
    _wheelAngle.dispose();
    super.dispose();
  }

  void _onWheelTick() {
    if (!mounted) return;
    _wheelAngle.value = _spinStart +
        (_spinTarget - _spinStart) * Curves.easeOutCubic.transform(_wheelCtrl.value);
    // A click for every wedge that passes under the pointer.
    final wedge = (_wheelAngle.value / _segAngle).floor();
    if (wedge != _wedge) {
      _wedge = wedge;
      Sfx.play(AudioEvent.wheelTick);
    }
  }

  int _wedge = 0;

  void _onWheelDone(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _pendingReward != null) {
      _spinning = false;
      _wheelAngle.value = _spinTarget;
      _popping = true;
      _popupCtrl.forward();
      Sfx.play(AudioEvent.rewardUnlocked);
      // A pending x2 doubles this prize when it is claimed; show it already doubled.
      final doubled = ref.read(wheelProvider).doubleNext && _pendingReward!.canBeDoubled;
      setState(() {
        _resultMultiplier = doubled ? 2 : 1;
        _claimResult = null;
        _resultReward = _pendingReward;
      });
      _claim();
    }
  }

  Future<void> _spin() async {
    if (_spinning || !mounted) return;
    try {
      final reward = await ref.read(wheelProvider.notifier).spin();
      if (!mounted) return;
      _pendingReward = reward;
      _claimed = false;
      final idx = wheelSegments.indexWhere((s) => s.reward.id == reward.id);
      if (idx < 0) return;

      final center = idx * _segAngle + _segAngle / 2;
      const pointer = 3 * math.pi / 2;
      var target = pointer - center;
      target += 5 * 2 * math.pi;
      while (target <= _wheelAngle.value) {
        target += 2 * math.pi;
      }

      _spinStart = _wheelAngle.value;
      _spinTarget = target;
      setState(() {
        _spinning = true;
        _popping = false;
        _resultReward = null;
      });
      _wheelCtrl.reset();
      _wheelCtrl.forward();
    } catch (_) {}
  }

  Future<void> _claim() async {
    if (_resultReward == null || _claimed || !mounted) return;
    _claimed = true;
    try {
      final claim = await ref.read(wheelProvider.notifier).claimReward(_resultReward!);
      if (mounted) setState(() => _claimResult = claim);
    } catch (_) {
      // The button tries again.
      _claimed = false;
    }
  }

  Future<void> _finishPrize() async {
    await _claim();
    if (mounted) _close();
  }

  void _close() {
    try {
      _pendingReward = null;
      _resultReward = null;
      _claimResult = null;
      _popping = false;
      _spinning = false;
      _wheelCtrl.stop();
      _popupCtrl.stop();
      ref.read(wheelProvider.notifier).clearReward();
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } catch (_) {}
  }

  Future<void> _buyWithTokens(int cost, int spins) async {
    if (_purchaseAnimCtrl.isAnimating) return;
    if (ref.read(walletProvider).tokens < cost) {
      _notEnoughTokens(cost);
      return;
    }
    final outcome = await ref.read(wheelProvider.notifier).buyWithTokens(cost, spins);
    if (!mounted) return;
    switch (outcome) {
      case SpinPurchaseOutcome.success:
        setState(() {
          _purchaseAmount = spins;
          _purchaseFeedback = '+$spins GIRO${spins > 1 ? 'S' : ''}';
        });
        _purchaseAnimCtrl.forward(from: 0);
      case SpinPurchaseOutcome.spinLimit:
        _flashLimit();
      case SpinPurchaseOutcome.insufficientTokens:
        _notEnoughTokens(cost);
    }
  }

  void _notEnoughTokens(int cost) =>
      showNotEnough(context,
          currency: CurrencyType.tokens, missing: cost - ref.read(walletProvider).tokens, fromWheel: true);

  void _flashLimit() {
    setState(() => _showingLimit = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showingLimit = false);
    });
  }

  void _onPurchaseAnimDone(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _purchaseAmount = 0;
        _purchaseFeedback = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return _buildSafe();
    } catch (_) {
      return const SizedBox.shrink();
    }
  }

  Widget _buildSafe() {
    final state = ref.watch(wheelProvider);
    final wallet = ref.watch(walletProvider);
    final p = ref.palette;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: WheelParticleLayer(particles: _particles, clock: _particleCtrl),
          ),
          SafeArea(
            child: Center(
              child: LayoutBuilder(
                builder: (context, screen) {
                  final wide = screen.maxWidth >= 700 && screen.maxWidth > screen.maxHeight;
                  return ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 940 : 520),
                    child: CandySheet(
                      child: Stack(
                        children: [
                          wide
                              ? _wideContent(state, wallet, p, screen)
                              : _tallContent(state, wallet, p, screen),
                          Positioned(top: 6, right: 6, child: WheelCloseButton(onTap: _close)),
                          if (_resultReward != null && _popping)
                            Positioned.fill(
                              child: ResultOverlay(
                                reward: _resultReward!,
                                multiplier: _resultMultiplier,
                                claim: _claimResult,
                                popupCtrl: _popupCtrl,
                                onDone: _finishPrize,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tallContent(WheelState state, Wallet wallet, AppPalette p, BoxConstraints screen) {
    final size = math.min(screen.maxWidth - 60, screen.maxHeight * 0.5).clamp(220.0, 440.0);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._header(state),
          const SizedBox(height: 10),
          Center(child: _wheel(state, size)),
          const SizedBox(height: 18),
          ..._actions(state, wallet, p),
        ],
      ),
    );
  }

  Widget _wideContent(WheelState state, Wallet wallet, AppPalette p, BoxConstraints screen) {
    final size = (screen.maxHeight - 70).clamp(220.0, 520.0);
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: _wheel(state, size)))),
          const SizedBox(width: 14),
          SizedBox(
            width: 340,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 40, bottom: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ..._header(state),
                    const SizedBox(height: 16),
                    ..._actions(state, wallet, p),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _header(WheelState state) => [
        CandyBanner(context.l10n.wheelRuleta, color: CandyColors.pink, fontSize: 24),
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: _purchaseAnimCtrl,
          builder: (context, child) => Transform.scale(
            scale: _purchaseAmount > 0 ? 1.0 + _pulseCtrl.value * 0.12 : 1.0,
            child: child,
          ),
          child: HeaderText(
            state: state,
            ready: state.status == WheelStatus.ready,
            offline: state.status == WheelStatus.offline,
            cooldown: state.status == WheelStatus.cooldown,
          ),
        ),
        if (state.doubleNext) const DoubleBadge(),
      ];

  Widget _wheel(WheelState state, double size) => WheelSection(
        angle: _wheelAngle,
        pulse: _pulseCtrl,
        wheelSize: size,
        ready: state.status == WheelStatus.ready,
        canSpin: state.canSpin,
        onSpin: _spin,
      );

  List<Widget> _actions(WheelState state, Wallet wallet, AppPalette p) => [
        if (state.status == WheelStatus.offline)
          StatusMessage(
            icon: Icons.wifi_off,
            message: context.l10n.wheelSinConexion,
            submessage:  context.l10n.wheelConectateParaSincronizarRecompensas,
            color: Colors.white,
          )
        else if (state.status == WheelStatus.ready)
          SpinButton(canSpin: state.canSpin, spinning: _spinning, onSpin: _spin),
        const SizedBox(height: 16),
        TokenShop(wallet: wallet, palette: p, onBuy: _buyWithTokens),
        const SizedBox(height: 6),
        PurchaseFeedback(
          controller: _purchaseAnimCtrl,
          amount: _purchaseAmount,
          text: _purchaseFeedback,
          palette: p,
        ),
        if (_showingLimit)
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(context.l10n.wheelLimiteGirosAlmacenadosUsa(EconomyConfig.wheelMaxStoredSpins),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: CandyColors.gold),
            ),
          ),
        const SizedBox(height: 8),
        FutureMonetization(palette: p),
      ];
}
