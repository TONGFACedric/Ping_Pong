// lib/widgets/neon_button.dart
//
// A single reusable pill-shaped button used throughout the menu (game mode
// picker, difficulty picker, etc). Centralizing this here means every button
// in the app looks and behaves consistently, and the style only needs to be
// updated in one place.

import 'package:flutter/material.dart';
import 'package:ping_pong/theme/app_theme.dart';

class NeonButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onPressed;
  final Color activeColor;

  const NeonButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
    this.icon,
    this.activeColor = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    final Color background = isSelected ? activeColor : AppColors.surface;
    final Color foreground = isSelected ? AppColors.background : AppColors.text;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: isSelected
            ? AppColors.glow(activeColor)
            : [AppColors.innerShadow],
      ),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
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
