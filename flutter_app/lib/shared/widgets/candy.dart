import '../../core/audio/audio_events.dart';
import '../../core/audio/sfx.dart';
import 'package:flutter/material.dart';

/// Shared "candy" look: vivid bevelled panels, glossy 3D buttons and ribbons.
/// Rewards, victory and shop are built from these so they read as one game.
abstract final class CandyColors {
  static const pink = Color(0xFFFF4FA3);
  static const orange = Color(0xFFFF9F1C);
  static const green = Color(0xFF3DCB4F);
  static const blue = Color(0xFF2EA8FF);
  static const purple = Color(0xFF8E5BFF);
  static const red = Color(0xFFFF5964);
  static const gold = Color(0xFFFFD23F);
  static const disabled = Color(0xFF9A93B8);

  /// Inside of a panel: saturated enough to never read as black.
  static const wellTop = Color(0xFF5A3FC4);
  static const wellBottom = Color(0xFF3B2792);

  static Color lighten(Color c, [double t = 0.35]) => Color.lerp(c, Colors.white, t)!;
  static Color darken(Color c, [double t = 0.35]) =>
      Color.lerp(c, const Color(0xFF1B0B4B), t)!;
}

/// The two typefaces of the game, bundled in assets/fonts (SIL OFL).
abstract final class CandyFonts {
  /// Rounded and easy to read: everything by default.
  static const body = 'Fredoka';

  /// Chunky: titles, buttons and big numbers.
  static const display = 'Baloo2';
}

/// Soft drop shadow that keeps white text readable over bright colors.
// No blur: blurred glyph shadows left dark stray digits on a real tablet.
const candyTextShadow = [
  Shadow(color: Color(0x99200A52), offset: Offset(0, 2)),
];

class CandyPanel extends StatelessWidget {
  final Widget child;
  final Color accent;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Tints the inside with the accent instead of the default purple.
  final bool tinted;

  const CandyPanel({
    super.key,
    required this.child,
    this.accent = CandyColors.purple,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
    this.tinted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CandyColors.lighten(accent, 0.5), accent, CandyColors.darken(accent)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x66200A52), offset: Offset(0, 5), blurRadius: 10),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 4),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: tinted
                ? [CandyColors.darken(accent, 0.15), CandyColors.darken(accent, 0.55)]
                : const [CandyColors.wellTop, CandyColors.wellBottom],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        // Material so ink effects and default text styles work inside.
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}

class CandyButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  final double height;
  final double fontSize;

  /// Takes the whole width of its parent instead of hugging the label.
  final bool expand;

  const CandyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = CandyColors.green,
    this.icon,
    this.height = 52,
    this.fontSize = 18,
    this.expand = false,
  });

  Color get effectiveColor => onPressed == null ? CandyColors.disabled : color;

  @override
  State<CandyButton> createState() => _CandyButtonState();
}

class _CandyButtonState extends State<CandyButton> {
  static const _lip = 5.0;
  bool _down = false;

  void _press(bool value) {
    if (widget.onPressed != null && mounted) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.effectiveColor;
    final radius = BorderRadius.circular(widget.height * 0.34);

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed == null
            ? null
            : () {
                Sfx.play(AudioEvent.uiClick);
                widget.onPressed?.call();
              },
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        child: SizedBox(
          height: widget.height,
          width: widget.expand ? double.infinity : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            margin: EdgeInsets.only(top: _down ? _lip - 1 : 0, bottom: _down ? 1 : _lip),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [CandyColors.lighten(color), color],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: CandyColors.darken(color),
                  offset: Offset(0, _down ? 1 : _lip),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: widget.fontSize + 2, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontFamily: CandyFonts.display,
                        fontSize: widget.fontSize,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: candyTextShadow,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Title ribbon of a screen or section.
class CandyBanner extends StatelessWidget {
  final String text;
  final Color color;
  final double fontSize;

  const CandyBanner(this.text, {super.key, this.color = CandyColors.pink, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 1.2, vertical: fontSize * 0.4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CandyColors.lighten(color), color, CandyColors.darken(color, 0.15)],
        ),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: CandyColors.darken(color), offset: const Offset(0, 4)),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: CandyFonts.display,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: candyTextShadow,
        ),
      ),
    );
  }
}

/// Full-screen sunburst behind celebrations and overlays.
class CandyBackdrop extends StatelessWidget {
  final Widget child;
  final Color color;

  const CandyBackdrop({super.key, required this.child, this.color = CandyColors.purple});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SunburstPainter(color), child: child);
  }
}

class _SunburstPainter extends CustomPainter {
  final Color color;
  const _SunburstPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 1.1,
          colors: [
            CandyColors.lighten(color, 0.3),
            color,
            Color.lerp(color, CandyColors.wellBottom, 0.8)!,
          ],
        ).createShader(rect),
    );

    final center = Offset(size.width / 2, size.height * 0.32);
    final reach = size.longestSide * 1.5;
    const rays = 14;
    const sweep = 3.14159265 * 2 / rays;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.09);
    for (var i = 0; i < rays; i++) {
      final ray = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(Rect.fromCircle(center: center, radius: reach), i * sweep, sweep / 2, false)
        ..close();
      canvas.drawPath(ray, paint);
    }
  }

  @override
  bool shouldRepaint(_SunburstPainter old) => old.color != color;
}

/// Solid surface for text-heavy screens: the landscape stays around it, never
/// behind the words.
class CandySheet extends StatelessWidget {
  final Widget child;

  /// Top to bottom; several hues so a screen is never one flat color.
  final List<Color> colors;

  const CandySheet({
    super.key,
    required this.child,
    this.colors = const [Color(0xFF7A3FD1), Color(0xFF3F4BC0), Color(0xFF12738F)],
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x66200A52), offset: Offset(0, 5), blurRadius: 12),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// One figure with its own color and icon.
class CandyStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const CandyStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [color, CandyColors.darken(color, 0.3)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.5),
        boxShadow: [BoxShadow(color: CandyColors.darken(color, 0.55), offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
            child: Icon(icon, size: 20, color: CandyColors.darken(color, 0.15)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                shadows: candyTextShadow,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: CandyFonts.display,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: candyTextShadow,
            ),
          ),
        ],
      ),
    );
  }
}
