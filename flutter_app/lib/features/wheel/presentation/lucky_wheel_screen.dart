import '../../../shared/widgets/candy.dart';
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
        centerTitle: true,
        title: FittedBox(fit: BoxFit.scaleDown, child: CandyBanner(context.l10n.wheelRuletaDeLaSuerte, color: CandyColors.pink, fontSize: 18)),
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
            CandyButton(
              label: _spinning ? context.l10n.wheelGirando : (state.canSpin ? context.l10n.wheelGirar : context.l10n.wheelListo),
              icon: Icons.casino,
              color: CandyColors.orange,
              height: 60,
              fontSize: 22,
              onPressed: state.canSpin && !_spinning ? _spin : null,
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
                width: size + 26, height: size + 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF9CCB), Color(0xFFE0368C), Color(0xFF8E1F66)],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [BoxShadow(color: Color(0x73190A38), blurRadius: 14, offset: Offset(0, 10))],
                ),
              ),
              CustomPaint(size: Size(size + 12, size + 12), painter: const _BulbsPainter()),
              CustomPaint(size: Size(size - 4, size - 4), painter: WheelPainter(angle: currentAngle)),
              IgnorePointer(
                child: Container(
                  width: size - 4, height: size - 4,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.35, -0.55),
                      radius: 0.9,
                      colors: [Color(0x59FFFFFF), Color(0x00FFFFFF), Color(0x40190A38)],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),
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

/// Show lights around the rim.
class _BulbsPainter extends CustomPainter {
  const _BulbsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    for (var i = 0; i < 20; i++) {
      final a = i * math.pi / 10;
      final at = centre + Offset(math.cos(a), math.sin(a)) * (size.width / 2);
      canvas.drawCircle(at, 4.5, Paint()..color = i.isEven ? const Color(0xFFFFF3B0) : Colors.white);
      canvas.drawCircle(at, 7, Paint()..color = const Color(0x40FFF3B0));
    }
  }

  @override
  bool shouldRepaint(_BulbsPainter old) => false;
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: CandyPanel(
                    accent: rc,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!reward.isEmpty)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CandyBanner(rewardTierLabel(reward.rarity), color: rc, fontSize: 18),
                          ),
                        const SizedBox(height: 18),
                        Container(
                          width: 104,
                          height: 104,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: CandyColors.gold, width: 5),
                          ),
                          child: Text(reward.icon, style: const TextStyle(fontSize: 52)),
                        ),
                        const SizedBox(height: 12),
                        if (amountText.isNotEmpty)
                          Text(
                            amountText,
                            style: const TextStyle(
                                fontFamily: CandyFonts.display,
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                color: CandyColors.gold,
                                shadows: candyTextShadow),
                          ),
                        Text(
                          reward.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontFamily: CandyFonts.display,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                        if (notice != null) ...[
                          const SizedBox(height: 14),
                          Text(notice,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13, height: 1.3, color: CandyColors.gold)),
                        ],
                        const SizedBox(height: 22),
                        CandyButton(
                          label: reward.isEmpty ? context.l10n.menuContinuar : context.l10n.wheelAceptar,
                          expand: true,
                          height: 58,
                          fontSize: 20,
                          onPressed: widget.onClaim,
                        ),
                      ],
                    ),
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
