import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../domain/trophy_collection.dart';
import '../data/daily_challenge_service.dart';
import '../data/daily_recovery_storage.dart';
import '../../economy/application/wallet_provider.dart';
import '../../onboarding/domain/onboarding_progress.dart';
import '../../../shared/widgets/game_modal_card.dart';

Future<void> showTrophyModal(BuildContext context) async {
  final collection = await TrophyCollection.load();
  final onboarding = await OnboardingProgress.load();
  if (!context.mounted) return;

  showDialog(
    context: context,
    builder: (ctx) => GameModalCard(
      onClose: () => Navigator.pop(ctx),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: _TrophyContent(
        year: DateTime.now().year,
        month: DateTime.now().month,
        collection: collection,
        installDate: onboarding.installDate,
      ),
    ),
  );
}

enum _DayState { completed, today, recoverable, future, unavailable }

class _TrophyContent extends ConsumerStatefulWidget {
  final int year;
  final int month;
  final TrophyCollection collection;
  final String? installDate;

  const _TrophyContent({
    required this.year,
    required this.month,
    required this.collection,
    this.installDate,
  });

  @override
  ConsumerState<_TrophyContent> createState() => _TrophyContentState();
}

class _TrophyContentState extends ConsumerState<_TrophyContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  late int _currentYear;
  late int _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentYear = widget.year;
    _currentMonth = widget.month;
    _pulseController = AnimationController(
      vsync: this,
      duration: 2000.ms,
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  bool _canGoPrev() {
    if (widget.installDate == null) return true;
    final parts = widget.installDate!.split('-');
    final installYear = int.parse(parts[0]);
    final installMonth = int.parse(parts[1]);
    int py = _currentYear, pm = _currentMonth - 1;
    if (pm == 0) { py--; pm = 12; }
    if (py < installYear) return false;
    if (py == installYear && pm < installMonth) return false;
    return true;
  }

  bool _canGoNext() => true;

  void _goPrev() {
    if (!_canGoPrev()) return;
    setState(() {
      _currentMonth--;
      if (_currentMonth == 0) { _currentMonth = 12; _currentYear--; }
    });
  }

  void _goNext() {
    setState(() {
      _currentMonth++;
      if (_currentMonth == 13) { _currentMonth = 1; _currentYear++; }
    });
  }

  static const _monthNames = [
    'ENERO', 'FEBRERO', 'MARZO', 'ABRIL', 'MAYO', 'JUNIO',
    'JULIO', 'AGOSTO', 'SEPTIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE',
  ];

  static const _dayNames = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  _DayState _stateForDay(DateTime date) {
    final now = DateTime.now();
    final key = TrophyCollection.dateKey(date);

    if (widget.collection.completedDates.contains(key)) {
      return _DayState.completed;
    }

    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return _DayState.today;
    }

    // Future dates
    if (date.year > now.year || (date.year == now.year && date.month > now.month) ||
        (date.year == now.year && date.month == now.month && date.day > now.day)) {
      return _DayState.future;
    }

    // Past — check if after install date
    if (widget.installDate != null) {
      final installParts = widget.installDate!.split('-');
      final installDate = DateTime(
        int.parse(installParts[0]),
        int.parse(installParts[1]),
        int.parse(installParts[2]),
      );
      if (date.isBefore(installDate)) {
        return _DayState.unavailable;
      }
    }

    return _DayState.recoverable;
  }

  /// Returns the oldest recoverable date in the current month that hasn't been completed yet.
  DateTime? _oldestRecoverableDate() {
    final now = DateTime.now();
    DateTime? oldest;
    final totalDays = widget.collection.daysInMonth(_currentYear, _currentMonth);

    for (int day = 1; day <= totalDays; day++) {
      final date = DateTime(_currentYear, _currentMonth, day);
      if (date.isAfter(now)) break;
      final key = TrophyCollection.dateKey(date);
      if (widget.collection.completedDates.contains(key)) continue;
      if (widget.installDate != null) {
        final installParts = widget.installDate!.split('-');
        final installDate = DateTime(
          int.parse(installParts[0]),
          int.parse(installParts[1]),
          int.parse(installParts[2]),
        );
        if (date.isBefore(installDate)) continue;
      }
      oldest = date;
      break;
    }
    return oldest;
  }

  void _onDayTap(DateTime date, _DayState state) async {
    if (state == _DayState.today) {
      Navigator.pop(context);
      if (!mounted) return;
      context.push('/daily');
    } else if (state == _DayState.recoverable) {
      await _handleRecovery(date);
    }
  }

  Future<void> _handleRecovery(DateTime date) async {
    final now = DateTime.now();

    // Rule 3: Today's daily must be completed first
    final todayKey = TrophyCollection.dateKey(now);
    if (!widget.collection.completedDates.contains(todayKey)) {
      if (!mounted) return;
      _showSnackBar('Completa primero el desafío de hoy para desbloquear desafíos atrasados.');
      return;
    }

    // Rule 4: Must recover in order — check if this is the oldest pending
    final oldest = _oldestRecoverableDate();
    if (oldest == null || date != oldest) {
      if (!mounted) return;
      final oldestStr = '${oldest!.day} de ${_monthNames[oldest.month - 1]}';
      _showSnackBar('Debes recuperar primero el desafío del $oldestStr.');
      return;
    }

    // Determine cost
    final freeUsed = await DailyRecoveryStorage.isFreeRecoveryUsedToday();
    final isFirstPending = (oldest == date);
    final isFreeAvailable = isFirstPending && !freeUsed;

    // Show eligibility modal
    if (!mounted) return;
    final confirmed = await _showRecoveryModal(date, isFreeAvailable);
    if (confirmed != true || !mounted) return;

    // Consume cost
    if (!isFreeAvailable) {
      final wallet = ref.read(walletProvider.notifier);
      final ok = await wallet.spendTokens(DailyRecoveryStorage.recoveryTokenCost);
      if (!ok) {
        if (!mounted) return;
        _showSnackBar('No tienes suficientes Tokens.');
        return;
      }
    } else {
      await DailyRecoveryStorage.markFreeRecoveryUsedToday();
    }

    await DailyRecoveryStorage.markRecovered(TrophyCollection.dateKey(date));

    // Mark as recovered in trophy collection so the visual updates immediately
    setState(() {});

    if (!mounted) return;

    // Navigate to daily challenge with recovery date
    context.push('/daily', extra: TrophyCollection.dateKey(date));
  }

  Future<bool?> _showRecoveryModal(DateTime date, bool isFree) async {
    final diff = DailyChallengeService.difficultyForDate(date);
    if (!mounted) return null;
    final reward = DailyChallengeService.rewardForDifficulty(diff ?? 'easy');
    final dateStr = '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
    final diffLabel = (diff ?? 'easy').toUpperCase();

    return showDialog<bool>(
      context: context,
      builder: (ctx) => GameModalCard(
        onClose: () => Navigator.pop(ctx, false),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.amber.withValues(alpha: 0.15),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.restore_page, size: 28, color: Colors.amber),
              ).animate().scale(begin: const Offset(0, 0), duration: 400.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 16),
              const Text('RECUPERAR DESAFÍO',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 8),
              Text('Puedes volver a jugar este desafío diario perdido.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6))),
              const SizedBox(height: 20),
              _RecoveryInfoRow(Icons.calendar_today, dateStr),
              const SizedBox(height: 8),
              _RecoveryInfoRow(Icons.speed, 'Dificultad: $diffLabel'),
              const SizedBox(height: 8),
              _RecoveryInfoRow(Icons.star, 'Recompensa: hasta $reward 💎'),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx, true),
                  icon: Icon(isFree ? Icons.play_circle : Icons.token, size: 18),
                  label: Text(
                    isFree ? '  VER ANUNCIO' : '  ${DailyRecoveryStorage.recoveryTokenCost} TOKENS',
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFree ? Colors.amber : Colors.amber.shade700,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: const Text('CANCELAR',
                      style: TextStyle(fontSize: 12, color: Colors.white54, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
        duration: 3.seconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthName = _monthNames[_currentMonth - 1];
    final firstWeekday = DateTime(_currentYear, _currentMonth, 1).weekday;
    final totalDays = widget.collection.daysInMonth(_currentYear, _currentMonth);
    final completed = widget.collection.countForMonth(_currentYear, _currentMonth);
    final ratio = totalDays > 0 ? completed / totalDays : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.emoji_events, size: 36, color: Colors.amber)
            .animate().fade(duration: 400.ms).scale(begin: const Offset(0.5, 0.5), curve: Curves.easeOutBack),
        const SizedBox(height: 8),
        Text('TROFEOS',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 3, color: Colors.amber))
            .animate().fade(delay: 100.ms, duration: 400.ms),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, size: 22),
              color: _canGoPrev() ? Colors.white54 : Colors.white10,
              onPressed: _canGoPrev() ? _goPrev : null,
              visualDensity: VisualDensity.compact,
              tooltip: 'Mes anterior',
            ),
            Text('$monthName $_currentYear',
                style: const TextStyle(fontSize: 13, color: Colors.white54)),
            IconButton(
              icon: const Icon(Icons.chevron_right, size: 22),
              color: _canGoNext() ? Colors.white54 : Colors.white10,
              onPressed: _canGoNext() ? _goNext : null,
              visualDensity: VisualDensity.compact,
              tooltip: 'Mes siguiente',
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: ratio),
            duration: 600.ms,
            curve: Curves.easeOutCubic,
            builder: (ctx, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          ),
        ).animate().fade(delay: 200.ms, duration: 400.ms),
        const SizedBox(height: 4),
        Text('$completed / $totalDays',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white54))
            .animate().fade(delay: 250.ms, duration: 400.ms),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _dayNames.map((d) => SizedBox(
            width: 32,
            child: Text(d, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: 0.3))),
          )).toList(),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260),
          child: GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            childAspectRatio: 1,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(42, (i) {
              final day = i - firstWeekday + 2;
              if (day < 1 || day > totalDays) return const SizedBox.shrink();
              final date = DateTime(_currentYear, _currentMonth, day);
              final state = _stateForDay(date);
              return _DayCell(
                day: day,
                state: state,
                pulseAnim: state == _DayState.today ? _pulseAnim : null,
                onTap: () => _onDayTap(date, state),
              );
            }),
          ),
        ).animate().fade(delay: 300.ms, duration: 400.ms),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(Colors.greenAccent, 'Completado'),
              const SizedBox(width: 12),
              _LegendDot(Colors.amber, 'Hoy'),
              const SizedBox(width: 12),
              _LegendDot(Colors.orange, 'Recuperable'),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecoveryInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RecoveryInfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: Colors.white54),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 13, color: Colors.white70)),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot(this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
        )),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.4))),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final _DayState state;
  final Animation<double>? pulseAnim;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.state,
    this.pulseAnim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool interactive = state == _DayState.today || state == _DayState.recoverable;

    Widget cell = Container(
      decoration: _buildDecoration(),
      child: Center(child: _buildContent()),
    );

    if (pulseAnim != null) {
      cell = AnimatedBuilder(
        animation: pulseAnim!,
        builder: (context, child) => Transform.scale(
          scale: 0.9 + (pulseAnim!.value * 0.1),
          child: child,
        ),
        child: cell,
      );
    }

    if (interactive) {
      cell = GestureDetector(onTap: onTap, child: cell);
    }

    return cell;
  }

  BoxDecoration _buildDecoration() {
    switch (state) {
      case _DayState.completed:
        return BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.green.withValues(alpha: 0.12),
          border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.15), blurRadius: 6),
          ],
        );
      case _DayState.today:
        return BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.amber.withValues(alpha: 0.1),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.amber.withValues(alpha: 0.2), blurRadius: 8),
          ],
        );
      case _DayState.recoverable:
        return BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.orange.withValues(alpha: 0.08),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.5), width: 1.2),
        );
      case _DayState.future:
        return const BoxDecoration(shape: BoxShape.circle);
      case _DayState.unavailable:
        return const BoxDecoration(shape: BoxShape.circle);
    }
  }

  Widget _buildContent() {
    switch (state) {
      case _DayState.completed:
        return const Icon(Icons.check, size: 16, color: Colors.greenAccent)
            .animate().scale(begin: const Offset(0.5, 0.5), duration: 300.ms, curve: Curves.easeOutBack);
      case _DayState.today:
        return Text('$day',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade200));
      case _DayState.recoverable:
        return Stack(
          alignment: Alignment.center,
          children: [
            Text('$day', style: TextStyle(fontSize: 10, color: Colors.orange.shade200)),
            Positioned(
              bottom: -2, right: -2,
              child: Icon(Icons.restore_page, size: 10, color: Colors.orange.shade300),
            ),
          ],
        );
      case _DayState.future:
        return Opacity(
          opacity: 0.3,
          child: Icon(Icons.lock, size: 12, color: Colors.white54),
        );
      case _DayState.unavailable:
        return Opacity(
          opacity: 0.4,
          child: Text('$day', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.3))),
        );
    }
  }
}
