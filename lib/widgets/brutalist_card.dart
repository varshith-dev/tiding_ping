import 'package:flutter/material.dart';
import '../theme/brutalist_theme.dart';

class BrutalistCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final Offset shadowOffset;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? title;
  final Widget? headerTag;

  const BrutalistCard({
    super.key,
    required this.child,
    this.backgroundColor = BrutalistColors.surfaceLight,
    this.borderColor = BrutalistColors.borderBlack,
    this.borderWidth = 3.0,
    this.shadowOffset = const Offset(4, 4),
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.title,
    this.headerTag,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Container(
      padding: padding,
      decoration: BrutalistTheme.cardDecoration(
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        borderWidth: borderWidth,
        shadowOffset: shadowOffset,
      ),
      child: Column(
        crossAxisAlignment: CrossAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || headerTag != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!.toUpperCase(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                  ),
                if (headerTag != null) headerTag!,
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: BrutalistColors.borderBlack, thickness: 2.5, height: 1),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
