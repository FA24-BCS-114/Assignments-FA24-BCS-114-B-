import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VaultID 114 Private-Banking Fintech color palette.
class VaultColors {
  VaultColors._();

  static const Color deepNavy = Color(0xFF0B1D3A);
  static const Color navyMid = Color(0xFF14315E);
  static const Color electricBlue = Color(0xFF1D63FF);
  static const Color electricBlueDark = Color(0xFF154ED4);
  static const Color crispOffWhite = Color(0xFFF6F8FC);
  static const Color softCyan = Color(0xFF38D9F5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color hairlineBorder = Color(0xFFE4EAF5);

  static const Color inkPrimary = Color(0xFF0B1D3A);
  static const Color inkSecondary = Color(0xFF4F607A);
  static const Color inkMuted = Color(0xFF8896AC);

  static const Color success = Color(0xFF0E9F6E);
  static const Color successSoft = Color(0xFFEAFBF4);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFFF8EB);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color infoSoft = Color(0xFFEBF3FF);
}

/// Curated gradients for selective hero surfaces and security crests.
class VaultGradients {
  VaultGradients._();

  static const LinearGradient heroCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      VaultColors.deepNavy,
      VaultColors.navyMid,
      VaultColors.electricBlue,
    ],
    stops: [0.0, 0.56, 1.0],
  );

  static const LinearGradient splashBackdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF071327),
      VaultColors.deepNavy,
      Color(0xFF122C57),
    ],
  );

  static const LinearGradient accentPill = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      VaultColors.electricBlue,
      VaultColors.softCyan,
    ],
  );
}

/// Subtle navy-tinted elevation shadows.
class VaultShadows {
  VaultShadows._();

  static List<BoxShadow> get card => const [
        BoxShadow(
          color: Color(0x0D0B1D3A),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
        BoxShadow(
          color: Color(0x060B1D3A),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get button => const [
        BoxShadow(
          color: Color(0x331D63FF),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get focusGlow => const [
        BoxShadow(
          color: Color(0x241D63FF),
          blurRadius: 12,
          spreadRadius: 1,
          offset: Offset(0, 2),
        ),
      ];
}

/// Application-wide Material 3 theme with Poppins headings & Inter body text.
class VaultTheme {
  VaultTheme._();

  static TextStyle headingStyle({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = VaultColors.inkPrimary,
    double? height,
    double? letterSpacing,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'Poppins',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle bodyStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = VaultColors.inkSecondary,
    double? height,
    double? letterSpacing,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'Inter',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get lightTheme {
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: VaultColors.electricBlue,
      brightness: Brightness.light,
      primary: VaultColors.electricBlue,
      onPrimary: VaultColors.surfaceWhite,
      secondary: VaultColors.deepNavy,
      onSecondary: VaultColors.surfaceWhite,
      tertiary: VaultColors.softCyan,
      surface: VaultColors.surfaceWhite,
      onSurface: VaultColors.inkPrimary,
      error: VaultColors.danger,
      onError: VaultColors.surfaceWhite,
    );

    final baseTextTheme = GoogleFonts.config.allowRuntimeFetching
        ? GoogleFonts.interTextTheme()
        : ThemeData.light(useMaterial3: true)
            .textTheme
            .apply(fontFamily: 'Inter');
    final textTheme = baseTextTheme.copyWith(
      displayLarge: headingStyle(fontSize: 34, letterSpacing: -0.8),
      displayMedium: headingStyle(fontSize: 28, letterSpacing: -0.6),
      headlineLarge: headingStyle(fontSize: 26, letterSpacing: -0.5),
      headlineMedium: headingStyle(fontSize: 22, letterSpacing: -0.4),
      headlineSmall: headingStyle(fontSize: 19, fontWeight: FontWeight.w600),
      titleLarge: headingStyle(fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: headingStyle(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: headingStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: bodyStyle(fontSize: 16, color: VaultColors.inkPrimary),
      bodyMedium: bodyStyle(fontSize: 14, color: VaultColors.inkSecondary),
      bodySmall: bodyStyle(fontSize: 12, color: VaultColors.inkMuted),
      labelLarge: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: VaultColors.inkPrimary,
      ),
      labelMedium: bodyStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: VaultColors.inkSecondary,
      ),
      labelSmall: bodyStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: VaultColors.inkMuted,
        letterSpacing: 0.4,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseColorScheme,
      scaffoldBackgroundColor: VaultColors.crispOffWhite,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: VaultColors.crispOffWhite,
        foregroundColor: VaultColors.deepNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headingStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: VaultColors.deepNavy,
        ),
      ),
      cardTheme: CardTheme(
        color: VaultColors.surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: VaultColors.hairlineBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: VaultColors.hairlineBorder,
        thickness: 1,
        space: 1,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: Color(0xFFBFCBE0), width: 1.5),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return VaultColors.electricBlue;
          }
          return VaultColors.surfaceWhite;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return VaultColors.surfaceWhite;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return VaultColors.electricBlue;
          }
          return const Color(0xFFD5DFEE);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: VaultColors.surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: VaultColors.hairlineBorder),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: VaultColors.surfaceWhite,
        selectedItemColor: VaultColors.electricBlue,
        unselectedItemColor: VaultColors.inkMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: bodyStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: VaultColors.electricBlue,
        ),
        unselectedLabelStyle: bodyStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: VaultColors.inkMuted,
        ),
      ),
    );
  }
}
