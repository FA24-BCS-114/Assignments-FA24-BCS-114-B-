import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NeonPalette {
  NeonPalette._();

  static const Color obsidian = Color(0xFF070B16);
  static const Color graphite = Color(0xFF11192E);
  static const Color panelGlass = Color(0xFF16223D);
  static const Color panelBorder = Color(0xFF263861);

  static const Color cyan = Color(0xFF00E5FF);
  static const Color magenta = Color(0xFFFF2E93);
  static const Color amber = Color(0xFFFFB800);
  static const Color lime = Color(0xFF39FF14);
  static const Color crimson = Color(0xFFFF3B5C);
  static const Color violet = Color(0xFF9D4EDD);
  static const Color steel = Color(0xFF7B93B8);

  static const Color textPrimary = Color(0xFFF3F8FF);
  static const Color textSecondary = Color(0xFF8FA5CC);

  static Color hpTierColor(int hp) {
    if (hp <= 3) return cyan;
    if (hp <= 7) return lime;
    if (hp <= 14) return amber;
    if (hp <= 24) return magenta;
    if (hp <= 40) return crimson;
    return violet;
  }

  static Color darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  static Color lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }
}

class NeonTheme {
  NeonTheme._();

  static TextStyle display({
    double size = 24,
    FontWeight weight = FontWeight.w800,
    Color color = NeonPalette.textPrimary,
    double letterSpacing = 1.2,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'Roboto',
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.orbitron(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']);
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = NeonPalette.textPrimary,
    double letterSpacing = 0.2,
    double? height,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'Roboto',
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
    return GoogleFonts.rajdhani(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']);
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeonPalette.obsidian,
      colorScheme: const ColorScheme.dark(
        surface: NeonPalette.graphite,
        primary: NeonPalette.cyan,
        secondary: NeonPalette.magenta,
        tertiary: NeonPalette.amber,
        error: NeonPalette.crimson,
        onSurface: NeonPalette.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: NeonPalette.obsidian,
        foregroundColor: NeonPalette.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: display(size: 18, letterSpacing: 1.8),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? NeonPalette.obsidian
              : NeonPalette.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? NeonPalette.cyan
              : NeonPalette.panelBorder;
        }),
      ),
    );
  }
}
