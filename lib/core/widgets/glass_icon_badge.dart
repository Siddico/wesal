import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Sleek liquid/glassy rounded icon badge with top-left specular sheen.
class GlassIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final double radius;
  final bool filled;

  const GlassIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.iconColor,
    this.size = 44,
    this.iconSize = 20,
    this.radius = 14,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final fg = iconColor ?? (filled ? Colors.white : color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: filled
              ? [Color.alphaBlend(Colors.white.withValues(alpha: 0.22), color), color]
              : [color.withValues(alpha: isDark ? 0.24 : 0.16), color.withValues(alpha: isDark ? 0.10 : 0.06)],
        ),
        border: Border.all(
          color: filled ? Colors.white.withValues(alpha: 0.26) : color.withValues(alpha: isDark ? 0.30 : 0.22),
        ),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: filled ? 0.28 : 0.10), blurRadius: filled ? 12 : 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 2,
            left: 3,
            right: 3,
            height: size * 0.38,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(radius - 2), bottom: Radius.circular(size)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withValues(alpha: filled ? 0.22 : 0.30), Colors.white.withValues(alpha: 0.0)],
                ),
              ),
            ),
          ),
          Icon(icon, size: iconSize, color: fg),
        ],
      ),
    );
  }
}
