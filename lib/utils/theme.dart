import 'package:flutter/material.dart';

class AppColors {
  static const blue      = Color(0xFF1A3A8F);
  static const blueDark  = Color(0xFF0F2460);
  static const blueLight = Color(0xFF2952C4);
  static const orange    = Color(0xFFE8943A);
  static const debtor    = Color(0xFFD32F2F);
  static const creditor  = Color(0xFF1976D2);
  static const safi      = Color(0xFF388E3C);
  static const bg        = Color(0xFFF4F6FA);
  static const rowEven   = Color(0xFFFFFFFF);
  static const rowOdd    = Color(0xFFEEF2FF);
  static const headerRow = Color(0xFF1A3A8F);
  static const text      = Color(0xFF0D1B4B);
  static const textLight = Color(0xFF6B7280);
  static const textSecondary = Color(0xFF6B7280);
  static const border    = Color(0xFFD1D5DB);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
            fontFamily: 'Vazirmatn', fontWeight: FontWeight.bold, fontSize: 15),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.blue, width: 2)),
      labelStyle: const TextStyle(color: AppColors.textLight),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );
}
