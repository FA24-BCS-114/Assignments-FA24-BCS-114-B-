import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VeritasReg 114 Institutional Visual Identity.
/// Deep Forest Green, Rich Emerald, Warm Ivory, Pure White, Burnished Gold.
/// Strictly avoids blue palettes and fintech gradients.
class VeritasPalette {
  const VeritasPalette._();

  static const Color forestDeep = Color(0xFF143D2B);
  static const Color forestMid = Color(0xFF1A4F38);
  static const Color emeraldRich = Color(0xFF1E6F4E);
  static const Color emeraldSoft = Color(0xFFE7F3EC);

  static const Color ivoryWarm = Color(0xFFF7F4EC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color parchmentBorder = Color(0xFFE4DEC9);
  static const Color parchmentMuted = Color(0xFFEEE8D5);

  static const Color goldBurnished = Color(0xFFB8924A);
  static const Color goldSoft = Color(0xFFF6EDD9);

  static const Color inkPrimary = Color(0xFF17231C);
  static const Color inkSecondary = Color(0xFF495A50);
  static const Color inkMuted = Color(0xFF728278);

  // Sync status semantic colors
  static const Color statusSynced = Color(0xFF1B7A4E);
  static const Color statusSyncedBg = Color(0xFFE6F4EC);

  static const Color statusPending = Color(0xFFC4841D);
  static const Color statusPendingBg = Color(0xFFFCF3E1);

  static const Color statusSyncing = Color(0xFF2A7B76);
  static const Color statusSyncingBg = Color(0xFFE5F3F1);

  static const Color statusFailed = Color(0xFFB9382C);
  static const Color statusFailedBg = Color(0xFFFBEAE8);

  static const List<Color> avatarTones = <Color>[
    Color(0xFF143D2B),
    Color(0xFF1E6F4E),
    Color(0xFF8C6B2F),
    Color(0xFF2A7B76),
    Color(0xFF5A4E3C),
    Color(0xFF3E6347),
  ];

  static Color avatarColorFor(String seed) {
    if (seed.isEmpty) return forestDeep;
    var hash = 0;
    for (final code in seed.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return avatarTones[hash % avatarTones.length];
  }
}

class VeritasTheme {
  const VeritasTheme._();

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static ThemeData buildTheme() {
    const baseScheme = ColorScheme(
      brightness: Brightness.light,
      primary: VeritasPalette.forestDeep,
      onPrimary: Colors.white,
      primaryContainer: VeritasPalette.emeraldSoft,
      onPrimaryContainer: VeritasPalette.forestDeep,
      secondary: VeritasPalette.emeraldRich,
      onSecondary: Colors.white,
      secondaryContainer: VeritasPalette.goldSoft,
      onSecondaryContainer: VeritasPalette.forestDeep,
      tertiary: VeritasPalette.goldBurnished,
      onTertiary: Colors.white,
      tertiaryContainer: VeritasPalette.goldSoft,
      onTertiaryContainer: VeritasPalette.inkPrimary,
      error: VeritasPalette.statusFailed,
      onError: Colors.white,
      errorContainer: VeritasPalette.statusFailedBg,
      onErrorContainer: VeritasPalette.statusFailed,
      surface: VeritasPalette.surfaceWhite,
      onSurface: VeritasPalette.inkPrimary,
      surfaceContainerHighest: VeritasPalette.parchmentMuted,
      onSurfaceVariant: VeritasPalette.inkSecondary,
      outline: VeritasPalette.parchmentBorder,
      outlineVariant: VeritasPalette.parchmentMuted,
      shadow: Color(0x14143D2B),
      scrim: Color(0x66143D2B),
      inverseSurface: VeritasPalette.forestDeep,
      onInverseSurface: VeritasPalette.ivoryWarm,
      inversePrimary: VeritasPalette.goldBurnished,
    );

    final baseTextTheme = (GoogleFonts.config.allowRuntimeFetching
            ? GoogleFonts.manropeTextTheme()
            : ThemeData.light(useMaterial3: true)
                .textTheme
                .apply(fontFamily: 'Manrope'))
        .apply(
      bodyColor: VeritasPalette.inkPrimary,
      displayColor: VeritasPalette.inkPrimary,
    );

    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: VeritasPalette.forestDeep,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: VeritasPalette.forestDeep,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: VeritasPalette.inkPrimary,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: VeritasPalette.inkPrimary,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: VeritasPalette.inkPrimary,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: VeritasPalette.inkSecondary,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: VeritasPalette.inkPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: VeritasPalette.inkSecondary,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        color: VeritasPalette.inkMuted,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: VeritasPalette.ivoryWarm,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: VeritasPalette.ivoryWarm,
        foregroundColor: VeritasPalette.forestDeep,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: VeritasPalette.forestDeep,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: const IconThemeData(color: VeritasPalette.forestDeep),
      ),
      cardTheme: CardTheme(
        color: VeritasPalette.surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: VeritasPalette.parchmentBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: VeritasPalette.parchmentBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VeritasPalette.surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: VeritasPalette.inkMuted,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: VeritasPalette.inkSecondary,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VeritasPalette.parchmentBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VeritasPalette.parchmentBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: VeritasPalette.emeraldRich,
            width: 1.7,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VeritasPalette.statusFailed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: VeritasPalette.statusFailed,
            width: 1.7,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VeritasPalette.forestDeep,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VeritasPalette.forestDeep,
          side: const BorderSide(color: VeritasPalette.parchmentBorder, width: 1.3),
          backgroundColor: VeritasPalette.surfaceWhite,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: VeritasPalette.emeraldRich,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: VeritasPalette.forestDeep,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: VeritasPalette.surfaceWhite,
        selectedColor: VeritasPalette.forestDeep,
        secondarySelectedColor: VeritasPalette.forestDeep,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: VeritasPalette.inkPrimary,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: Colors.white,
        ),
        side: const BorderSide(color: VeritasPalette.parchmentBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: VeritasPalette.surfaceWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: VeritasPalette.emeraldSoft,
        elevation: 4,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? VeritasPalette.forestDeep
                : VeritasPalette.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? VeritasPalette.forestDeep
                : VeritasPalette.inkMuted,
            size: 22,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: VeritasPalette.forestDeep,
        indicatorColor: VeritasPalette.emeraldRich,
        selectedIconTheme: const IconThemeData(
          color: VeritasPalette.goldSoft,
          size: 23,
        ),
        unselectedIconTheme: IconThemeData(
          color: VeritasPalette.ivoryWarm.withOpacity(0.74),
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: VeritasPalette.goldSoft,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: VeritasPalette.ivoryWarm.withOpacity(0.74),
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: VeritasPalette.forestDeep,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: VeritasPalette.surfaceWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: VeritasPalette.parchmentBorder),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return VeritasPalette.inkMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return VeritasPalette.emeraldRich;
          }
          return VeritasPalette.parchmentMuted;
        }),
      ),
    );
  }
}
