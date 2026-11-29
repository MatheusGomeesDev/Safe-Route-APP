import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta e esquemas de cor gerados pelo Material Theme Builder
/// (seed #0F4500, export "material-theme.json").
class AppTheme {
  // Cores "legadas" usadas diretamente em telas (precisam ser const).
  // Mapeadas para os tokens mais próximos do esquema claro do JSON.
  static const Color primaryGreen = Color(0xFF426834); // schemes.light.primary
  static const Color primaryDark = Color(0xFF2B4F1E); // schemes.light.onPrimaryContainer
  static const Color accentGreen = Color(0xFF669F51); // palettes.primary.60
  static const Color lightGreen = Color(0xFFC3EFAD); // schemes.light.primaryContainer
  static const Color sosRed = Color(0xFFBA1A1A); // schemes.light.error
  static const Color warningOrange = Color(0xFFF4A261); // sem equivalente no JSON, mantida
  static const Color darkBlue = Color(0xFF1D3557); // sem equivalente no JSON, mantida
  static const Color backgroundLight = Color(0xFFF8FAF0); // schemes.light.background

  static const Color beige = Color(0xFFF2F5EA); // schemes.light.surfaceContainerLow
  static const Color sand = Color(0xFFE1E4DA); // schemes.light.surfaceContainerHighest
  static const Color textDark = Color(0xFF191D17); // schemes.light.onBackground
  static const Color textMuted = Color(0xFF43483F); // schemes.light.onSurfaceVariant

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF426834),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFC3EFAD),
    onPrimaryContainer: Color(0xFF2B4F1E),
    secondary: Color(0xFF54624D),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD8E7CC),
    onSecondaryContainer: Color(0xFF3D4B36),
    tertiary: Color(0xFF386667),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFBCEBED),
    onTertiaryContainer: Color(0xFF1E4E4F),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFF8FAF0),
    onSurface: Color(0xFF191D17),
    surfaceContainerHighest: Color(0xFFE1E4DA),
    surfaceContainerHigh: Color(0xFFE7E9DF),
    surfaceContainer: Color(0xFFECEFE5),
    surfaceContainerLow: Color(0xFFF2F5EA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceDim: Color(0xFFD8DBD1),
    surfaceBright: Color(0xFFF8FAF0),
    onSurfaceVariant: Color(0xFF43483F),
    outline: Color(0xFF73796E),
    outlineVariant: Color(0xFFC3C8BB),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2E312B),
    onInverseSurface: Color(0xFFEFF2E8),
    inversePrimary: Color(0xFFA7D293),
    surfaceTint: Color(0xFF426834),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA7D293),
    onPrimary: Color(0xFF153809),
    primaryContainer: Color(0xFF2B4F1E),
    onPrimaryContainer: Color(0xFFC3EFAD),
    secondary: Color(0xFFBCCBB0),
    onSecondary: Color(0xFF273421),
    secondaryContainer: Color(0xFF3D4B36),
    onSecondaryContainer: Color(0xFFD8E7CC),
    tertiary: Color(0xFFA0CFD1),
    onTertiary: Color(0xFF003738),
    tertiaryContainer: Color(0xFF1E4E4F),
    onTertiaryContainer: Color(0xFFBCEBED),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF11140F),
    onSurface: Color(0xFFE1E4DA),
    surfaceContainerHighest: Color(0xFF32362F),
    surfaceContainerHigh: Color(0xFF272B25),
    surfaceContainer: Color(0xFF1D211B),
    surfaceContainerLow: Color(0xFF191D17),
    surfaceContainerLowest: Color(0xFF0C0F0A),
    surfaceDim: Color(0xFF11140F),
    surfaceBright: Color(0xFF373A33),
    onSurfaceVariant: Color(0xFFC3C8BB),
    outline: Color(0xFF8D9387),
    outlineVariant: Color(0xFF43483F),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE1E4DA),
    onInverseSurface: Color(0xFF2E312B),
    inversePrimary: Color(0xFF426834),
    surfaceTint: Color(0xFFA7D293),
  );

  static ThemeData get lightTheme => _buildTheme(_lightScheme);

  static ThemeData get darkTheme => _buildTheme(_darkScheme);

  static ThemeData _buildTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      visualDensity: VisualDensity.compact,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 52,
        titleTextStyle: GoogleFonts.inter(
          color: scheme.onPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(double.infinity, 44),
          side: BorderSide(color: scheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
