import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class HomeFloatingNav extends StatelessWidget {
  final int activeTab;
  final bool isSignedIn;
  final VoidCallback onExploreTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onAccountTap;
  final VoidCallback onAddTap;

  const HomeFloatingNav({
    super.key,
    required this.activeTab,
    required this.isSignedIn,
    required this.onExploreTap,
    required this.onFavoritesTap,
    required this.onAccountTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;
    final pillColor = isDark ? const Color(0xFF101E30) : palette.surface;
    final ctaBase = isDark ? palette.gold : const Color(0xFF0E1D30);
    final ctaFg = isDark ? const Color(0xFF08111D) : palette.goldLight;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: GlassSurface(
                tint: pillColor,
                borderRadius: BorderRadius.circular(32),
                padding: const EdgeInsets.all(5),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withValues(alpha: 0.48) : const Color(0xFF0E1D30).withValues(alpha: 0.13),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      _FloatingNavTab(icon: LucideIcons.compass, label: 'اكتشف', selected: activeTab == 0, onTap: onExploreTap),
                      _FloatingNavTab(icon: LucideIcons.heart, label: 'المفضلة', selected: activeTab == 1, onTap: onFavoritesTap),
                      _FloatingNavTab(
                        icon: isSignedIn ? LucideIcons.user : LucideIcons.menu,
                        label: isSignedIn ? 'حسابي' : 'المزيد',
                        selected: false,
                        onTap: onAccountTap,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: 'إضافة مسجد',
              child: GestureDetector(
                onTap: onAddTap,
                child: GlassIconBadge(
                  icon: LucideIcons.plus,
                  color: ctaBase,
                  iconColor: ctaFg,
                  size: 60,
                  iconSize: 25,
                  radius: 30,
                  filled: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingNavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FloatingNavTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;
    final activeBg = isDark ? palette.gold : const Color(0xFF0E1D30);
    final activeFg = isDark ? const Color(0xFF08111D) : Colors.white;
    final idleFg = palette.textSecondary;
    final fg = selected ? activeFg : idleFg;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: selected ? (isDark ? const Color(0xFF08111D) : palette.goldLight) : idleFg),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        height: 1.1,
                        color: fg,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
