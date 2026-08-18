import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta y tipografía minimalista compartida por los temas claro y oscuro.
class AppColors {
  AppColors._();

  // Oscuro (por defecto — pensado para pantallas AMOLED como el S24 Ultra)
  static const darkBg = Color(0xFF0E0F13);
  static const darkSurface = Color(0xFF17181F);
  static const darkSurfaceAlt = Color(0xFF1F212A);
  static const darkBorder = Color(0xFF2A2C37);

  // Claro
  static const lightBg = Color(0xFFF7F7FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFEFEFF4);
  static const lightBorder = Color(0xFFE2E2EA);

  // Acentos (comunes a ambos temas)
  static const accent = Color(0xFF7C6FFF);
  static const accentSoft = Color(0xFFA79BFF);
  static const success = Color(0xFF34D399);
  static const error = Color(0xFFF87171);
  static const textMutedDark = Color(0xFF9599AA);
  static const textMutedLight = Color(0xFF6B6E7B);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: AppColors.accent,
        secondary: AppColors.accentSoft,
        surface: AppColors.darkSurface,
        error: AppColors.error,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: Colors.white,
      ),
      dividerColor: AppColors.darkBorder,
      splashFactory: InkRipple.splashFactory,
    );
  }

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: const Color(0xFF16171D),
      displayColor: const Color(0xFF16171D),
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.light,
        primary: AppColors.accent,
        secondary: AppColors.accentSoft,
        surface: AppColors.lightSurface,
        error: AppColors.error,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: Color(0xFF16171D),
      ),
      dividerColor: AppColors.lightBorder,
      splashFactory: InkRipple.splashFactory,
    );
  }
}

/// Helpers para acceder a colores que dependen del brillo actual sin
/// repetir el condicional en cada widget.
extension BuildContextTheme on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get surfaceColor => isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get surfaceAltColor => isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt;

  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get mutedTextColor => isDark ? AppColors.textMutedDark : AppColors.textMutedLight;
}
