import 'package:flutter/material.dart';

abstract final class DrosophilaColors {
  static const met = Color(0xFF2E7D5B);
  static const metLight = Color(0xFFE8F5EE);
  static const notMet = Color(0xFFC62828);
  static const notMetLight = Color(0xFFFDE8E8);
  static const indeterminate = Color(0xFFE8A317);
  static const indeterminateLight = Color(0xFFFFF8E1);
  static const surface = Color(0xFFF7F8FA);
  static const cardBorder = Color(0xFFE2E5EA);
  static const textPrimary = Color(0xFF1A1D23);
  static const textSecondary = Color(0xFF5F6673);
  static const scoreHigh = Color(0xFF2E7D5B);
  static const scoreMedium = Color(0xFFE8A317);
  static const scoreLow = Color(0xFFC62828);
}

ThemeData drosophilaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1565C0),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: DrosophilaColors.surface,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: DrosophilaColors.cardBorder),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}
