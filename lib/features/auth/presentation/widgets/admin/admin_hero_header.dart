import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';

class AdminHeroHeader extends StatelessWidget {
  final AdminStats stats;
  final bool isLoading;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenUsers;

  const AdminHeroHeader({
    super.key,
    required this.stats,
    required this.isLoading,
    required this.onOpenReports,
    required this.onOpenUsers,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasReports = stats.openReports > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            GlassIconBadge(icon: LucideIcons.shieldCheck, color: palette.gold, size: 42, iconSize: 20, radius: 13),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مركز إدارة المساجد', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, height: 1.2)),
                  const SizedBox(height: 4),
                  Text(
                    isLoading ? 'جاري تحديث الإحصائيات...' : '${stats.totalMosques} مسجد • ${stats.totalUsers} عضو',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _HeroActionPill(
                icon: LucideIcons.users,
                label: 'الأعضاء (${stats.totalUsers})',
                accentColor: palette.goldLight,
                highlighted: false,
                onTap: onOpenUsers,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _HeroActionPill(
                icon: LucideIcons.flag,
                label: 'البلاغات (${stats.openReports})',
                accentColor: hasReports ? const Color(0xFFFCA5A5) : Colors.white70,
                highlighted: hasReports,
                highlightColor: palette.danger,
                onTap: onOpenReports,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final bool highlighted;
  final Color? highlightColor;
  final VoidCallback onTap;

  const _HeroActionPill({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.highlighted,
    this.highlightColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlighted && highlightColor != null
        ? highlightColor!.withValues(alpha: 0.25)
        : Colors.white.withValues(alpha: 0.1);
    final border = highlighted && highlightColor != null
        ? highlightColor!.withValues(alpha: 0.6)
        : Colors.white.withValues(alpha: 0.15);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
