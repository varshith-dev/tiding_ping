import 'package:flutter/material.dart';
import '../theme/brutalist_theme.dart';

class BrutalistButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final double height;
  final bool fullWidth;

  const BrutalistButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor = BrutalistColors.yellow,
    this.textColor = BrutalistColors.textBlack,
    this.icon,
    this.height = 54.0,
    this.fullWidth = true,
  });

  @override
  State<BrutalistButton> createState() => _BrutalistButtonState();
}

class _BrutalistButtonState extends State<BrutalistButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double offset = _isPressed ? 0.0 : 4.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        height: widget.height,
        width: widget.fullWidth ? double.infinity : null,
        margin: EdgeInsets.only(
          top: _isPressed ? 4.0 : 0.0,
          left: _isPressed ? 4.0 : 0.0,
          right: _isPressed ? 0.0 : 4.0,
          bottom: _isPressed ? 0.0 : 4.0,
        ),
        decoration: BoxDecoration(
          color: widget.onPressed == null ? Colors.grey.shade400 : widget.backgroundColor,
          border: Border.all(color: BrutalistColors.borderBlack, width: 3.0),
          boxShadow: widget.onPressed != null && !_isPressed
              ? [
                  BoxShadow(
                    color: BrutalistColors.borderBlack,
                    offset: Offset(offset, offset),
                    blurRadius: 0,
                  )
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            main: MainAxisAlignment.center,
            crossAxisAlignment: CrossAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: widget.textColor, size: 20),
                const SizedBox(width: 10),
              ],
              Text(
                widget.text.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: widget.textColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
