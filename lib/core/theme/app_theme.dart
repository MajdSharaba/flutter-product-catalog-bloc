import 'package:flutter/material.dart';
import 'design_tokens.dart';

abstract final class AppTheme {
  static const Color primaryColor = Color(0xFF111827);
  static const Color accentColor = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF9FAFB);
  static const Color surfaceColor = Colors.white;
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color dividerColor = Color(0xFFD1D5DB);
  static const Color imageBackgroundColor = Color(0xFFF3F4F6);

  // Status & Banner colors
  static const Color stockSuccessBackground = Color(0xFFDCFCE7);
  static const Color stockSuccessText = Color(0xFF166534);
  static const Color stockDangerBackground = Color(0xFFFEE2E2);
  static const Color stockDangerText = Color(0xFF991B1B);

  static const Color offlineBannerBackground = Color(0xFFFEF3C7);
  static const Color offlineBannerBorder = Color(0xFFFCD34D);
  static const Color offlineBannerText = Color(0xFF92400E);

  // Reusable BorderRadius presets to avoid inline manual calls
  static final BorderRadius radiusSm =
      BorderRadius.circular(DesignTokens.radiusSm);
  static final BorderRadius radiusMd =
      BorderRadius.circular(DesignTokens.radiusMd);
  static final BorderRadius radiusLg =
      BorderRadius.circular(DesignTokens.radiusLg);
  static final BorderRadius radiusXl =
      BorderRadius.circular(DesignTokens.radiusXl);
  static final BorderRadius radiusPill =
      BorderRadius.circular(DesignTokens.radiusPill);
  static final BorderRadius sheetTopRadius =
      BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusXl));

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      secondary: accentColor,
      surface: surfaceColor,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: baseScheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: primaryColor,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: primaryColor,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radiusMd,
          side: const BorderSide(color: borderColor, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.spaceLg,
            vertical: DesignTokens.spaceMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: radiusSm,
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: imageBackgroundColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceLg,
          vertical: DesignTokens.spaceMd,
        ),
        border: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: const BorderSide(color: accentColor, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: primaryColor,
          letterSpacing: -0.3,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: primaryColor,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: primaryColor,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        labelLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: primaryColor,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
