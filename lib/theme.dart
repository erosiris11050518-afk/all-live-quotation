import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFEFE9DF);
  static const surface = Color(0xFFFBF5EB);
  static const raised = Color(0xFFF6EEE2);
  static const selected = Color(0xFFFFB574);
  static const ink = Color(0xFF302D28);
  static const muted = Color(0xFF756858);
  static const line = Color(0xFFDAD0C2);
  static const charcoal = Color(0xFF302F2B);
  static const onDark = Color(0xFFFAF2E7);
  static const mutedOnDark = Color(0xFFCDC1B1);
  static const apricot = Color(0xFFF5D3B0);
  static const orange = Color(0xFFFF852F);
}

ThemeData appTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        brightness: Brightness.light,
      ).copyWith(
        primary: const Color(0xFFAC480B),
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        surfaceContainerHighest: AppColors.raised,
        outline: AppColors.line,
        secondaryContainer: AppColors.selected,
        onSecondaryContainer: AppColors.ink,
      );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'NotoSansSC',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: AppColors.line,
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 14, height: 1.7),
      bodySmall: TextStyle(fontSize: 12, height: 1.6),
      titleLarge: TextStyle(fontSize: 23, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.raised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      textColor: AppColors.ink,
      iconColor: AppColors.muted,
    ),
  );
}
