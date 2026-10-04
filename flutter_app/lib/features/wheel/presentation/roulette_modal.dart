import 'dart:math' as math;
import 'dart:ui' as ui;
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
import 'widgets/insufficient_tokens_dialog.dart';
import 'widgets/purchase_feedback.dart';
import 'widgets/result_overlay.dart';
import 'widgets/spin_button.dart';
import 'widgets/token_shop.dart';
import 'widgets/wheel_close_button.dart';
import 'widgets/wheel_particles.dart';
import 'widgets/wheel_section.dart';
import 'widgets/wheel_status_header.dart';

void showRouletteModal(BuildContext context) {
  try {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Ruleta',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (ctx, anim, _) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: _RouletteBody(),
      ),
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

  double _wheelAngle = 0;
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
    _particleCtrl.addListener(_tickParticles);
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
    _particleCtrl.removeListener(_tickParticles);
    _particleCtrl.dispose();
    _popupCtrl.dispose();
    _purchaseAnimCtrl.removeStatusListener(_onPurchaseAnimDone);
    _purchaseAnimCtrl.dispose();
    super.dispose();
  }

  void _onWheelTick() {
    if (!mounted) return;
    _wheelAngle = _spinStart + (_spinTarget - _spinStart) * Curves.easeOutCubic.transform(_wheelCtrl.value);
    setState(() {});
  }

  void _onWheelDone(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _pendingReward != null) {
      _spinning = false;
      _wheelAngle = _spinTarget;
      _popping = true;
      _popupCtrl.forward();
      // A pending x2 doubles this prize when it is claimed; show it already doubled.
      final doubled = ref.read(wheelProvider).doubleNext && _pendingReward!.canBeDoubled;
      setState(() {
        _resultMultiplier = doubled ? 2 : 1;
        _claimResult = null;
        _resultReward = _pendingReward;
      });
    }
  }

  void _tickParticles() {
    if (!mounted) return;
    for (final p in _particles) {
      p.x += p.vx;
      p.y += p.vy;
      p.vy += 0.02;
      p.life -= 0.005;
      if (p.life <= 0) p.reset();
    }
    setState(() {});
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
      while (target <= _wheelAngle) {
        target += 2 * math.pi;
      }

      _spinStart = _wheelAngle;
      _spinTarget = target;
      _spinning = true;
      _popping = false;
      _resultReward = null;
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
    } catch (_) {}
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
      showInsufficientTokensDialog(context, ref.palette);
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
        showInsufficientTokensDialog(context, ref.palette);
    }
  }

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
    final canAct = state.canSpin;
    final p = ref.palette;
    final mq = MediaQuery.of(context);
    final screen = mq.size;
    final wheelSize = (screen.width * 0.75).clamp(220.0, 380.0);

    final ready = state.status == WheelStatus.ready;
    final offline = state.status == WheelStatus.offline;
    final cooldown = state.status == WheelStatus.cooldown;

    final viewH = screen.height - mq.padding.top - mq.padding.bottom;
    final modalH = viewH * 0.85;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Particles (full screen)
          Positioned.fill(
            child: WheelParticleLayer(particles: _particles, ready: ready, screen: screen),
          ),

          // Centered modal content at 85% height
          SafeArea(
            child: Center(
              child: Container(
                height: modalH,
                constraints: const BoxConstraints(maxWidth: 500),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final estimatedContentH = wheelSize + 340;
                    final needsScroll = estimatedContentH > constraints.maxHeight;

                    final content = _buildContent(state, wallet, canAct, p, wheelSize, ready, offline, cooldown, _pulseCtrl.value);
                    return Stack(
                      children: [
                        // Main content (scrollable only if needed)
                        if (needsScroll)
                          SingleChildScrollView(physics: const BouncingScrollPhysics(), child: content)
                        else
                          Center(child: content),

                        // Close button — on TOP of main content
                        Positioned(top: 0, right: 0, child: WheelCloseButton(onTap: _close)),

                        // Result overlay — on TOP of everything
                        if (_resultReward != null && _popping)
                          Positioned.fill(
                            child: ResultOverlay(
                              reward: _resultReward!,
                              multiplier: _resultMultiplier,
                              claim: _claimResult,
                              claimed: _claimed,
                              popupCtrl: _popupCtrl,
                              onClaim: _claim,
                              onContinue: _close,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(WheelState state, Wallet wallet, bool canAct, AppPalette p,
      double wheelSize, bool ready, bool offline, bool cooldown, double pulseValue) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),

        // Header
        AnimatedBuilder(
          animation: _purchaseAnimCtrl,
          builder: (context, _) {
            return Transform.scale(
              scale: _purchaseAmount > 0 ? 1.0 + _pulseCtrl.value * 0.12 : 1.0,
              child: HeaderText(state: state, ready: ready, offline: offline, cooldown: cooldown, pulseValue: pulseValue),
            );
          },
        ),
        if (state.doubleNext) const DoubleBadge(),
        const SizedBox(height: 8),

        // Wheel
        WheelSection(
          wheelAngle: _wheelAngle,
          wheelSize: wheelSize,
          pulse: _pulseCtrl,
          ready: ready,
          canSpin: canAct,
          palette: p,
          onSpin: _spin,
        ),

        const SizedBox(height: 12),

        // Status / buttons — cooldown info is in the header now
        if (offline)
          StatusMessage(
            icon: Icons.wifi_off,
            message: 'Sin conexión',
            submessage: 'Conéctate para sincronizar recompensas',
            color: Colors.white54,
          )
        else if (ready)
          SpinButton(
            canSpin: canAct,
            spinning: _spinning,
            onSpin: _spin,
            palette: p,
          ),

        const SizedBox(height: 8),

        // Token shop
        TokenShop(
          wallet: wallet,
          palette: p,
          onBuy: _buyWithTokens,
        ),

        const SizedBox(height: 6),

        // Purchase feedback
        PurchaseFeedback(
          controller: _purchaseAnimCtrl,
          amount: _purchaseAmount,
          text: _purchaseFeedback,
          palette: p,
        ),

        if (_showingLimit)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Límite: ${EconomyConfig.wheelMaxStoredSpins} giros almacenados. Usa algunos antes de comprar más.',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: p.warning.withValues(alpha: 0.7))),
          ),

        // Future monetization
        FutureMonetization(palette: p),

        const SizedBox(height: 12),
      ],
    );
  }
}
