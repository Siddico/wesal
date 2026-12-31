import 'package:flutter/material.dart';

/// Semantic color palette sampled directly from `logorb.png`:
/// Navy `#0E1D30`, Soft Navy `#1B3350`, Gold `#C6A45B`, Ivory `#FAF8F4`.
@immutable
class WassalPalette extends ThemeExtension<WassalPalette> {
  final Color brand, brandDeep, brandSoft, secondary;
  final Color gold, goldLight, goldSoft;
  final Color background, surface, surfaceElevated, border;
  final Color textPrimary, textSecondary, textHint;
  final Color success, successSoft, warning, warningSoft;
  final Color danger, dangerSoft, info, infoSoft;

  const WassalPalette({
    required this.brand, required this.brandDeep, required this.brandSoft, required this.secondary,
    required this.gold, required this.goldLight, required this.goldSoft,
    required this.background, required this.surface, required this.surfaceElevated, required this.border,
    required this.textPrimary, required this.textSecondary, required this.textHint,
    required this.success, required this.successSoft, required this.warning, required this.warningSoft,
    required this.danger, required this.dangerSoft, required this.info, required this.infoSoft,
  });

  static const light = WassalPalette(
    brand: Color(0xFF0E1D30), brandDeep: Color(0xFF091422), brandSoft: Color(0xFFF1EFEA), secondary: Color(0xFF1B3350),
    gold: Color(0xFFC6A45B), goldLight: Color(0xFFDBC07C), goldSoft: Color(0xFFF8F2E4),
    background: Color(0xFFFAF8F4), surface: Color(0xFFFFFFFF), surfaceElevated: Color(0xFFFFFFFF), border: Color(0xFFE7E2D6),
    textPrimary: Color(0xFF0E1D30), textSecondary: Color(0xFF5D6673), textHint: Color(0xFF98A0AB),
    success: Color(0xFF1E7A52), successSoft: Color(0xFFE9F5EE), warning: Color(0xFFAD6B17), warningSoft: Color(0xFFFDF3E3),
    danger: Color(0xFFBD3434), dangerSoft: Color(0xFFFCEBEB), info: Color(0xFF1B3350), infoSoft: Color(0xFFEEF2F6),
  );

  static const dark = WassalPalette(
    brand: Color(0xFFDBC07C), brandDeep: Color(0xFF08111D), brandSoft: Color(0xFF18293E), secondary: Color(0xFF9AB4D1),
    gold: Color(0xFFDBC07C), goldLight: Color(0xFFEAD49A), goldSoft: Color(0xFF282419),
    background: Color(0xFF08111D), surface: Color(0xFF101E30), surfaceElevated: Color(0xFF172A41), border: Color(0xFF223751),
    textPrimary: Color(0xFFF6F4EF), textSecondary: Color(0xFFA2B1C3), textHint: Color(0xFF66778C),
    success: Color(0xFF42D191), successSoft: Color(0xFF102A22), warning: Color(0xFFF2BE5C), warningSoft: Color(0xFF2C2314),
    danger: Color(0xFFF27979), dangerSoft: Color(0xFF2E171B), info: Color(0xFF9AB4D1), infoSoft: Color(0xFF15263B),
  );

  @override
  WassalPalette copyWith({
    Color? brand, Color? brandDeep, Color? brandSoft, Color? secondary,
    Color? gold, Color? goldLight, Color? goldSoft,
    Color? background, Color? surface, Color? surfaceElevated, Color? border,
    Color? textPrimary, Color? textSecondary, Color? textHint,
    Color? success, Color? successSoft, Color? warning, Color? warningSoft,
    Color? danger, Color? dangerSoft, Color? info, Color? infoSoft,
  }) =>
      WassalPalette(
        brand: brand ?? this.brand, brandDeep: brandDeep ?? this.brandDeep, brandSoft: brandSoft ?? this.brandSoft, secondary: secondary ?? this.secondary,
        gold: gold ?? this.gold, goldLight: goldLight ?? this.goldLight, goldSoft: goldSoft ?? this.goldSoft,
        background: background ?? this.background, surface: surface ?? this.surface, surfaceElevated: surfaceElevated ?? this.surfaceElevated, border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary, textSecondary: textSecondary ?? this.textSecondary, textHint: textHint ?? this.textHint,
        success: success ?? this.success, successSoft: successSoft ?? this.successSoft, warning: warning ?? this.warning, warningSoft: warningSoft ?? this.warningSoft,
        danger: danger ?? this.danger, dangerSoft: dangerSoft ?? this.dangerSoft, info: info ?? this.info, infoSoft: infoSoft ?? this.infoSoft,
      );

  @override
  WassalPalette lerp(ThemeExtension<WassalPalette>? other, double t) {
    if (other is! WassalPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return WassalPalette(
      brand: l(brand, other.brand), brandDeep: l(brandDeep, other.brandDeep), brandSoft: l(brandSoft, other.brandSoft), secondary: l(secondary, other.secondary),
      gold: l(gold, other.gold), goldLight: l(goldLight, other.goldLight), goldSoft: l(goldSoft, other.goldSoft),
      background: l(background, other.background), surface: l(surface, other.surface), surfaceElevated: l(surfaceElevated, other.surfaceElevated), border: l(border, other.border),
      textPrimary: l(textPrimary, other.textPrimary), textSecondary: l(textSecondary, other.textSecondary), textHint: l(textHint, other.textHint),
      success: l(success, other.success), successSoft: l(successSoft, other.successSoft), warning: l(warning, other.warning), warningSoft: l(warningSoft, other.warningSoft),
      danger: l(danger, other.danger), dangerSoft: l(dangerSoft, other.dangerSoft), info: l(info, other.info), infoSoft: l(infoSoft, other.infoSoft),
    );
  }
}

extension WassalThemeX on BuildContext {
  WassalPalette get palette =>
      Theme.of(this).extension<WassalPalette>() ?? WassalPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
