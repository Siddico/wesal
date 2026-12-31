import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/theme/wassal_component_themes.dart';

class AppTheme {
  static const String fontFamily = 'Alexandria';

  static const Color primaryColor = Color(0xFF0E1D30);
  static const Color secondaryColor = Color(0xFF1B3350);
  static const Color accentColor = Color(0xFFC6A45B);
  static const Color backgroundColor = Color(0xFFFAF8F4);
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFBD3434);
  static const Color successColor = Color(0xFF1E7A52);
  static const Color textPrimaryColor = primaryColor;
  static const Color textSecondaryColor = Color(0xFF5D6673);
  static const Color textHintColor = Color(0xFF98A0AB);
  static const Color borderColor = Color(0xFFE7E2D6);
  static const Color shadowColor = Color(0x140E1D30);

  static ThemeData get lightTheme =>
      _buildTheme(brightness: Brightness.light, palette: WassalPalette.light);

  static ThemeData get darkTheme =>
      _buildTheme(brightness: Brightness.dark, palette: WassalPalette.dark);

  static ThemeData _buildTheme({
    required Brightness brightness,
    required WassalPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    TextStyle text(double size, FontWeight weight, {Color? color, double height = 1.4, double letterSpacing = 0}) =>
        TextStyle(fontFamily: fontFamily, fontSize: size, fontWeight: weight, color: color ?? palette.textPrimary, height: height, letterSpacing: letterSpacing);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? palette.gold : palette.brand,
      onPrimary: isDark ? const Color(0xFF071122) : Colors.white,
      secondary: palette.secondary,
      onSecondary: Colors.white,
      tertiary: palette.gold,
      onTertiary: const Color(0xFF0E1F3D),
      error: palette.danger,
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      outline: palette.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: palette.background,
      colorScheme: colorScheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: palette.textPrimary),
        titleTextStyle: text(19, FontWeight.w700, height: 1.25),
      ),
      textTheme: TextTheme(
        displayLarge: text(30, FontWeight.w700, height: 1.25),
        displayMedium: text(26, FontWeight.w700, height: 1.25),
        displaySmall: text(22, FontWeight.w700, height: 1.3),
        headlineLarge: text(21, FontWeight.w700, height: 1.3),
        headlineMedium: text(18, FontWeight.w700, height: 1.3),
        headlineSmall: text(16, FontWeight.w600, height: 1.35),
        titleLarge: text(16, FontWeight.w700, height: 1.35),
        titleMedium: text(14.5, FontWeight.w600, height: 1.35),
        titleSmall: text(13, FontWeight.w600, height: 1.35),
        bodyLarge: text(15, FontWeight.w400, height: 1.5),
        bodyMedium: text(13.5, FontWeight.w400, height: 1.5),
        bodySmall: text(12, FontWeight.w400, color: palette.textSecondary),
        labelLarge: text(14, FontWeight.w600, height: 1.25),
        labelMedium: text(12, FontWeight.w600, color: palette.textSecondary, height: 1.25),
        labelSmall: text(11, FontWeight.w500, color: palette.textSecondary, height: 1.25),
      ),
      inputDecorationTheme: buildWassalInputTheme(palette, colorScheme, text),
      elevatedButtonTheme: buildWassalElevatedButtonTheme(colorScheme, text),
      outlinedButtonTheme: buildWassalOutlinedButtonTheme(palette, text),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? palette.gold : palette.brand,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: text(13.5, FontWeight.w600, height: 1.2),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? palette.gold : palette.brand,
        foregroundColor: isDark ? const Color(0xFF071122) : Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        extendedTextStyle: text(13.5, FontWeight.w700, height: 1.2),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: palette.border)),
      ),
      chipTheme: buildWassalChipTheme(palette, isDark, text),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: text(17, FontWeight.w700),
        contentTextStyle: text(13.5, FontWeight.w400, color: palette.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: isDark ? palette.gold : palette.brand,
        unselectedLabelColor: palette.textSecondary,
        indicatorColor: palette.gold,
        labelStyle: text(13.5, FontWeight.w700),
        unselectedLabelStyle: text(13.5, FontWeight.w500),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentTextStyle: text(13, FontWeight.w600, color: Colors.white),
      ),
      dividerTheme: DividerThemeData(color: palette.border, thickness: 1, space: 1),
    );
  }
}
