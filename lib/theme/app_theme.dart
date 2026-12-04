import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light Mode Tokens
  static const lightCanvas = Color(0xFFF6F5EE);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightLeaf = Color(0xFF1F5C3A);
  static const lightLeafSoft = Color(0xFFE3EDE6);
  static const lightCitrus = Color(0xFFC45D27);
  static const lightCitrusSoft = Color(0xFFF6EAE2);
  static const lightBotanical = Color(0xFF163826);
  static const lightText = Color(0xFF141E18);
  static const lightMuted = Color(0xFF6B7870);
  static const lightBorder = Color(0xFFE6E4DA);

  // Dark Mode Tokens
  static const darkCanvas = Color(0xFF0E1410);
  static const darkSurface = Color(0xFF161F19);
  static const darkLeaf = Color(0xFF9CD88F);
  static const darkLeafSoft = Color(0xFF213327);
  static const darkCitrus = Color(0xFFF2A36B);
  static const darkCitrusSoft = Color(0xFF33241A);
  static const darkBotanical = Color(0xFF173624);
  static const darkText = Color(0xFFE9EFEA);
  static const darkMuted = Color(0xFF8C9B91);
  static const darkBorder = Color(0xFF243229);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightCanvas,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightLeaf,
        secondary: AppColors.lightCitrus,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightText,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: AppColors.lightText,
        displayColor: AppColors.lightText,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkLeaf,
        secondary: AppColors.darkCitrus,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkText,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
    );
  }

  static TextStyle monoStyle(BuildContext context, {double size = 11, Color? color, FontWeight weight = FontWeight.w500}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GoogleFonts.ibmPlexMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? (isDark ? AppColors.darkMuted : AppColors.lightMuted),
    );
  }
}