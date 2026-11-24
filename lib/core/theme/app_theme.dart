import 'package:flutter/material.dart';

class AppColors {
  // Основні кольори фону (світла тема)
  static const Color backgroundTop = Color(0xFFD6F2EE);
  static const Color backgroundBottom = Color(0xFFF3F8F6);
  static const Color cardBackground = Colors.white;
  static const Color cardBorder = Color(0xFFD5DEDB);

  // Акцентні кольори (Teal / Бірюзовий)
  static const Color primaryTeal = Color(0xFF00676C);
  static const Color primaryTealDark = Color(0xFF4FB3AF);
  static const Color lightTealBg = Color(0xFFD0EFEA);

  // Додаткові пастельні кольори (Зелений та Бежевий/Пісочний)
  static const Color lightGreenBg = Color(0xFFDCECD9);
  static const Color accentGreen = Color(0xFF436947);
  static const Color syncDotGreen = Color(0xFF557C55);

  static const Color lightAmberBg = Color(0xFFF5E6CA);
  static const Color accentAmber = Color(0xFF9E6B25);

  // Кольори тексту
  static const Color textPrimary = Color(0xFF1A2C2B);
  static const Color textSecondary = Color(0xFF6B7B7A);

  // Темні кольори (темна тема)
  static const Color backgroundTopDark = Color(0xFF0B2A2B);
  static const Color backgroundBottomDark = Color(0xFF0A1E1F);
  static const Color cardBackgroundDark = Color(0xFF142829);
  static const Color cardBorderDark = Color(0xFF2B4243);

  static const Color textPrimaryDark = Color(0xFFE8F4F2);
  static const Color textSecondaryDark = Color(0xFF9FB3B2);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.backgroundBottom,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.primaryTeal,
        surface: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.lightTealBg,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryTeal,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryTeal, size: 24);
          }
          return const IconThemeData(color: AppColors.textSecondary, size: 24);
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.backgroundBottomDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.primaryTeal,
        surface: AppColors.cardBackgroundDark,
        brightness: Brightness.dark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cardBackgroundDark,
        indicatorColor: AppColors.primaryTeal,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryTeal,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryDark,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryTeal, size: 24);
          }
          return const IconThemeData(color: AppColors.textSecondaryDark, size: 24);
        }),
      ),
    );
  }
}
