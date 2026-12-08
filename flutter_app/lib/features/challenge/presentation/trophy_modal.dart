import '../../../ui/currency/currency_type.dart';
import '../../economy/presentation/not_enough_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../domain/trophy_collection.dart';
import '../data/daily_challenge_service.dart';
import '../data/daily_recovery_storage.dart';
import '../../economy/application/wallet_provider.dart';
import '../../onboarding/domain/onboarding_progress.dart';
import '../../../shared/widgets/candy.dart';
import '../../../shared/widgets/game_modal_card.dart';
import '../../../l10n/l10n.dart';

Future<void> showTrophyModal(BuildContext context) async {
  final collection = await TrophyCollection.load();
  final onboarding = await OnboardingProgress.load();
  if (!context.mounted) return;

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(),
      insetPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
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

  _TrophyContent({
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
    _pulseAnim = Tween(begin: 0.9, end: 1.05).animate(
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

  static List<String> get _monthNames => [
     currentL10n.challengeEnero,  currentL10n.challengeFebrero,  currentL10n.challengeMarzo,  currentL10n.challengeAbril,  currentL10n.challengeMayo,  currentL10n.challengeJunio,
     currentL10n.challengeJulio,  currentL10n.challengeAgosto,  currentL10n.challengeSeptiembre,  currentL10n.challengeOctubre,  currentL10n.challengeNoviembre,  currentL10n.challengeDiciembre,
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
      _showSnackBar( context.l10n.challengeCompletaPrimeroElDesafio);
      return;
    }

    // Rule 4: Must recover in order — check if this is the oldest pending
    final oldest = _oldestRecoverableDate();
    if (oldest == null || date != oldest) {
      if (!mounted) return;
      final oldestStr = context.l10n.challengeDiaDeMes(oldest!.day, _monthNames[oldest.month - 1]);
      _showSnackBar( context.l10n.challengeDebesRecuperarPrimeroEl(oldestStr));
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
        showNotEnough(context,
            currency: CurrencyType.tokens,
            missing: DailyRecoveryStorage.recoveryTokenCost - ref.read(walletProvider).tokens);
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
              CandyBanner(context.l10n.challengeRecuperarDesafio, color: CandyColors.orange, fontSize: 16),
              const SizedBox(height: 8),
              Text(context.l10n.challengePuedesVolverAJugar,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Colors.white)),
              const SizedBox(height: 20),
              _RecoveryInfoRow(Icons.calendar_today, dateStr),
              const SizedBox(height: 8),
              _RecoveryInfoRow(Icons.speed,  context.l10n.challengeDificultad(diffLabel)),
              const SizedBox(height: 8),
              _RecoveryInfoRow(Icons.star,  context.l10n.challengeRecompensaHasta(reward)),
              const SizedBox(height: 24),
              CandyButton(
                label: isFree ? context.l10n.challengeGratisHoy : context.l10n.challengeFichas(DailyRecoveryStorage.recoveryTokenCost),
                icon: isFree ? Icons.card_giftcard : Icons.token,
                color: CandyColors.green,
                expand: true,
                onPressed: () => Navigator.pop(ctx, true),
              ),
              const SizedBox(height: 10),
              CandyButton(
                label: context.l10n.challengeCancelar,
                color: CandyColors.purple,
                height: 44,
                fontSize: 15,
                expand: true,
                onPressed: () => Navigator.pop(ctx, false),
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
    final firstWeekday = DateTime(_currentYear, _currentMonth, 1).weekday;
    final totalDays = widget.collection.daysInMonth(_currentYear, _currentMonth);
    final completed = widget.collection.countForMonth(_currentYear, _currentMonth);

    return LayoutBuilder(
      builder: (context, screen) {
        final wide = screen.maxWidth >= 640 && screen.maxWidth > screen.maxHeight;
        final summary = _summary(completed, totalDays);
        final calendar = _calendar(firstWeekday, totalDays);

        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 820 : 500),
          child: CandySheet(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 4, child: summary),
                            const SizedBox(width: 16),
                            Expanded(flex: 5, child: calendar),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [summary, const SizedBox(height: 12), calendar],
                        ),
                ),
                // Side by side the calendar owns the right corner; stacked, the
                // ribbon leaves room above the calendar.
                Positioned(
                  top: 6,
                  left: wide ? 6 : null,
                  right: wide ? null : 6,
                  child: IconButton(
                    tooltip: context.l10n.challengeCerrar,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Ribbon, the cup of the month and how full it is.
  Widget _summary(int completed, int totalDays) {
    final ratio = totalDays > 0 ? completed / totalDays : 0.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CandyBanner(context.l10n.menuTrofeos, color: CandyColors.orange, fontSize: 22),
        const SizedBox(height: 12),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [Color(0xFFFFF3B0), CandyColors.gold, CandyColors.orange]),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [BoxShadow(color: Color(0x80200A52), offset: Offset(0, 6))],
          ),
          child: const Icon(Icons.emoji_events, size: 52, color: Colors.white),
        ).animate().scale(begin: const Offset(0.6, 0.6), duration: 400.ms, curve: Curves.easeOutBack),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _arrow(Icons.chevron_left,  context.l10n.challengeMesAnterior, _canGoPrev() ? _goPrev : null),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${_monthNames[_currentMonth - 1]} $_currentYear',
                  style: TextStyle(
                    fontFamily: CandyFonts.display,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: candyTextShadow,
                  ),
                ),
              ),
            ),
            _arrow(Icons.chevron_right,  context.l10n.challengeMesSiguiente, _canGoNext() ? _goNext : null),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: ratio),
            duration: 600.ms,
            curve: Curves.easeOutCubic,
            builder: (ctx, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 14,
              backgroundColor: const Color(0x80200A52),
              valueColor: const AlwaysStoppedAnimation<Color>(CandyColors.gold),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('$completed / $totalDays',
            style: TextStyle(
                fontFamily: CandyFonts.display,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(CandyColors.green,  context.l10n.challengeCompletado),
            _LegendDot(CandyColors.gold,  context.l10n.challengeHoy),
            _LegendDot(CandyColors.orange,  context.l10n.challengeRecuperable),
          ],
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback? onPressed) => IconButton.filled(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: CandyColors.pink,
          disabledBackgroundColor: CandyColors.disabled,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white70,
          side: const BorderSide(color: Colors.white, width: 2),
        ),
        icon: Icon(icon),
      );

  Widget _calendar(int firstWeekday, int totalDays) {
    Widget cell(int i) {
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
    }

    return Container(
      key: const ValueKey('trophy-calendar'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x80200A52),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white38, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final name in _dayNames)
                Expanded(
                  child: Text(name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w900, color: CandyColors.gold)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var week = 0; week < 6; week++)
            Row(
              children: [
                for (var weekday = 0; weekday < 7; weekday++)
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: cell(week * 7 + weekday),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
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
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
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
      child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: _buildContent())),
    );

    if (pulseAnim != null) {
      cell = RepaintBoundary(child: ScaleTransition(scale: pulseAnim!, child: cell));
    }

    if (interactive) {
      cell = GestureDetector(onTap: onTap, child: cell);
    }

    return cell;
  }

  BoxDecoration _buildDecoration() {
    final radius = BorderRadius.circular(12);
    BoxDecoration candy(Color color) => BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CandyColors.lighten(color), color],
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 3))],
        );

    return switch (state) {
      _DayState.completed => candy(CandyColors.green),
      _DayState.today => candy(CandyColors.gold),
      _DayState.recoverable => candy(CandyColors.orange),
      _DayState.future => BoxDecoration(borderRadius: radius, color: const Color(0x33FFFFFF)),
      _DayState.unavailable => BoxDecoration(borderRadius: radius, color: const Color(0x1AFFFFFF)),
    };
  }

  Widget _buildContent() {
    Text number(Color color) => Text('$day',
        style: TextStyle(
            fontFamily: CandyFonts.display,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color));

    return switch (state) {
      _DayState.completed => const Icon(Icons.star_rounded, size: 26, color: Colors.white),
      _DayState.today => number(const Color(0xFF6B2D00)),
      _DayState.recoverable => number(Colors.white),
      _DayState.future => const Icon(Icons.lock, size: 14, color: Colors.white54),
      _DayState.unavailable => number(Colors.white38),
    };
  }
}
