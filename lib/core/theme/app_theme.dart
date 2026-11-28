import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.magenta,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.magenta,
      onPrimary: AppColors.white,
      secondary: AppColors.lime,
      onSecondary: AppColors.ink,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      error: AppColors.error,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.magenta,
        selectionColor: Color(0x66FF2E93),
        selectionHandleColor: AppColors.magenta,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        actionTextColor: AppColors.lime,
        closeIconColor: AppColors.cream,
        contentTextStyle: TextStyle(
          color: AppColors.cream,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
