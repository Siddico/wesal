import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

class HomeViewToggleButton extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const HomeViewToggleButton({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeBg = context.isDark ? palette.gold : palette.brand;
    final activeFg = context.isDark ? const Color(0xFF08111D) : Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? activeFg : palette.textSecondary),
              const SizedBox(width: 7),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? activeFg : palette.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeFilterPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool goldIconWhenIdle;
  final VoidCallback onTap;

  const HomeFilterPill({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.goldIconWhenIdle = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;
    final bg = selected ? (isDark ? palette.gold : const Color(0xFF0E1D30)) : palette.surface;
    final fg = selected ? (isDark ? const Color(0xFF08111D) : Colors.white) : palette.textPrimary;
    final iconColor = selected
        ? (isDark ? const Color(0xFF08111D) : palette.goldLight)
        : (goldIconWhenIdle ? palette.gold : palette.textSecondary);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: selected
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.alphaBlend(Colors.white.withValues(alpha: isDark ? 0.16 : 0.12), bg), bg],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [palette.surface.withValues(alpha: 0.92), palette.surface.withValues(alpha: 0.80)]
                    : [Colors.white.withValues(alpha: 0.94), palette.surface.withValues(alpha: 0.86)],
              ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? Colors.white.withValues(alpha: isDark ? 0.28 : 0.16)
              : (isDark ? Colors.white.withValues(alpha: 0.12) : palette.border),
        ),
        boxShadow: selected
            ? [BoxShadow(color: bg.withValues(alpha: isDark ? 0.26 : 0.18), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
