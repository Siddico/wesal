import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

typedef ThemeTextBuilder = TextStyle Function(
  double size,
  FontWeight weight, {
  Color? color,
  double height,
  double letterSpacing,
});

InputDecorationTheme buildWassalInputTheme(
  WassalPalette palette,
  ColorScheme colorScheme,
  ThemeTextBuilder text,
) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecorationTheme(
    filled: true,
    fillColor: palette.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border(palette.border),
    enabledBorder: border(palette.border),
    focusedBorder: border(colorScheme.primary, 1.6),
    errorBorder: border(palette.danger),
    focusedErrorBorder: border(palette.danger, 1.6),
    hintStyle: text(13.5, FontWeight.w400, color: palette.textHint),
    labelStyle: text(13.5, FontWeight.w500, color: palette.textSecondary),
    prefixIconColor: palette.textSecondary,
    suffixIconColor: palette.textSecondary,
    errorStyle: text(12, FontWeight.w500, color: palette.danger),
  );
}

ElevatedButtonThemeData buildWassalElevatedButtonTheme(
  ColorScheme colorScheme,
  ThemeTextBuilder text,
) =>
    ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: text(14.5, FontWeight.w700, height: 1.2),
      ),
    );

OutlinedButtonThemeData buildWassalOutlinedButtonTheme(
  WassalPalette palette,
  ThemeTextBuilder text,
) =>
    OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.textPrimary,
        side: BorderSide(color: palette.border, width: 1.3),
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: text(13.5, FontWeight.w600, height: 1.2),
      ),
    );

ChipThemeData buildWassalChipTheme(
  WassalPalette palette,
  bool isDark,
  ThemeTextBuilder text,
) {
  final selectedFg = isDark ? palette.goldLight : Colors.white;
  final selectedBg = isDark ? palette.goldSoft : palette.brand;
  final selectedBorder = isDark
      ? palette.gold.withValues(alpha: 0.7)
      : palette.gold.withValues(alpha: 0.55);
  return ChipThemeData(
    backgroundColor: palette.surface,
    selectedColor: selectedBg,
    checkmarkColor: isDark ? palette.gold : palette.goldLight,
    side: WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return BorderSide(color: selectedBorder, width: 1.2);
      }
      return BorderSide(color: palette.border);
    }),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    labelStyle: WidgetStateTextStyle.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return text(12.5, FontWeight.w700, color: selectedFg);
      }
      return text(12.5, FontWeight.w600, color: palette.textPrimary);
    }),
    secondaryLabelStyle: text(12.5, FontWeight.w700, color: selectedFg),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
