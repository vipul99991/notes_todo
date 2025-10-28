import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

enum ThemeVariant {
  blue,
  purple,
  green,
  orange,
  pink,
  teal,
  red,
  indigo,
}

extension ThemeVariantExtension on ThemeVariant {
  String get name {
    switch (this) {
      case ThemeVariant.blue:
        return 'Ocean Blue';
      case ThemeVariant.purple:
        return 'Mystic Purple';
      case ThemeVariant.green:
        return 'Nature Green';
      case ThemeVariant.orange:
        return 'Sunset Orange';
      case ThemeVariant.pink:
        return 'Blossom Pink';
      case ThemeVariant.teal:
        return 'Mint Teal';
      case ThemeVariant.red:
        return 'Passion Red';
      case ThemeVariant.indigo:
        return 'Royal Indigo';
    }
  }

  String get emoji {
    switch (this) {
      case ThemeVariant.blue:
        return '🌊';
      case ThemeVariant.purple:
        return '🔮';
      case ThemeVariant.green:
        return '🌿';
      case ThemeVariant.orange:
        return '🌅';
      case ThemeVariant.pink:
        return '🌸';
      case ThemeVariant.teal:
        return '💎';
      case ThemeVariant.red:
        return '❤️';
      case ThemeVariant.indigo:
        return '👑';
    }
  }

  Map<String, Color> get colors {
    switch (this) {
      case ThemeVariant.blue:
        return {
          'primary': const Color(0xFF667EEA),
          'secondary': const Color(0xFF764BA2),
          'accent': const Color(0xFF4FACFE),
        };
      case ThemeVariant.purple:
        return {
          'primary': const Color(0xFF764BA2),
          'secondary': const Color(0xFFF093FB),
          'accent': const Color(0xFF9D50BB),
        };
      case ThemeVariant.green:
        return {
          'primary': const Color(0xFF4ECDC4),
          'secondary': const Color(0xFF43E97B),
          'accent': const Color(0xFF38EF7D),
        };
      case ThemeVariant.orange:
        return {
          'primary': const Color(0xFFFFA726),
          'secondary': const Color(0xFFFF6B35),
          'accent': const Color(0xFFFEE140),
        };
      case ThemeVariant.pink:
        return {
          'primary': const Color(0xFFF093FB),
          'secondary': const Color(0xFFFA709A),
          'accent': const Color(0xFFFF9A9E),
        };
      case ThemeVariant.teal:
        return {
          'primary': const Color(0xFF26D0CE),
          'secondary': const Color(0xFF1A2980),
          'accent': const Color(0xFF26D0CE),
        };
      case ThemeVariant.red:
        return {
          'primary': const Color(0xFFEF5350),
          'secondary': const Color(0xFFE91E63),
          'accent': const Color(0xFFFF5722),
        };
      case ThemeVariant.indigo:
        return {
          'primary': const Color(0xFF3F51B5),
          'secondary': const Color(0xFF7986CB),
          'accent': const Color(0xFF5C6BC0),
        };
    }
  }

  LinearGradient get primaryGradient {
    final colors = this.colors;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        colors['primary']!,
        colors['secondary']!,
      ],
    );
  }

  LinearGradient get backgroundGradient {
    final colors = this.colors;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        colors['primary']!.withOpacity(0.1),
        colors['secondary']!.withOpacity(0.05),
        Colors.transparent,
      ],
    );
  }

  LinearGradient get darkBackgroundGradient {
    final colors = this.colors;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0F0F0F),
        colors['primary']!.withOpacity(0.05),
        const Color(0xFF1F1F1F),
      ],
    );
  }
}

class EnhancedAppTheme {
  // Base colors that don't change
  static const Color successColor = Color(0xFF4ECDC4);
  static const Color warningColor = Color(0xFFFFA726);
  static const Color errorColor = Color(0xFFEF5350);

  // Text Colors
  static const Color textPrimaryColor = Color(0xFF1A1A1A);
  static const Color textSecondaryColor = Color(0xFF6B7280);
  static const Color textTertiaryColor = Color(0xFF9CA3AF);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1F1F1F);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // Animation Curves
  static const Curve smoothCurve = Curves.easeInOutCubic;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve sharpCurve = Curves.easeInOut;

  // Responsive breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  static ThemeData lightTheme(ThemeVariant variant) {
    final colors = variant.colors;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: colors['primary']!,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors['primary']!,
        brightness: Brightness.light,
        primary: colors['primary']!,
        secondary: colors['secondary']!,
        tertiary: colors['accent']!,
        surface: surfaceLight,
        background: backgroundLight,
        error: errorColor,
      ),
      textTheme: _buildTextTheme(Brightness.light),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimaryColor,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        color: surfaceLight.withOpacity(0.7),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors['primary']!,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors['primary']!.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide(
            color: colors['primary']!,
            width: 2,
          ),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: textSecondaryColor,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors['primary']!,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors['primary']!,
        unselectedLabelColor: textSecondaryColor,
        indicatorColor: colors['primary']!,
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors['primary']!.withOpacity(0.1),
        labelStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: colors['primary']!,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
    );
  }

  static ThemeData darkTheme(ThemeVariant variant) {
    final colors = variant.colors;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: colors['primary']!,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors['primary']!,
        brightness: Brightness.dark,
        primary: colors['primary']!,
        secondary: colors['secondary']!,
        tertiary: colors['accent']!,
        surface: surfaceDark,
        background: backgroundDark,
        error: errorColor,
      ),
      textTheme: _buildTextTheme(Brightness.dark),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        color: surfaceDark.withOpacity(0.7),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors['primary']!,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors['primary']!.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide(
            color: colors['primary']!,
            width: 2,
          ),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: Colors.white70,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors['primary']!,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors['primary']!,
        unselectedLabelColor: Colors.white60,
        indicatorColor: colors['primary']!,
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors['primary']!.withOpacity(0.2),
        labelStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: colors['primary']!,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final baseColor =
        brightness == Brightness.light ? textPrimaryColor : Colors.white;

    return TextTheme(
      displayLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),
      displayMedium: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),
      displaySmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
      bodySmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: baseColor.withOpacity(0.8),
      ),
      labelLarge: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      labelMedium: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      labelSmall: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: baseColor.withOpacity(0.8),
      ),
    );
  }

  // Helper methods for responsive design
  static double getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return spacingM;
    if (width < tabletBreakpoint) return spacingL;
    return spacingXL;
  }

  static int getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return 2;
    if (width < tabletBreakpoint) return 3;
    return 4;
  }

  static double getCardWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return width * 0.9;
    if (width < tabletBreakpoint) return width * 0.7;
    return width * 0.5;
  }

  // Get gradients for theme variant
  static LinearGradient getBackgroundGradient(
      ThemeVariant variant, bool isDark) {
    return isDark ? variant.darkBackgroundGradient : variant.backgroundGradient;
  }

  static LinearGradient getPrimaryGradient(ThemeVariant variant) {
    return variant.primaryGradient;
  }
}
