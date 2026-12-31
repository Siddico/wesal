import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

export 'package:wassal/core/widgets/glass_icon_badge.dart';

/// Lightweight Liquid Glass surface (NO stacked BackdropFilter) keeping 60fps.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tint;
  final double? borderWidth;
  final List<BoxShadow>? boxShadow;

  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.padding,
    this.margin,
    this.tint,
    this.borderWidth,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;
    final base = tint ?? palette.surface;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Color.alphaBlend(Colors.white.withValues(alpha: 0.065), base.withValues(alpha: 0.92)),
                  base.withValues(alpha: 0.88),
                ]
              : [
                  Colors.white.withValues(alpha: 0.94),
                  Color.alphaBlend(palette.brand.withValues(alpha: 0.02), base.withValues(alpha: 0.92)),
                ],
        ),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.13) : Colors.white.withValues(alpha: 0.95),
          width: borderWidth ?? 1,
        ),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.28) : const Color(0xFF0E1D30).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
      ),
      child: child,
    );
  }
}
