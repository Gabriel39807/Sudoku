import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/wheel_claim.dart';
import '../domain/wheel_reward.dart';
import '../application/wheel_provider.dart';
import 'widgets/result_overlay.dart';
import 'widgets/wheel_painter.dart';
import '../../../l10n/l10n.dart';

class LuckyWheelScreen extends ConsumerStatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  ConsumerState<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends ConsumerState<LuckyWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  double _startAngle = 0;
  double _targetAngle = 0;
  double _currentAngle = 0;
  bool _spinning = false;
  WheelReward? _pendingReward;
  final _segAngle = 2 * math.pi / wheelSegments.length;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _spinController.addListener(_onSpinTick);
    _spinController.addStatusListener(_onSpinDone);
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _onSpinTick() {
    final t = Curves.easeOutCubic.transform(_spinController.value);
    setState(() => _currentAngle = _startAngle + (_targetAngle - _startAngle) * t);
  }

  Future<void> _onSpinDone(AnimationStatus status) async {
    final reward = _pendingReward;
    if (status != AnimationStatus.completed || reward == null) return;
    _pendingReward = null; // claim exactly once per spin
    _spinning = false;
    final claim = await ref.read(wheelProvider.notifier).claimReward(reward);
    if (!mounted) return;
    _showResult(claim);
  }

  Future<void> _spin() async {
    if (_spinning) return;
    final notifier = ref.read(wheelProvider.notifier);
    try {
      final reward = await notifier.spin();
      final targetIdx = wheelSegments.indexWhere((s) => s.reward.id == reward.id);
      if (targetIdx < 0) return;

      final center = targetIdx * _segAngle + _segAngle / 2;
      const pointer = 3 * math.pi / 2;
      var target = pointer - center + 5 * 2 * math.pi;
      while (target <= _currentAngle) {
        target += 2 * math.pi;
      }

      _pendingReward = reward;
      _spinning = true;
      _startAngle = _currentAngle;
      _targetAngle = target;
      _spinController.forward(from: 0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.wheelNoTienesGirosDisponibles)),
        );
      }
    }
  }

  void _showResult(WheelClaim claim) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _WheelResultDialog(claim: claim, onClaim: () {
        Navigator.of(ctx).pop();
        ref.read(wheelProvider.notifier).clearReward();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(wheelProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: Text(context.l10n.wheelRuletaDeLaSuerte, style: TextStyle(fontFamily: 'Baloo2', fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 3)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              state.canSpin ? context.l10n.wheelGiraParaGanar : context.l10n.wheelYaGirasteHoy,
              style: TextStyle(fontFamily: 'Baloo2', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white70, letterSpacing: 1),
            ).animate().fade().slideY(begin: -0.3),
            if (state.doubleNext)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(context.l10n.wheelX2ActivoTuProximo,
                    style: TextStyle(fontFamily: 'Baloo2', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
              ),
            const SizedBox(height: 16),
            // The wheel takes what is left, so the button never leaves the screen.
            Flexible(child: _WheelWidget(currentAngle: _currentAngle, spinning: _spinning)),
            const SizedBox(height: 20),
            SizedBox(
              width: 200, height: 56,
              child: ElevatedButton(
                onPressed: state.canSpin && !_spinning ? _spin : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.grey.shade800,
                  disabledForegroundColor: Colors.white38,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  shadowColor: Colors.amber.withValues(alpha: 0.4),
                ),
                child: Text(
                  _spinning ? context.l10n.wheelGirando : (state.canSpin ? context.l10n.wheelGirar : context.l10n.wheelListo),
                  style: TextStyle(fontFamily: 'Baloo2', fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Wheel Widget ────────────────────────────────────────────────────────────

class _WheelWidget extends StatelessWidget {
  final double currentAngle;
  final bool spinning;
  const _WheelWidget({required this.currentAngle, required this.spinning});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(math.min(constraints.maxWidth, constraints.maxHeight), 360.0);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size + 20, height: size + 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: spinning ? 0.25 : 0.12), blurRadius: 40, spreadRadius: 5)],
                ),
              ),
              Container(
                width: size + 8, height: size + 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [Color(0xFF8B7355), Color(0xFFD4AF37), Color(0xFF8B7355), Color(0xFFD4AF37), Color(0xFF8B7355)],
                  ),
                ),
              ),
              CustomPaint(size: Size(size - 4, size - 4), painter: WheelPainter(angle: currentAngle)),
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2E2463)),
                child: Center(
                  child: Container(
                    width: 14, height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.amber,
                      boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.5), blurRadius: 8)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -8, left: 0, right: 0,
                child: IgnorePointer(
                  child: Center(child: CustomPaint(size: const Size(40, 24), painter: PointerPainter())),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Result Dialog ───────────────────────────────────────────────────────────

class _WheelResultDialog extends StatefulWidget {
  final WheelClaim claim;
  final VoidCallback onClaim;
  const _WheelResultDialog({required this.claim, required this.onClaim});

  @override
  State<_WheelResultDialog> createState() => _WheelResultDialogState();
}

class _WheelResultDialogState extends State<_WheelResultDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: 500.ms);
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final claim = widget.claim;
    final reward = claim.reward;
    final rc = rewardTierColor(reward.rarity);
    final amountText = rewardAmountText(reward, claim.multiplier);
    final notice = claim.notice;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black87,
        body: Center(
          child: FadeTransition(
            opacity: _ctrl,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 360),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2E2463), Color(0xFF342A6E)],
                    ),
                    border: Border.all(color: rc.withValues(alpha: 0.4), width: 1.5),
                    boxShadow: [BoxShadow(color: rc.withValues(alpha: 0.2), blurRadius: 30, spreadRadius: 2)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!reward.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: rc.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: rc.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            rewardTierLabel(reward.rarity),
                            style: TextStyle(fontFamily: 'Baloo2', fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: rc),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text(reward.icon, style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 12),
                      if (amountText.isNotEmpty)
                        Text(
                          amountText,
                          style: TextStyle(fontFamily: 'Baloo2', fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        reward.label,
                        style: TextStyle(fontFamily: 'Baloo2', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white54),
                      ),
                      if (notice != null) ...[
                        const SizedBox(height: 14),
                        Text(notice,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, height: 1.3, color: Colors.amberAccent)),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onClaim,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: rc,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 8,
                            shadowColor: rc.withValues(alpha: 0.5),
                          ),
                          child: Text(reward.isEmpty ? context.l10n.menuContinuar : context.l10n.wheelAceptar,
                              style: TextStyle(fontFamily: 'Baloo2', fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 3)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
