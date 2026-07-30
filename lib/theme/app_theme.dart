// lib/theme/app_theme.dart
//
// Single source of truth for the app's look and feel: colors, text styles,
// spacing and shape constants, and the Flutter `ThemeData`.
//
// Every screen and widget should import this file instead of redefining its
// own colors, so changing the palette in one place restyles the whole app.

import 'package:flutter/material.dart';

/// "Digital Noir & Neon" color palette.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0D1117); // Main app background.
  static const Color surface = Color(0xFF18202A); // Cards, dialogs, panels.
  static const Color accent = Color(0xFF00A3A3); // Neutral accent (teal).
  static const Color player = Color(0xFFFF33CC); // Local player (magenta).
  static const Color opponent = Color(0xFFCCFF33); // Opponent / AI (lime).
  static const Color text = Color(0xFFE0E0E0); // Primary text.
  static const Color error = Color(0xFFE53935); // Errors / destructive actions.

  /// Soft shadow used to give panels and buttons a slightly "pressed in" look.
  static const BoxShadow innerShadow = BoxShadow(
    color: Color(0xFF080A0C),
    offset: Offset(2, 2),
    blurRadius: 4,
  );

  /// A glow shadow in [color], used to highlight active/selected elements.
  static List<BoxShadow> glow(Color color, {double strength = 0.5}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: strength),
        blurRadius: 10,
        spreadRadius: 1,
      ),
    ];
  }
}

/// Reusable text styles shared across screens.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle screenTitle = TextStyle(
    color: AppColors.player,
    fontSize: 38,
    fontWeight: FontWeight.w900,
    letterSpacing: 4.0,
  );

  static const TextStyle sectionLabel = TextStyle(
    color: AppColors.accent,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.5,
  );

  static const TextStyle body = TextStyle(color: AppColors.text, fontSize: 16);

  static const TextStyle hudScore = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.5,
  );

  static const TextStyle hudLabel = TextStyle(
    color: AppColors.text,
    fontSize: 12,
    letterSpacing: 1.0,
  );
}

/// Consistent spacing scale — use instead of magic numbers in `SizedBox`
/// and `EdgeInsets`.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 40;
}

/// Consistent corner-radius scale.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
}

/// Builds the app-wide [ThemeData].
ThemeData buildAppTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.accent,
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      titleTextStyle: const TextStyle(
        color: AppColors.player,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
      contentTextStyle: AppTextStyles.body,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accent),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        shadowColor: Colors.transparent,
        elevation: 0,
      ),
    ),
  );
}
