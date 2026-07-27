import 'package:flutter/material.dart';
import '../theme/brutalist_theme.dart';

class BrutalistInput extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? label;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  const BrutalistInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.label,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: BrutalistColors.borderBlack,
              border: Border.all(color: BrutalistColors.borderBlack, width: 2),
            ),
            child: Text(
              label!.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: BrutalistColors.textWhite,
                    fontSize: 11,
                  ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: BrutalistColors.surfaceLight,
            border: Border.all(color: BrutalistColors.borderBlack, width: 3.0),
            boxShadow: const [
              BoxShadow(
                color: BrutalistColors.borderBlack,
                offset: Offset(3, 3),
                blurRadius: 0,
              )
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted?.call(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: BrutalistColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
