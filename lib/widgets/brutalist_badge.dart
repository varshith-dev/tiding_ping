import 'package:flutter/material.dart';
import '../theme/brutalist_theme.dart';

class BrutalistBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const BrutalistBadge({
    super.key,
    required this.text,
    this.backgroundColor = BrutalistColors.yellow,
    this.textColor = BrutalistColors.textBlack,
    this.borderColor = BrutalistColors.borderBlack,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: BrutalistColors.borderBlack,
            offset: Offset(2, 2),
            blurRadius: 0,
          )
        ],
      ),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}
