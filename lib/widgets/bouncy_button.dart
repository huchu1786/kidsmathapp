import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';

class BouncyButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final double width;
  final double height;
  final IconData? icon;
  final List<Color>? gradient;

  const BouncyButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.color = AppTheme.skyBlue,
    this.width = 200,
    this.height = 60,
    this.icon,
    this.gradient,
  }) : super(key: key);

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton> {
  bool _isPressed = false;

  Color _darken(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> grad = widget.gradient ??
        [widget.color, HSLColor.fromColor(widget.color).withHue(
          (HSLColor.fromColor(widget.color).hue + 25) % 360,
        ).withLightness((HSLColor.fromColor(widget.color).lightness + 0.05).clamp(0, 1)).toColor()];

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: grad,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border(
              bottom: BorderSide(
                color: _darken(grad.last),
                width: 5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: grad.first.withOpacity(0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.6),
                blurRadius: 6,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: Colors.white, size: 26),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.text,
                  style: AppTheme.buttonTextStyle.copyWith(
                    shadows: [
                      Shadow(color: Colors.black.withOpacity(0.2), offset: const Offset(0, 2), blurRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().shimmer(duration: 2.5.seconds, delay: 1.seconds, color: Colors.white.withOpacity(0.2));
  }
}
